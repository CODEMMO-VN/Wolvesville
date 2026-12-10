"""
Spam Chat Feasibility & Safety State-Machine Test Suite (Wolvesville 5.41.1874)

Tests the proposed Spam Chat module controller/state-machine in isolation:
  1. Message content input validation (empty/whitespace rejected, valid accepted)
  2. Repeat count configuration & bounded max cap (no infinite sending)
  3. Interval configuration & safe minimum floor (respects rate-limit policy)
  4. Immediate Stop while Running (transitions to Stopped, halts further sends)
  5. Server rejection / CHAT_SPAM_WARNING / chatWarnReason handling (-> Rejected, halts)
  6. Disconnect / match end / scene change handling (halts & cleans up)
  7. Module Disable while Running (never sends another message after disable)
  8. Channel safety (always uses currently authorized active channel, never wrong channel)
  9. Strict 4-state distinction: ClientCreated -> Dispatched -> ServerAccepted -> DisplayedInUI
"""

from __future__ import annotations

import unittest
from dataclasses import dataclass, field
from enum import Enum, IntEnum
from typing import List, Optional


class SpamChatStatus(str, Enum):
    IDLE = "Idle"
    RUNNING = "Running"
    COMPLETED = "Completed"
    STOPPED = "Stopped"
    REJECTED = "Rejected"


class DeliveryStage(str, Enum):
    CLIENT_CREATED = "ClientCreated"
    DISPATCHED = "Dispatched"
    SERVER_ACCEPTED = "ServerAccepted"
    DISPLAYED_IN_UI = "DisplayedInUI"


class ChatChannel(IntEnum):
    PUBLIC = 2
    WEREWOLVES = 3
    IN_JAIL = 4
    IN_BED = 5
    HELL = 6


MIN_INTERVAL_SEC = 1.0
MAX_INTERVAL_SEC = 30.0
MIN_REPEAT_COUNT = 1
MAX_REPEAT_COUNT = 20


@dataclass
class MessageDispatchRecord:
    seq: int
    message: str
    channel: ChatChannel
    stage: DeliveryStage
    warn_reason: Optional[str] = None


class SpamChatControllerSim:
    """Bounded, safety-first Spam Chat state machine."""

    def __init__(self) -> None:
        self.enabled: bool = False
        self.message_content: str = ""
        self.repeat_count: int = 3
        self.interval_sec: float = 2.0
        self.sent_count: int = 0
        self.status: SpamChatStatus = SpamChatStatus.IDLE

        # Runtime environment state
        self.in_match: bool = True
        self.connected: bool = True
        self.scene: str = "Game"
        self.active_channel: ChatChannel = ChatChannel.PUBLIC
        self.allowed_channels: set[ChatChannel] = {ChatChannel.PUBLIC}
        self.records: List[MessageDispatchRecord] = []

    def set_message(self, text: str) -> bool:
        cleaned = text.strip()
        if not cleaned:
            return False
        self.message_content = cleaned[:250]
        return True

    def set_repeat_count(self, count: int) -> int:
        self.repeat_count = max(MIN_REPEAT_COUNT, min(MAX_REPEAT_COUNT, int(count)))
        return self.repeat_count

    def set_interval(self, seconds: float) -> float:
        self.interval_sec = max(MIN_INTERVAL_SEC, min(MAX_INTERVAL_SEC, float(seconds)))
        return self.interval_sec

    def set_enabled(self, enabled: bool) -> None:
        self.enabled = bool(enabled)
        if not self.enabled and self.status == SpamChatStatus.RUNNING:
            self.stop()

    def start(self) -> bool:
        if not self.enabled:
            return False
        if not self.message_content.strip():
            return False
        if not self.in_match or not self.connected or self.scene != "Game":
            return False
        if self.active_channel not in self.allowed_channels:
            return False
        self.sent_count = 0
        self.status = SpamChatStatus.RUNNING
        return True

    def stop(self) -> None:
        if self.status == SpamChatStatus.RUNNING:
            self.status = SpamChatStatus.STOPPED

    def on_disconnect_or_match_exit(self) -> None:
        self.connected = False
        self.in_match = False
        if self.status == SpamChatStatus.RUNNING:
            self.status = SpamChatStatus.STOPPED

    def step_send_once(
        self,
        target_channel: Optional[ChatChannel] = None,
        server_accepts: bool = True,
        server_warn_reason: Optional[str] = None,
        ui_rendered: bool = True,
    ) -> Optional[MessageDispatchRecord]:
        if not self.enabled or self.status != SpamChatStatus.RUNNING:
            return None
        if not self.connected or not self.in_match or self.scene != "Game":
            self.status = SpamChatStatus.STOPPED
            return None

        channel = target_channel if target_channel is not None else self.active_channel
        if channel != self.active_channel or channel not in self.allowed_channels:
            self.status = SpamChatStatus.REJECTED
            return None

        if self.sent_count >= self.repeat_count:
            self.status = SpamChatStatus.COMPLETED
            return None

        rec = MessageDispatchRecord(
            seq=self.sent_count + 1,
            message=self.message_content,
            channel=channel,
            stage=DeliveryStage.CLIENT_CREATED,
        )
        # Dispatched to RealTimeManagerPortal.SendChatMessage
        rec.stage = DeliveryStage.DISPATCHED

        if not server_accepts or server_warn_reason in ("CHAT_SPAM_WARNING", "SPAM_FORCE_QUIT_MESSAGE", "RATE_LIMIT"):
            rec.warn_reason = server_warn_reason or "REJECTED"
            self.records.append(rec)
            self.status = SpamChatStatus.REJECTED
            return rec

        rec.stage = DeliveryStage.SERVER_ACCEPTED
        if ui_rendered:
            rec.stage = DeliveryStage.DISPLAYED_IN_UI

        self.sent_count += 1
        self.records.append(rec)
        if self.sent_count >= self.repeat_count:
            self.status = SpamChatStatus.COMPLETED
        return rec


class TestSpamChatFeasibility(unittest.TestCase):
    def setUp(self) -> None:
        self.ctrl = SpamChatControllerSim()
        self.ctrl.set_enabled(True)

    def test_01_message_content_validation(self) -> None:
        self.assertFalse(self.ctrl.set_message("   "))
        self.assertFalse(self.ctrl.start())
        self.assertTrue(self.ctrl.set_message("  Hello Wolvesville  "))
        self.assertEqual(self.ctrl.message_content, "Hello Wolvesville")
        self.assertTrue(self.ctrl.start())

    def test_02_repeat_count_bounded_no_infinite_send(self) -> None:
        self.assertEqual(self.ctrl.set_repeat_count(0), MIN_REPEAT_COUNT)
        self.assertEqual(self.ctrl.set_repeat_count(9999), MAX_REPEAT_COUNT)
        self.assertEqual(self.ctrl.set_repeat_count(5), 5)

    def test_03_interval_clamping_respects_floor(self) -> None:
        self.assertEqual(self.ctrl.set_interval(0.05), MIN_INTERVAL_SEC)
        self.assertEqual(self.ctrl.set_interval(120.0), MAX_INTERVAL_SEC)
        self.assertEqual(self.ctrl.set_interval(2.5), 2.5)

    def test_04_stop_immediately_halts_running_loop(self) -> None:
        self.ctrl.set_message("Test")
        self.ctrl.set_repeat_count(5)
        self.assertTrue(self.ctrl.start())
        self.ctrl.step_send_once()
        self.assertEqual(self.ctrl.sent_count, 1)
        self.ctrl.stop()
        self.assertEqual(self.ctrl.status, SpamChatStatus.STOPPED)
        self.assertIsNone(self.ctrl.step_send_once())
        self.assertEqual(self.ctrl.sent_count, 1)

    def test_05_server_rejection_and_spam_warning_stops_and_marks_rejected(self) -> None:
        self.ctrl.set_message("Test")
        self.ctrl.set_repeat_count(4)
        self.assertTrue(self.ctrl.start())
        rec1 = self.ctrl.step_send_once()
        self.assertEqual(rec1.stage, DeliveryStage.DISPLAYED_IN_UI)
        rec2 = self.ctrl.step_send_once(server_accepts=False, server_warn_reason="CHAT_SPAM_WARNING")
        self.assertIsNotNone(rec2)
        self.assertEqual(rec2.stage, DeliveryStage.DISPATCHED)
        self.assertEqual(rec2.warn_reason, "CHAT_SPAM_WARNING")
        self.assertEqual(self.ctrl.status, SpamChatStatus.REJECTED)
        self.assertIsNone(self.ctrl.step_send_once())

    def test_06_disconnect_stops_sending_cleanly(self) -> None:
        self.ctrl.set_message("Test")
        self.ctrl.set_repeat_count(3)
        self.assertTrue(self.ctrl.start())
        self.ctrl.on_disconnect_or_match_exit()
        self.assertEqual(self.ctrl.status, SpamChatStatus.STOPPED)
        self.assertIsNone(self.ctrl.step_send_once())

    def test_07_disable_module_stops_sending_immediately(self) -> None:
        self.ctrl.set_message("Test")
        self.ctrl.set_repeat_count(3)
        self.assertTrue(self.ctrl.start())
        self.ctrl.set_enabled(False)
        self.assertEqual(self.ctrl.status, SpamChatStatus.STOPPED)
        self.assertIsNone(self.ctrl.step_send_once())

    def test_08_channel_mismatch_blocked_never_sends_wrong_channel(self) -> None:
        self.ctrl.set_message("Test")
        self.ctrl.active_channel = ChatChannel.PUBLIC
        self.ctrl.allowed_channels = {ChatChannel.PUBLIC}
        self.assertTrue(self.ctrl.start())
        # Attempt to send to Werewolves channel when active/allowed is Public only
        self.assertIsNone(self.ctrl.step_send_once(target_channel=ChatChannel.WEREWOLVES))
        self.assertEqual(self.ctrl.status, SpamChatStatus.REJECTED)

    def test_09_four_state_distinction_server_accepted_vs_ui_displayed(self) -> None:
        self.ctrl.set_message("Ping")
        self.ctrl.set_repeat_count(1)
        self.assertTrue(self.ctrl.start())
        rec = self.ctrl.step_send_once(server_accepts=True, ui_rendered=False)
        self.assertEqual(rec.stage, DeliveryStage.SERVER_ACCEPTED)
        self.assertNotEqual(rec.stage, DeliveryStage.DISPLAYED_IN_UI)
        self.assertEqual(self.ctrl.status, SpamChatStatus.COMPLETED)

    def test_10_source_wiring_ads_to_test_and_chat_tab(self) -> None:
        from pathlib import Path

        root = Path(__file__).resolve().parent.parent
        panel_m = (root / "Source" / "AdsControlPanel.m").read_text(encoding="utf-8")
        self.assertIn('@"CHAT"', panel_m)
        self.assertNotIn('@"Ads"', panel_m)
        self.assertIn("buildChatPageWithWidth:", panel_m)
        self.assertNotIn("buildAdsPageWithWidth:", panel_m)
        self.assertIn("SpamChatSectionView", panel_m)
        self.assertIn('adsTitleLbl.text = @"AdsControl"', panel_m)
        self.assertIn('adsDescLbl.text = @"Control ad display"', panel_m)

        lifecycle_m = (root / "Source" / "AdsControlLifecycle.m").read_text(encoding="utf-8")
        self.assertIn("SpamChatManager", lifecycle_m)
        self.assertIn("handleEnvironmentInterruptedWithReason:", lifecycle_m)

        mk = (root / "Makefile").read_text(encoding="utf-8")
        for src in ("SpamChatModels.m", "SpamChatManager.m", "SpamChatSectionView.m"):
            self.assertIn(src, mk)


if __name__ == "__main__":
    unittest.main(verbosity=2)

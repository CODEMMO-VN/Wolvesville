"""
Deep Gameplay Audit Regression & Simulation Test Suite (Wolvesville 5.41.1874)
Covers all 12 required verification groups and edge cases:
  1. Role data mapping (including SERVER_HIDDEN_ROLE boundary)
  2. Player state mapping (PlayerController[] C# array semantics & bounds)
  3. Match stage transitions
  4. Role transformation (Sworn Ally / Nameless / mid-match change)
  5. Death / revival (Necromancer revive / Borrowed Life)
  6. Ability update
  7. Item update (ThrowItemsModel / ItemThrow / ThrowItemData)
  8. Chat sender mapping (MessageLogInGame / isHideSeat / channel filter)
  9. Object lifecycle (null / destroyed / disconnect / reconnect / match end / scene change)
 10. Memory management (cache reset & stale reference prevention)
 11. Thread safety (concurrent reads/writes & BG/FG transitions)
 12. Module init / shutdown (idempotency & clean teardown)
"""

from __future__ import annotations

import threading
import unittest
from dataclasses import dataclass, field
from enum import IntEnum
from typing import Dict, List, Optional


class Stage(IntEnum):
    NONE = 0
    FIRST_NIGHT = 1
    DAY_DISCUSSION = 2
    DAY_VOTING = 3
    NIGHT = 4
    ENDED = 5


class Channel(IntEnum):
    PUBLIC = 2
    WEREWOLVES = 3
    IN_JAIL = 4
    IN_BED = 5
    HELL = 6


@dataclass
class PlayerDataSim:
    seat_idx: int
    role_code: Optional[int] = None  # None represents SERVER_HIDDEN_ROLE
    is_dead: bool = False
    is_revealed: bool = False
    gang_public: Optional[str] = None
    nameless_gang_sworn: bool = False
    necromancer_revive_remain: int = 0
    borrowed_life_ends_at_night: Optional[int] = None


@dataclass
class PlayerControllerSim:
    valid: bool = True
    destroyed: bool = False
    player_data: Optional[PlayerDataSim] = None


@dataclass
class ItemThrowSim:
    item_id: str
    tem_name: str
    quantity: int
    owned: bool
    is_gift: bool = False


@dataclass
class MessageLogInGameSim:
    seat_idx: int
    is_dead: bool
    is_hide_seat: bool
    chanel: Channel
    stage: Stage
    message: str


class GameplayRuntimeSim:
    """Simulated client-side state reflecting 5.41.1874 IL2CPP structures."""

    def __init__(self) -> None:
        self._lock = threading.RLock()
        self.initialized = False
        self.connected = False
        self.scene = "Home"
        self.stage = Stage.NONE
        self.night_number = 0
        self.in_background = False
        self.local_seat = -1
        self.players: List[Optional[PlayerControllerSim]] = []  # PlayerController[]
        self.items: Dict[str, ItemThrowSim] = {}
        self.abilities: Dict[str, int] = {}  # ability_id -> remaining uses / cooldown
        self.chat_logs: List[MessageLogInGameSim] = []
        self.ally_signature: Optional[str] = None

    def initialize(self) -> bool:
        with self._lock:
            if self.initialized:
                return True
            self.initialized = True
            return True

    def shutdown(self) -> None:
        with self._lock:
            self.reset_match_state()
            self.initialized = False

    def reset_match_state(self) -> None:
        with self._lock:
            self.stage = Stage.NONE
            self.night_number = 0
            self.local_seat = -1
            self.players = []
            self.abilities.clear()
            self.chat_logs.clear()
            self.ally_signature = None

    def on_scene_change(self, new_scene: str) -> None:
        with self._lock:
            self.scene = new_scene
            if new_scene == "Home":
                self.reset_match_state()
                self.connected = False

    def resolve_visible_role(self, seat_idx: int) -> str:
        with self._lock:
            if not self.initialized or seat_idx < 0 or seat_idx >= len(self.players):
                return "UNAVAILABLE"
            ctrl = self.players[seat_idx]
            if ctrl is None or not ctrl.valid or ctrl.destroyed or ctrl.player_data is None:
                return "INVALID_OBJECT"
            pd = ctrl.player_data
            if seat_idx == self.local_seat or pd.is_revealed or pd.nameless_gang_sworn:
                if pd.role_code is not None:
                    return f"ROLE:{pd.role_code}"
            return "SERVER_HIDDEN_ROLE"

    def transition_stage(self, new_stage: Stage) -> bool:
        with self._lock:
            if not self.initialized or not self.connected:
                return False
            self.stage = new_stage
            if new_stage in (Stage.FIRST_NIGHT, Stage.NIGHT):
                self.night_number += 1
                self._expire_borrowed_life()
            if new_stage == Stage.ENDED:
                self.abilities.clear()
            return True

    def _expire_borrowed_life(self) -> None:
        for ctrl in self.players:
            if ctrl and ctrl.valid and not ctrl.destroyed and ctrl.player_data:
                pd = ctrl.player_data
                if (
                    pd.borrowed_life_ends_at_night is not None
                    and self.night_number >= pd.borrowed_life_ends_at_night
                ):
                    pd.is_dead = True
                    pd.borrowed_life_ends_at_night = None

    def can_throw_item(self, item_id: str) -> bool:
        with self._lock:
            if not self.initialized or not self.connected or self.scene != "Game":
                return False
            item = self.items.get(item_id)
            return bool(item and item.owned and item.quantity > 0)

    def resolve_chat_sender(self, msg: MessageLogInGameSim) -> str:
        with self._lock:
            if msg.is_hide_seat:
                if msg.seat_idx >= 0:
                    return f"RECOVERED_SEAT:{msg.seat_idx}"
                return "ANONYMOUS_HIDDEN"
            return f"SEAT:{msg.seat_idx}" if msg.seat_idx >= 0 else "SYSTEM"


class TestDeepGameplayAudit(unittest.TestCase):
    def setUp(self) -> None:
        self.sim = GameplayRuntimeSim()
        self.sim.initialize()
        self.sim.connected = True
        self.sim.scene = "Game"
        self.sim.local_seat = 0
        self.sim.players = [
            PlayerControllerSim(player_data=PlayerDataSim(seat_idx=0, role_code=1, is_revealed=True)),
            PlayerControllerSim(player_data=PlayerDataSim(seat_idx=1, role_code=None, is_revealed=False)),
            PlayerControllerSim(player_data=PlayerDataSim(seat_idx=2, role_code=12, is_revealed=True)),
        ]

    # Group 1: Role data mapping
    def test_01_role_data_mapping_respects_server_hidden_role(self) -> None:
        self.assertEqual(self.sim.resolve_visible_role(0), "ROLE:1")
        self.assertEqual(self.sim.resolve_visible_role(1), "SERVER_HIDDEN_ROLE")
        self.assertEqual(self.sim.resolve_visible_role(2), "ROLE:12")

    # Group 2: Player state mapping (PlayerController[] bounds & nulls)
    def test_02_player_state_mapping_array_bounds_and_nulls(self) -> None:
        self.sim.players.append(None)
        self.assertEqual(self.sim.resolve_visible_role(-1), "UNAVAILABLE")
        self.assertEqual(self.sim.resolve_visible_role(99), "UNAVAILABLE")
        self.assertEqual(self.sim.resolve_visible_role(3), "INVALID_OBJECT")

    # Group 3: Match stage transitions
    def test_03_match_stage_transitions(self) -> None:
        self.assertTrue(self.sim.transition_stage(Stage.FIRST_NIGHT))
        self.assertEqual(self.sim.stage, Stage.FIRST_NIGHT)
        self.assertEqual(self.sim.night_number, 1)
        self.assertTrue(self.sim.transition_stage(Stage.DAY_DISCUSSION))
        self.assertEqual(self.sim.stage, Stage.DAY_DISCUSSION)
        self.sim.connected = False
        self.assertFalse(self.sim.transition_stage(Stage.NIGHT))

    # Group 4: Role transformation (Sworn Ally / Nameless)
    def test_04_role_transformation_sworn_ally(self) -> None:
        p1 = self.sim.players[1].player_data
        self.assertEqual(self.sim.resolve_visible_role(1), "SERVER_HIDDEN_ROLE")
        p1.role_code = 42
        p1.nameless_gang_sworn = True
        p1.gang_public = "Nameless"
        self.sim.ally_signature = "sig_541"
        self.assertEqual(self.sim.resolve_visible_role(1), "ROLE:42")

    # Group 5: Death / revival (Necromancer & Borrowed Life)
    def test_05_death_and_revival_borrowed_life_expiration(self) -> None:
        p2 = self.sim.players[2].player_data
        p2.is_dead = True
        p2.necromancer_revive_remain = 1
        # Revive with borrowed life ending at night 2
        p2.is_dead = False
        p2.necromancer_revive_remain = 0
        p2.borrowed_life_ends_at_night = 2
        self.sim.transition_stage(Stage.FIRST_NIGHT)  # night 1
        self.assertFalse(p2.is_dead)
        self.sim.transition_stage(Stage.NIGHT)  # night 2 -> expires
        self.assertTrue(p2.is_dead)
        self.assertIsNone(p2.borrowed_life_ends_at_night)

    # Group 6: Ability update
    def test_06_ability_update_and_match_end_clear(self) -> None:
        self.sim.abilities["seer_check"] = 1
        self.assertEqual(self.sim.abilities["seer_check"], 1)
        self.sim.abilities["seer_check"] -= 1
        self.assertEqual(self.sim.abilities["seer_check"], 0)
        self.sim.transition_stage(Stage.ENDED)
        self.assertEqual(self.sim.abilities, {})

    # Group 7: Item update
    def test_07_item_update_owned_and_quantity_validation(self) -> None:
        self.sim.items["rose"] = ItemThrowSim("rose", "Rose", quantity=2, owned=True)
        self.sim.items["empty"] = ItemThrowSim("empty", "Empty", quantity=0, owned=True)
        self.sim.items["unowned"] = ItemThrowSim("unowned", "Gold", quantity=5, owned=False)
        self.assertTrue(self.sim.can_throw_item("rose"))
        self.assertFalse(self.sim.can_throw_item("empty"))
        self.assertFalse(self.sim.can_throw_item("unowned"))
        self.sim.items["rose"].quantity = 0
        self.assertFalse(self.sim.can_throw_item("rose"))

    # Group 8: Chat sender mapping
    def test_08_chat_sender_mapping_hide_seat_and_sentinel(self) -> None:
        m_public = MessageLogInGameSim(2, False, False, Channel.PUBLIC, Stage.DAY_DISCUSSION, "hi")
        m_anon_populated = MessageLogInGameSim(2, False, True, Channel.HELL, Stage.NIGHT, "boo")
        m_anon_stripped = MessageLogInGameSim(-1, False, True, Channel.IN_JAIL, Stage.NIGHT, "masked")
        self.assertEqual(self.sim.resolve_chat_sender(m_public), "SEAT:2")
        self.assertEqual(self.sim.resolve_chat_sender(m_anon_populated), "RECOVERED_SEAT:2")
        self.assertEqual(self.sim.resolve_chat_sender(m_anon_stripped), "ANONYMOUS_HIDDEN")

    # Group 9: Object lifecycle (destroyed / disconnect / scene change)
    def test_09_object_lifecycle_destroyed_and_scene_change(self) -> None:
        self.sim.players[2].destroyed = True
        self.assertEqual(self.sim.resolve_visible_role(2), "INVALID_OBJECT")
        self.sim.on_scene_change("Home")
        self.assertFalse(self.sim.connected)
        self.assertEqual(self.sim.players, [])
        self.assertEqual(self.sim.resolve_visible_role(0), "UNAVAILABLE")

    # Group 10: Memory management (no stale data across matches)
    def test_10_memory_management_match_reset_clears_stale_state(self) -> None:
        self.sim.chat_logs.append(
            MessageLogInGameSim(0, False, False, Channel.PUBLIC, Stage.DAY_DISCUSSION, "old")
        )
        self.sim.ally_signature = "old_sig"
        self.sim.reset_match_state()
        self.assertEqual(self.sim.chat_logs, [])
        self.assertIsNone(self.sim.ally_signature)
        self.assertEqual(self.sim.local_seat, -1)

    # Group 11: Thread safety & BG/FG transitions
    def test_11_thread_safety_and_background_foreground(self) -> None:
        errors: List[Exception] = []

        def reader() -> None:
            try:
                for _ in range(100):
                    _ = self.sim.resolve_visible_role(0)
                    _ = self.sim.can_throw_item("rose")
            except Exception as exc:  # pragma: no cover
                errors.append(exc)

        def toggler() -> None:
            try:
                for i in range(50):
                    self.sim.in_background = (i % 2 == 0)
                    self.sim.transition_stage(Stage.DAY_DISCUSSION)
            except Exception as exc:  # pragma: no cover
                errors.append(exc)

        threads = [threading.Thread(target=reader), threading.Thread(target=toggler)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        self.assertEqual(errors, [])

    # Group 12: Module init / shutdown
    def test_12_module_init_idempotent_and_clean_shutdown(self) -> None:
        self.assertTrue(self.sim.initialize())
        self.sim.shutdown()
        self.assertFalse(self.sim.initialized)
        self.assertEqual(self.sim.resolve_visible_role(0), "UNAVAILABLE")
        self.assertFalse(self.sim.can_throw_item("rose"))


if __name__ == "__main__":
    unittest.main(verbosity=2)

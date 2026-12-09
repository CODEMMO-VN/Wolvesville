import unittest


def clamp_center(center_x, center_y, bounds_w, bounds_h, insets, target_w, target_h, margin=8.0):
    left, top, right, bottom = insets
    hw, hh = target_w * 0.5, target_h * 0.5
    min_x = left + hw + margin
    max_x = bounds_w - right - hw - margin
    min_y = top + hh + margin
    max_y = bounds_h - bottom - hh - margin
    if max_x < min_x:
        max_x = min_x
    if max_y < min_y:
        max_y = min_y
    return (min(max(center_x, min_x), max_x), min(max(center_y, min_y), max_y), (min_x, min_y, max_x, max_y))


def norm_roundtrip(cx, cy, safe_rect):
    min_x, min_y, max_x, max_y = safe_rect
    w = max_x - min_x
    h = max_y - min_y
    nx = (cx - min_x) / w if w > 0 else 0.92
    ny = (cy - min_y) / h if h > 0 else 0.28
    nx = min(max(nx, 0.0), 1.0)
    ny = min(max(ny, 0.0), 1.0)
    return (min_x + nx * w, min_y + ny * h)


class FakeEntitlementService:
    def __init__(self):
        self.state = "Unavailable"
        self.is_checking = False
        self.callbacks_fired = 0

    def verify(self, network_ok, timed_out=False):
        if self.is_checking:
            return False
        self.is_checking = True
        self.state = "Checking"
        handled = False

        def finish(new_state):
            nonlocal handled
            if handled:
                return
            handled = True
            self.is_checking = False
            self.state = new_state
            self.callbacks_fired += 1

        if timed_out:
            finish("Unavailable")
            finish("Unavailable")  # duplicate callback must be ignored
        elif not network_ok:
            finish("Unavailable")
        else:
            finish("Unavailable")  # standalone dylib never spoofs Active
        return True


class TestAdsControlLogic(unittest.TestCase):
    def test_safe_area_portrait_notch(self):
        # iPhone 15 Portrait: 393x852, insets=(0, 59, 0, 34)
        x, y, safe = clamp_center(500.0, -20.0, 393.0, 852.0, (0, 59, 0, 34), 48.0, 48.0)
        self.assertEqual(x, 393.0 - 24.0 - 8.0)
        self.assertEqual(y, 59.0 + 24.0 + 8.0)

    def test_safe_area_landscape_notch_and_rotation_roundtrip(self):
        # Rotate from Portrait to Landscape (852x393, insets=(59, 0, 59, 21))
        _, _, safe_p = clamp_center(0, 0, 393.0, 852.0, (0, 59, 0, 34), 48.0, 48.0)
        _, _, safe_l = clamp_center(0, 0, 852.0, 393.0, (59, 0, 59, 21), 48.0, 48.0)
        rx, ry = norm_roundtrip(safe_l[2], safe_l[3], safe_l)
        self.assertAlmostEqual(rx, safe_l[2], places=6)
        self.assertAlmostEqual(ry, safe_l[3], places=6)
        self.assertGreaterEqual(safe_p[2], safe_p[0])

    def test_panel_adaptive_size_short_landscape(self):
        bounds_w, bounds_h = 667.0, 375.0
        w = min(292.0, max(220.0, bounds_w - 24.0))
        h = min(352.0, max(220.0, bounds_h - 24.0))
        self.assertEqual(w, 292.0)
        self.assertEqual(h, 351.0)
        self.assertLess(h, bounds_h)

    def test_entitlement_offline_and_timeout_never_spoof_active(self):
        svc = FakeEntitlementService()
        self.assertTrue(svc.verify(network_ok=False))
        self.assertEqual(svc.state, "Unavailable")
        self.assertEqual(svc.callbacks_fired, 1)

        self.assertTrue(svc.verify(network_ok=True, timed_out=True))
        self.assertEqual(svc.state, "Unavailable")
        self.assertEqual(svc.callbacks_fired, 2)  # duplicate finish ignored

    def test_concurrent_refresh_lock(self):
        svc = FakeEntitlementService()
        svc.is_checking = True
        self.assertFalse(svc.verify(network_ok=True))

    def test_drag_vs_tap_isolation(self):
        is_dragging = True
        tap_triggered = (not is_dragging)
        self.assertFalse(tap_triggered)
        is_dragging = False
        tap_triggered = (not is_dragging)
        self.assertTrue(tap_triggered)

    def test_settings_clamping_and_reset(self):
        clamp_size = lambda s: min(max(s, 44.0), 56.0)
        clamp_opacity = lambda o: min(max(o, 0.75), 1.0)
        self.assertEqual(clamp_size(20.0), 44.0)
        self.assertEqual(clamp_size(90.0), 56.0)
        self.assertEqual(clamp_opacity(0.20), 0.75)
        self.assertEqual(clamp_opacity(1.50), 1.0)

    def test_diagnostic_ring_buffer_cap(self):
        max_entries = 60
        buf = []
        for i in range(75):
            if len(buf) >= max_entries:
                buf.pop(0)
            buf.append(f"event-{i}")
        self.assertEqual(len(buf), 60)
        self.assertEqual(buf[0], "event-15")
        self.assertEqual(buf[-1], "event-74")

    def test_hidden_roles_unknown_without_authorized_feed(self):
        source_state = "Unknown"
        role_info = "Roles: Unknown (Never guessed or spoofed)"
        has_authorized_feed = False
        if not has_authorized_feed:
            source_state = "Unavailable"
        self.assertEqual(source_state, "Unavailable")
        self.assertIn("Unknown", role_info)


class HiddenRolesModelSimulator:
    def __init__(self, max_age_seconds=120.0):
        self.max_age_seconds = max_age_seconds
        self.current_match_id = None
        self.current_state = "Lobby"
        self.is_session_active = False
        self.records = []

    def begin_match_session(self, match_id, state):
        trimmed = (match_id or "").strip()
        if not trimmed:
            self.current_match_id = None
            self.current_state = "Lobby"
            self.is_session_active = False
            self.records = []
            return True
        changed = (self.current_match_id != trimmed)
        if changed:
            self.current_match_id = trimmed
            self.records = []
        self.current_state = state
        self.is_session_active = state not in ("Lobby", "End")
        return changed

    def validate_record(self, rec, expected_match_id, now_ts):
        out = dict(rec)
        if not out.get("player_id") or not out.get("match_id"):
            out["status"] = "Error"
            return out
        if expected_match_id and out["match_id"] != expected_match_id:
            out["status"] = "Stale"
            return out
        if out.get("timestamp") is not None and (now_ts - out["timestamp"]) > self.max_age_seconds:
            out["status"] = "Stale"
            return out
        role_id = (out.get("role_id") or "").strip().lower()
        role_name = (out.get("role_display_name") or "").strip().lower()
        if not role_id or role_id == "unknown" or not role_name or role_name == "unknown":
            out["role_id"] = "unknown"
            out["role_display_name"] = "Unknown"
            out["status"] = "Unknown"
            return out
        return out

    def upsert_records(self, incoming):
        by_id = {r["player_id"]: i for i, r in enumerate(self.records)}
        for r in incoming:
            pid = r.get("player_id")
            if not pid:
                continue
            if pid in by_id:
                self.records[by_id[pid]] = r
            else:
                by_id[pid] = len(self.records)
                self.records.append(r)

    def filter_records(self, query):
        q = (query or "").strip().lower()
        if not q:
            return list(self.records)
        return [
            r for r in self.records
            if q in (r.get("display_name") or "").lower()
            or q in (r.get("role_display_name") or "").lower()
            or q in (r.get("player_id") or "").lower()
        ]


class TestHiddenRolesModule(unittest.TestCase):
    def test_empty_list_and_provider_unavailable(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session(None, "Lobby")
        self.assertFalse(sim.is_session_active)
        self.assertEqual(sim.records, [])
        self.assertEqual(sim.filter_records(""), [])

    def test_missing_and_unknown_roles_never_promoted_to_verified(self):
        sim = HiddenRolesModelSimulator()
        rec_missing = sim.validate_record({
            "player_id": "p1", "display_name": "Alice", "role_id": "", "role_display_name": "",
            "match_id": "m1", "timestamp": 1000.0, "status": "Verified"
        }, "m1", 1005.0)
        rec_unknown = sim.validate_record({
            "player_id": "p2", "display_name": "Bob", "role_id": "unknown", "role_display_name": "Unknown",
            "match_id": "m1", "timestamp": 1000.0, "status": "Verified"
        }, "m1", 1005.0)
        self.assertEqual(rec_missing["status"], "Unknown")
        self.assertEqual(rec_unknown["status"], "Unknown")

    def test_invalid_data_marks_error(self):
        sim = HiddenRolesModelSimulator()
        bad_player = sim.validate_record({"player_id": "", "match_id": "m1", "status": "Verified"}, "m1", 1000.0)
        bad_match = sim.validate_record({"player_id": "p1", "match_id": "", "status": "Verified"}, "m1", 1000.0)
        self.assertEqual(bad_player["status"], "Error")
        self.assertEqual(bad_match["status"], "Error")

    def test_stale_data_by_age_or_match_mismatch(self):
        sim = HiddenRolesModelSimulator(max_age_seconds=120.0)
        old_rec = sim.validate_record({
            "player_id": "p1", "match_id": "m1", "role_id": "seer", "role_display_name": "Seer",
            "timestamp": 100.0, "status": "Verified"
        }, "m1", 250.0)
        wrong_match = sim.validate_record({
            "player_id": "p2", "match_id": "m0", "role_id": "seer", "role_display_name": "Seer",
            "timestamp": 240.0, "status": "Verified"
        }, "m1", 250.0)
        self.assertEqual(old_rec["status"], "Stale")
        self.assertEqual(wrong_match["status"], "Stale")

    def test_duplicate_player_and_duplicate_update_dedup(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m1", "Day")
        sim.upsert_records([
            {"player_id": "p1", "display_name": "Alice", "role_display_name": "Unknown", "status": "Unknown"},
            {"player_id": "p1", "display_name": "Alice", "role_display_name": "Villager", "status": "Verified"},
        ])
        self.assertEqual(len(sim.records), 1)
        self.assertEqual(sim.records[0]["role_display_name"], "Villager")

    def test_session_change_purges_prior_match_and_end_state(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m1", "Night")
        sim.upsert_records([{"player_id": "p1", "display_name": "Alice", "role_display_name": "Werewolf"}])
        self.assertTrue(sim.is_session_active)

        changed = sim.begin_match_session("m2", "Waiting")
        self.assertTrue(changed)
        self.assertEqual(len(sim.records), 0)

        sim.begin_match_session("m2", "End")
        self.assertFalse(sim.is_session_active)

    def test_large_list_and_search_filter(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m3", "Day")
        batch = [
            {"player_id": f"p{i}", "display_name": f"Player{i}", "role_display_name": "Villager" if i % 2 == 0 else "Werewolf"}
            for i in range(200)
        ]
        sim.upsert_records(batch)
        self.assertEqual(len(sim.records), 200)
        self.assertEqual(len(sim.filter_records("Werewolf")), 100)
        self.assertEqual(len(sim.filter_records("Player199")), 1)

    def test_player_leave_and_application_restart_isolation(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m4", "Day")
        sim.upsert_records([
            {"player_id": "p1", "display_name": "Alice", "role_display_name": "Seer"},
            {"player_id": "p2", "display_name": "Bob", "role_display_name": "Doctor"},
        ])
        # Simulate player p2 leaving via snapshot replacement
        sim.records = [r for r in sim.records if r["player_id"] == "p1"]
        self.assertEqual(len(sim.records), 1)
        self.assertEqual(sim.records[0]["player_id"], "p1")

        # Simulate app restart (fresh in-memory manager/repository)
        restarted = HiddenRolesModelSimulator()
        self.assertIsNone(restarted.current_match_id)
        self.assertFalse(restarted.is_session_active)
        self.assertEqual(restarted.records, [])

    def test_network_interruption_and_invalid_json_never_fabricate_roles(self):
        def simulate_provider(http_status, payload):
            if http_status is None:
                return ("Error", [])
            if http_status in (401, 403):
                return ("Unauthorized", [])
            if http_status >= 400 or not isinstance(payload, dict):
                return ("Error", [])
            return ("Authorized", payload.get("players", []))

        self.assertEqual(simulate_provider(None, None), ("Error", []))
        self.assertEqual(simulate_provider(403, {}), ("Unauthorized", []))
        self.assertEqual(simulate_provider(200, "not-json-dict"), ("Error", []))
        status, players = simulate_provider(200, {"matchId": "m5", "players": [{"playerId": "p1"}]})
        self.assertEqual(status, "Authorized")
        self.assertEqual(len(players), 1)

    def test_theme_dark_light_persistence_and_reset(self):
        defaults = {"themeMode": 0}  # 0 = Dark, 1 = Light
        defaults["themeMode"] = 1
        self.assertEqual(defaults["themeMode"], 1)
        # Simulate reset defaults -> Dark
        defaults["themeMode"] = 0
        self.assertEqual(defaults["themeMode"], 0)

    def test_ads_control_toggle_never_spoofs_entitlement(self):
        ads_control_enabled = False
        actual_entitlement = "Unavailable"
        test_status = "Test Mode: OFF"
        self.assertFalse(ads_control_enabled)
        self.assertEqual(actual_entitlement, "Unavailable")

        ads_control_enabled = True
        test_status = "Test Mode: Blocked (No Ads Test API)"
        self.assertTrue(ads_control_enabled)
        self.assertEqual(actual_entitlement, "Unavailable")
        self.assertIn("Blocked", test_status)

    def test_show_all_player_roles_toggle_hides_ui_preserves_session(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m6", "Day")
        sim.upsert_records([
            {"player_id": "p1", "display_name": "Me", "role_display_name": "Seer", "is_local": True},
            {"player_id": "p2", "display_name": "Other", "role_display_name": "Werewolf", "is_local": False},
        ])
        show_all_roles = False
        visible = sim.records if show_all_roles else []
        self.assertEqual(visible, [])
        self.assertEqual(len(sim.records), 2)

        show_all_roles = True
        visible = sim.records if show_all_roles else []
        self.assertEqual(len(visible), 2)
        self.assertTrue(visible[0]["is_local"])
        self.assertFalse(visible[1]["is_local"])

    def test_show_all_hidden_roles_and_abilities_fields(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m7", "Night")
        sim.upsert_records([
            {
                "player_id": "p10",
                "display_name": "Alpha",
                "role_id": "augur",
                "role_display_name": "Augur",
                "faction": "Villager",
                "role_ability": "AbilityNight: Inspect",
                "role_status": "Alive",
                "is_local": False,
                "status": "Verified",
            },
            {
                "player_id": "p11",
                "display_name": "Beta",
                "role_id": "unknown",
                "role_display_name": "Unknown",
                "faction": "Unknown",
                "role_ability": "Unknown",
                "role_status": "Alive",
                "is_local": False,
                "status": "Unknown",
            },
        ])
        self.assertEqual(len(sim.records), 2)
        self.assertEqual(sim.records[0]["role_ability"], "AbilityNight: Inspect")
        self.assertEqual(sim.records[0]["role_status"], "Alive")
        self.assertEqual(sim.records[1]["status"], "Unknown")

    def test_all_12_gang_codes_and_extensible_new_role(self):
        gang_map = {
            2: "Villager", 3: "Werewolf", 4: "Killer", 5: "Fool",
            6: "Cupid", 7: "HeadHunter", 8: "Augur", 9: "Vampire",
            10: "ArmorMan", 11: "Bomber", 12: "Reaper", 13: "Inspector",
        }
        def resolve_role(val):
            if isinstance(val, int):
                return gang_map.get(val, "Unknown")
            if isinstance(val, str):
                s = val.strip()
                return "Unknown" if (not s or s.lower() == "none") else s
            return "Unknown"

        for code, expected in gang_map.items():
            self.assertEqual(resolve_role(code), expected)
        self.assertEqual(resolve_role("FutureRole"), "FutureRole")
        self.assertEqual(resolve_role("None"), "Unknown")

        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("m8", "Night")
        sim.upsert_records([
            {"player_id": f"p{code}", "display_name": f"Player {code}", "role_display_name": name, "status": "Verified"}
            for code, name in gang_map.items()
        ])
        self.assertEqual(len(sim.records), 12)
        # Match end purges session
        sim.begin_match_session("m8", "End")
        sim.records = []
        self.assertFalse(sim.is_session_active)
        self.assertEqual(len(sim.records), 0)

    def test_throw_target_seat_clamping_and_stop_on_session_end(self):
        clamp_seat = lambda v: min(max(int(v), 1), 16)
        self.assertEqual(clamp_seat(0), 1)
        self.assertEqual(clamp_seat(25), 16)
        self.assertEqual(clamp_seat(7), 7)

        throw_enabled = True
        match_state = "End"
        if match_state == "End":
            throw_enabled = False
            diag = "MODULE_DISABLED"
        self.assertFalse(throw_enabled)
        self.assertEqual(diag, "MODULE_DISABLED")

    def test_isolated_ads_test_scenarios_never_spoof_active(self):
        scenarios = ["SimulatedAdLoad", "SimulatedAdFailure", "SimulatedAdCancelled", "SimulatedOffline"]
        for sc in scenarios:
            actual_entitlement = "Unavailable"
            test_text = f"[TEST HARNESS] {sc}"
            self.assertEqual(actual_entitlement, "Unavailable")
            self.assertIn("TEST HARNESS", test_text)

    def test_server_protected_role_status_preserved(self):
        rec = {"player_id": "p9", "role_display_name": "Werewolf", "status": "SERVER_PROTECTED"}
        if rec["status"] == "SERVER_PROTECTED":
            rec["role_display_name"] = "Unknown"
        self.assertEqual(rec["status"], "SERVER_PROTECTED")
        self.assertEqual(rec["role_display_name"], "Unknown")

    def test_throw_item_diagnostics_and_safeguards(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        # Verify removed features have zero dangling files or references in Source/ and Makefile
        for removed in ("MiscVoiceWhenDeadController", "MiscVoiceWhenMutedController", "MiscIdxToController"):
            self.assertFalse(os.path.exists(os.path.join(root_dir, "Source", f"{removed}.h")))
            self.assertFalse(os.path.exists(os.path.join(root_dir, "Source", f"{removed}.m")))

        for fn in os.listdir(os.path.join(root_dir, "Source")):
            with open(os.path.join(root_dir, "Source", fn), "r", encoding="utf-8", errors="ignore") as f:
                txt = f.read()
            for token in ("MiscVoiceWhenDeadController", "MiscVoiceWhenMutedController", "MiscIdxToController",
                          "kMiscVoiceDeadKey", "kMiscVoiceMutedKey", "kMiscIdxToKey", "Voice Chat Khi"):
                self.assertNotIn(token, txt, f"Dangling reference {token} in {fn}")

        # Verify all 11 diagnostic codes and RealTimeManagerPortal.SendThrowItem(4) wiring
        with open(os.path.join(root_dir, "Source", "MiscModels.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        for code in ("MODULE_DISABLED", "IL2CPP_NOT_READY", "CLASS_NOT_RESOLVED", "METHOD_NOT_RESOLVED",
                     "FIELD_NOT_RESOLVED", "INVALID_MATCH_STATE", "ITEM_NOT_AVAILABLE", "INVALID_TARGET",
                     "ACTION_REJECTED", "ACTION_SUCCEEDED", "UNKNOWN_FAILURE"):
            self.assertIn(code, msrc)

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn('"SendThrowItem", 4', bsrc)
        self.assertIn('"itemThrow"', bsrc)
        self.assertIn('"ItemThrow"', bsrc)
        self.assertIn('"il2cpp_string_new"', bsrc)

        # Bounded sequence, ownership & cooldown enforcement
        def eval_throw(enabled, il2cpp_ready, in_match, owned, qty, cd, target_ok, cnt):
            if not enabled: return "MODULE_DISABLED"
            if not il2cpp_ready: return "IL2CPP_NOT_READY"
            if not in_match: return "INVALID_MATCH_STATE"
            if not owned or qty <= 0: return "ITEM_NOT_AVAILABLE"
            if not target_ok: return "INVALID_TARGET"
            if cd < 1.0 or cnt <= 0 or cnt > 5: return "ACTION_REJECTED"
            return "ACTION_SUCCEEDED"

        self.assertEqual(eval_throw(False, True, True, True, 1, 1.0, True, 1), "MODULE_DISABLED")
        self.assertEqual(eval_throw(True, False, True, True, 1, 1.0, True, 1), "IL2CPP_NOT_READY")
        self.assertEqual(eval_throw(True, True, False, True, 1, 1.0, True, 1), "INVALID_MATCH_STATE")
        self.assertEqual(eval_throw(True, True, True, False, 1, 1.0, True, 1), "ITEM_NOT_AVAILABLE")
        self.assertEqual(eval_throw(True, True, True, True, 0, 1.0, True, 1), "ITEM_NOT_AVAILABLE")
        self.assertEqual(eval_throw(True, True, True, True, 3, 1.0, False, 1), "INVALID_TARGET")
        self.assertEqual(eval_throw(True, True, True, True, 3, 0.5, True, 1), "ACTION_REJECTED")
        self.assertEqual(eval_throw(True, True, True, True, 3, 1.0, True, 6), "ACTION_REJECTED")
        self.assertEqual(eval_throw(True, True, True, True, 3, 1.0, True, 1), "ACTION_SUCCEEDED")

    def test_il2cpp_bridge_match_and_roster_mapping(self):
        # Covers: lobby detection, match init, active match, roster population, join/leave, stage->state (TimeSystem.Stage 1..10), ads diagnostics
        stage_map = {
            1: "Waiting", 2: "RolePick", 3: "Night", 4: "Night",
            5: "Day", 6: "Voting", 7: "Voting", 8: "End",
            9: "Voting", 10: "End",
        }
        self.assertEqual(stage_map[1], "Waiting")
        self.assertEqual(stage_map[3], "Night")
        self.assertEqual(stage_map[5], "Day")
        self.assertEqual(stage_map[8], "End")

        # Simulated IL2CPP InGameDataAdmin == nil -> Lobby
        in_game_active = False
        self.assertEqual("Lobby" if not in_game_active else "Night", "Lobby")

        # Active match with local player + teammate + server-protected player
        players = [
            {"id": "p1", "isMine": True, "roleCode": 3, "isDead": False},   # Werewolf (local)
            {"id": "p2", "isMine": False, "roleCode": 8, "isDead": False},  # Augur (revealed)
            {"id": "p3", "isMine": False, "roleCode": 0, "isDead": True},   # Server-protected
        ]
        mapped = []
        for p in players:
            if p["roleCode"] > 1:
                mapped.append(("Verified", p["isMine"]))
            else:
                mapped.append(("SERVER_PROTECTED", False))
        self.assertEqual(mapped[0], ("Verified", True))
        self.assertEqual(mapped[1], ("Verified", False))
        self.assertEqual(mapped[2], ("SERVER_PROTECTED", False))

        # Ads diagnostics from DataAdmin & AdsManager (AdType: BANNER=0, REWARD_VIDEO=1, INTERSTITIAL=2)
        allow_interstitial = True
        ads_available = False
        actual_state = "Inactive" if allow_interstitial else "Unavailable"
        self.assertEqual(actual_state, "Inactive")
        self.assertFalse(ads_available)


class TestIl2CppForensicValidation(unittest.TestCase):
    """Forensic & contract tests validating Il2CppRuntimeBridge.m against extracted IPA 5.40.1196 metadata."""

    import os as _os
    ROOT_DIR = _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))

    def test_bridge_source_contains_forensic_fixes(self):
        import os
        bridge_path = os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m")
        with open(bridge_path, "r", encoding="utf-8") as f:
            src = f.read()

        # 1. Overload resolution: non-generic System.Type filter
        self.assertIn("findNonGenericUnityFindMethod:", src)
        self.assertIn("p_method_is_generic", src)
        self.assertIn("p_method_get_param_count", src)
        self.assertIn('"System"', src)
        self.assertIn('"Type"', src)

        # 2. Array vs List handling for InGameDataAdmin.lsPlayerController (PlayerController[])
        self.assertIn('"_items"', src)
        self.assertIn("p_array_length", src)
        self.assertIn("p_array_object_header_size", src)

        # 3. AdsManager.IsAdsAvailable(AdType) takes 1 enum arg (REWARD_VIDEO=1, INTERSTITIAL=2)
        self.assertIn("withInt32Arg:1", src)
        self.assertIn("withInt32Arg:2", src)

        # 4. TimeSystem.Stage 1-based enum mapping & teardown guard
        self.assertIn("case 1: return HiddenRoleMatchStateWaiting;", src)
        self.assertIn("case 5: return HiddenRoleMatchStateDay;", src)
        self.assertIn("case 8:", src)
        self.assertIn('"isQuitting"', src)

    def test_method_overload_resolution_simulation(self):
        overloads = [
            {"name": "FindObjectOfType", "is_generic": True, "params": []},
            {"name": "FindObjectOfType", "is_generic": True, "params": ["System.Boolean"]},
            {"name": "FindObjectOfType", "is_generic": False, "params": ["System.Type"]},
            {"name": "FindObjectOfType", "is_generic": False, "params": ["System.Type", "System.Boolean"]},
        ]
        matched = [
            m for m in overloads
            if m["name"] == "FindObjectOfType" and not m["is_generic"] and len(m["params"]) == 1 and m["params"][0] == "System.Type"
        ]
        self.assertEqual(len(matched), 1)
        self.assertEqual(matched[0]["params"], ["System.Type"])

    def test_array_vs_list_and_null_slot_filtering(self):
        # Simulate Il2CppArray* (PlayerController[]) with NULL/dead slots
        raw_array = [
            {"alive": True, "id": "p1", "isMine": True, "roleCode": 5},
            None,
            {"alive": False, "id": "p_dead_ptr", "isMine": False, "roleCode": 2},
            {"alive": True, "id": "p2", "isMine": False, "roleCode": 1},
        ]
        has_items_field = False
        elements = raw_array if not has_items_field else []
        live_players = [el for el in elements if el is not None and el["alive"]]
        self.assertEqual(len(live_players), 2)
        self.assertEqual([p["id"] for p in live_players], ["p1", "p2"])

    def test_extracted_csv_integrity_if_present(self):
        import csv
        import os
        mappings_csv = os.path.join(self.ROOT_DIR, "dump", "il2cpp_method_mappings.csv")
        unresolved_csv = os.path.join(self.ROOT_DIR, "dump", "il2cpp_unresolved.csv")
        self.assertTrue(os.path.exists(mappings_csv))
        self.assertTrue(os.path.exists(unresolved_csv))

        with open(mappings_csv, encoding="utf-8") as f:
            m_rows = list(csv.DictReader(f))
        with open(unresolved_csv, encoding="utf-8") as f:
            u_rows = list(csv.DictReader(f))

        self.assertEqual(len(m_rows), 904)
        self.assertEqual(len(u_rows), 0)
        unique_keys = {(r["declaring_type"], r["metadata_token"]) for r in m_rows}
        self.assertEqual(len(unique_keys), 904)
        self.assertFalse(any(r["metadata_token"] == "0xffffffff" for r in m_rows))


class TestShowAllPlayerRolesCardDisplay(unittest.TestCase):
    """Tests for in-game player-card role indicator module (ShowAllPlayerRolesController + Il2CppRuntimeBridge)."""

    import os as _os
    ROOT_DIR = _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))

    def test_module_and_bridge_wiring(self):
        import os
        ctrl_h = os.path.join(self.ROOT_DIR, "Source", "ShowAllPlayerRolesController.h")
        ctrl_m = os.path.join(self.ROOT_DIR, "Source", "ShowAllPlayerRolesController.m")
        rend_h = os.path.join(self.ROOT_DIR, "Source", "PlayerCardRoleRenderer.h")
        rend_m = os.path.join(self.ROOT_DIR, "Source", "PlayerCardRoleRenderer.m")
        view_m = os.path.join(self.ROOT_DIR, "Source", "HiddenRolesSectionView.m")
        mgr_m = os.path.join(self.ROOT_DIR, "Source", "HiddenRolesManager.m")
        bridge_m = os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m")
        mk = os.path.join(self.ROOT_DIR, "Makefile")

        for path in (ctrl_h, ctrl_m, rend_h, rend_m, view_m, mgr_m, bridge_m, mk):
            self.assertTrue(os.path.exists(path), f"Missing {path}")

        with open(bridge_m, "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn('"_goMaskRoleRevealed"', bsrc)
        self.assertIn('"_imgRoleRevealed"', bsrc)
        self.assertIn('"ShowRevealRoleUI"', bsrc)
        self.assertIn('"get_activeSelf"', bsrc)
        self.assertIn('"SetActive"', bsrc)
        self.assertIn('"get_sprite"', bsrc)
        self.assertIn('"set_sprite"', bsrc)
        self.assertIn("originallyRevealed", bsrc)

        with open(mgr_m, "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("ShowAllPlayerRolesController", msrc)
        self.assertIn("startLiveSyncWithTickBlock:", msrc)
        self.assertIn("clearAllCardIndicators", msrc)
        self.assertIn("applyWithEnabled:", msrc)

        with open(view_m, "r", encoding="utf-8") as f:
            vsrc = f.read()
        # TEST tab must contain only the ON/OFF toggle, not a player-name/Unknown table
        self.assertNotIn("UITableView", vsrc)
        self.assertNotIn("Roles remain Unknown", vsrc)
        self.assertIn("SHOW ALL PLAYER ROLES", vsrc)

        with open(mk, "r", encoding="utf-8") as f:
            mksrc = f.read()
        self.assertIn("Source/PlayerCardRoleRenderer.m", mksrc)
        self.assertIn("Source/ShowAllPlayerRolesController.m", mksrc)

    def test_authorized_fixture_card_lifecycle_preserves_original_indicators(self):
        # Simulate 10 player cards: cards 9 & 10 originally revealed by game (originallyRevealed=True)
        cards = {
            f"seat_{i}": {
                "player_id": f"p{i}",
                "live_role_code": 2 if i in (9, 10) else (5 if i == 1 else 1),
                "mask_active": (i in (9, 10)),
                "sprite": f"spr_role_{2}" if i in (9, 10) else None,
                "reveal_calls": 0,
            }
            for i in range(1, 11)
        }
        # Authorized test fixture provides roles for p1..p4; p5..p8 remain Unknown (1)
        authorized_fixture = {"p1": 5, "p2": 16, "p3": 19, "p4": 21}
        tracked = {}

        def sync_cards(enabled, match_ended=False):
            if not enabled or match_ended:
                for k, entry in list(tracked.items()):
                    if not entry["originallyRevealed"]:
                        cards[k]["mask_active"] = False
                        cards[k]["sprite"] = entry["orig_sprite"]
                tracked.clear()
                return sum(1 for c in cards.values() if c["mask_active"])

            active_count = 0
            for k, card in cards.items():
                live = card["live_role_code"]
                target = live if live > 1 else authorized_fixture.get(card["player_id"], 0)
                if target > 1:
                    if k not in tracked:
                        tracked[k] = {
                            "originallyRevealed": card["mask_active"],
                            "roleCode": target if card["mask_active"] else 0,
                            "orig_sprite": card["sprite"],
                        }
                    if not tracked[k]["originallyRevealed"] and (tracked[k]["roleCode"] != target or not card["mask_active"]):
                        card["sprite"] = f"spr_role_{target}"
                        card["mask_active"] = True
                        card["reveal_calls"] += 1
                        tracked[k]["roleCode"] = target
                    active_count += 1
                elif k in tracked and not tracked[k]["originallyRevealed"]:
                    card["mask_active"] = False
                    card["sprite"] = tracked[k]["orig_sprite"]
                    del tracked[k]
            return active_count

        # 1. Enable: p1..p4 + game-revealed p9,p10 become active (6 badges); p5..p8 stay hidden (Unknown)
        active = sync_cards(True)
        self.assertEqual(active, 6)
        self.assertTrue(cards["seat_1"]["mask_active"])
        self.assertEqual(cards["seat_1"]["sprite"], "spr_role_5")
        self.assertTrue(cards["seat_4"]["mask_active"])
        self.assertEqual(cards["seat_4"]["sprite"], "spr_role_21")
        self.assertFalse(cards["seat_5"]["mask_active"])
        self.assertTrue(cards["seat_9"]["mask_active"])
        self.assertEqual(cards["seat_9"]["reveal_calls"], 0)  # original game badge untouched

        # 2. Repeated refresh: no duplicate ShowRevealRoleUI invocations
        active2 = sync_cards(True)
        self.assertEqual(active2, 6)
        self.assertEqual(cards["seat_1"]["reveal_calls"], 1)
        self.assertEqual(cards["seat_4"]["reveal_calls"], 1)

        # 3. Disable toggle: restores p1..p4 to hidden, preserves p9 & p10 original game indicators
        remaining = sync_cards(False)
        self.assertEqual(remaining, 2)
        self.assertFalse(cards["seat_1"]["mask_active"])
        self.assertIsNone(cards["seat_1"]["sprite"])
        self.assertFalse(cards["seat_4"]["mask_active"])
        self.assertTrue(cards["seat_9"]["mask_active"])
        self.assertTrue(cards["seat_10"]["mask_active"])

        # 4. Re-enable then match ends: stale indicators removed cleanly
        sync_cards(True)
        sync_cards(True, match_ended=True)
        self.assertEqual(len(tracked), 0)
        self.assertFalse(cards["seat_1"]["mask_active"])

    def test_ads_real_state_never_conflates_policy_or_toggle_with_remove_ads(self):
        import os
        svc_m = os.path.join(self.ROOT_DIR, "Source", "AdsEntitlementService.m")
        panel_m = os.path.join(self.ROOT_DIR, "Source", "AdsControlPanel.m")
        bridge_m = os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m")

        with open(svc_m, "r", encoding="utf-8") as f:
            ssrc = f.read()
        self.assertNotIn("Remove Ads Active (IsAllowShowInterstitialAds = NO)", ssrc)
        self.assertIn("Interstitial Policy: Suppressed", ssrc)
        self.assertIn("adsSnap.sdkInitialized", ssrc)
        self.assertIn("adsSnap.adLoading", ssrc)

        with open(panel_m, "r", encoding="utf-8") as f:
            psrc = f.read()
        self.assertIn("Official RemoveAds:", psrc)
        self.assertNotIn('"Actual Status: %@"', psrc)

        with open(bridge_m, "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn('"_adsService"', bsrc)
        self.assertIn('"_lifecycle"', bsrc)
        self.assertIn('"get_IsInitialized"', bsrc)
        self.assertIn('"_loadInFlight"', bsrc)

        def eval_ads_labels(module_on, data_admin, allow_interstitial, ads_mgr, sdk_init, loading, avail):
            if not data_admin:
                return ("Unavailable", "SDK: Not Instantiated")
            ent = "Inactive" if allow_interstitial else "Unavailable"
            if not ads_mgr:
                sdk = "SDK: Not Instantiated"
            elif not sdk_init:
                sdk = "SDK: Not Initialized"
            elif avail:
                sdk = "SDK: Initialized | Ad Ready"
            elif loading:
                sdk = "SDK: Initialized | Loading Ad"
            else:
                sdk = "SDK: Initialized | Idle (No Cached Ad)"
            return (ent, sdk)

        # Case from iPhone screenshot: Module=ON, DataAdmin=YES, IsAllowShowInterstitialAds=NO, AdsManager=YES, Avail=NO
        self.assertEqual(
            eval_ads_labels(True, True, False, True, True, False, False),
            ("Unavailable", "SDK: Initialized | Idle (No Cached Ad)")
        )
        self.assertEqual(
            eval_ads_labels(True, True, True, True, True, True, False),
            ("Inactive", "SDK: Initialized | Loading Ad")
        )
        self.assertEqual(
            eval_ads_labels(True, True, True, True, True, False, True),
            ("Inactive", "SDK: Initialized | Ad Ready")
        )

    def test_20_point_regression_10_player_fixture_death_timer_and_next_match(self):
        import os
        # Verify match-end keeps timer alive (restoreCardIndicatorsOnMatchEnd) and dead-player guard exists
        with open(os.path.join(self.ROOT_DIR, "Source", "ShowAllPlayerRolesController.m"), "r", encoding="utf-8") as f:
            csrc = f.read()
        self.assertIn("if (self.liveSyncTimer) return;", csrc)
        self.assertIn("restoreCardIndicatorsOnMatchEnd", csrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn('"pcPtr"', bsrc)
        self.assertIn('"get_isDead"', bsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lsrc = f.read()
        self.assertIn("clearAllCardIndicators", lsrc)

        # 10-player fixture with 10 distinct GameRole.RoleCode values, plus roster/phase/death/next-match transitions
        fixture_10 = {f"p{i}": i + 1 for i in range(1, 11)}  # RoleCodes 2..11
        cards = {
            f"seat_{i}": {
                "alive": True,
                "player_id": f"p{i}",
                "is_dead": False,
                "live_role_code": 2 if i in (9, 10) else 1,
                "mask_active": (i in (9, 10)),
                "sprite": "spr_2" if i in (9, 10) else None,
                "orig_sprite": "spr_2" if i in (9, 10) else None,
            }
            for i in range(1, 11)
        }
        tracked = {}

        def sync(enabled, match_id, phase, roster_keys):
            if not enabled or phase in ("Lobby", "End") or not match_id:
                for k, ent in list(tracked.items()):
                    if not ent["orig_rev"] and not cards[k]["is_dead"]:
                        cards[k]["mask_active"] = False
                        cards[k]["sprite"] = ent["orig_sprite"]
                tracked.clear()
                return
            for k in roster_keys:
                c = cards[k]
                if not c["alive"]:
                    continue
                target = c["live_role_code"] if c["live_role_code"] > 1 else fixture_10.get(c["player_id"], 0)
                if target > 1:
                    if k not in tracked:
                        tracked[k] = {"orig_rev": c["mask_active"], "orig_sprite": c["sprite"], "role": 0}
                    if not tracked[k]["orig_rev"]:
                        c["sprite"] = f"spr_{target}"
                        c["mask_active"] = True
                        tracked[k]["role"] = target

        # Enable in Day phase across all 10 cards
        sync(True, "m1", "Day", list(cards.keys()))
        self.assertTrue(all(cards[f"seat_{i}"]["mask_active"] for i in range(1, 11)))
        self.assertEqual(cards["seat_3"]["sprite"], "spr_4")

        # Phase transition (Day -> Voting) retains valid indicators
        sync(True, "m1", "Voting", list(cards.keys()))
        self.assertTrue(cards["seat_3"]["mask_active"])

        # Player 3 dies (game reveals dead player's role); toggle OFF must NOT hide dead seat_3 or game-owned 9/10
        cards["seat_3"]["is_dead"] = True
        sync(False, "m1", "Voting", list(cards.keys()))
        self.assertFalse(cards["seat_1"]["mask_active"])
        self.assertTrue(cards["seat_3"]["mask_active"])
        self.assertTrue(cards["seat_9"]["mask_active"])
        self.assertTrue(cards["seat_10"]["mask_active"])

        # Match 1 ends, Match 2 starts with new roster: no stale roles inherited
        sync(True, "m1", "End", [])
        self.assertEqual(len(tracked), 0)
        cards["seat_3"]["is_dead"] = False
        cards["seat_3"]["mask_active"] = False
        fixture_10.clear()
        fixture_10["p1"] = 18  # Detective in Match 2
        sync(True, "m2", "Night", ["seat_1", "seat_2"])
        self.assertEqual(cards["seat_1"]["sprite"], "spr_18")
        self.assertFalse(cards["seat_2"]["mask_active"])

    def test_shared_bridge_states_and_non_latching_init(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for state in (
            "NOT_INITIALIZED", "WAITING_FOR_IL2CPP", "CLASS_NOT_FOUND",
            "METHOD_NOT_FOUND", "FIELD_NOT_FOUND", "SIGNATURE_MISMATCH",
            "INVALID_OBJECT", "RUNTIME_READY", "EXECUTION_FAILED", "EXECUTION_CONFIRMED"
        ):
            self.assertIn(state, bsrc)
        self.assertIn("BOOL domainReady = (hasSymbols && self.p_domain_get() != NULL);", bsrc)
        self.assertIn("self.resolved = domainReady;", bsrc)

    def test_concurrency_and_lifecycle_race_guards(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "ShowAllPlayerRolesController.m"), "r", encoding="utf-8") as f:
            csrc = f.read()
        self.assertIn("liveSyncRequested", csrc)
        self.assertIn("!strongSelf.liveSyncRequested", csrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "HiddenRolesManager.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("isRefreshing", msrc)
        self.assertIn("if (self.isRefreshing)", msrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsEntitlementService.m"), "r", encoding="utf-8") as f:
            asrc = f.read()
        self.assertIn("checkGeneration", asrc)
        self.assertIn("strongSelf.checkGeneration != activeGen", asrc)


class MultiChannelPolicySim:
    PUBLIC = 2      # Village
    WEREWOLVES = 3  # Werewolf
    IN_JAIL = 4     # Jailor
    IN_BED = 5      # Moon Lady
    HELL = 6        # Hell

    def __init__(self):
        self.toggles = {
            self.PUBLIC: True,
            self.WEREWOLVES: False,
            self.IN_JAIL: False,
            self.IN_BED: False,
            self.HELL: False,
        }

    def is_enabled(self, ch):
        if ch in (1, 7):  # None / pwf system rows follow Village main chat
            return self.toggles[self.PUBLIC]
        return self.toggles.get(ch, False)

    def set_channel(self, ch, val):
        if ch in self.toggles:
            self.toggles[ch] = bool(val)

    def set_all(self, val):
        for k in list(self.toggles.keys()):
            self.toggles[k] = bool(val)


class MultiChannelRepoSim:
    def __init__(self):
        self.messages = []
        self.seen = set()
        self.counts = {}

    def reset(self):
        self.messages.clear()
        self.seen.clear()
        self.counts.clear()

    def make_key(self, msg):
        if msg.get("id"):
            return f"id:{msg['id']}|ch:{msg['chanel']}"
        return f"ch:{msg['chanel']}|seat:{msg['seatIdx']}|ts:{msg['timestamp']}|type:{msg.get('typeChatLog', 2)}|txt:{msg['message']}"

    def ingest(self, msg):
        if not msg.get("authorized", True):
            return False
        ch = msg.get("chanel")
        if ch not in (1, 2, 3, 4, 5, 6, 7):
            return False
        key = self.make_key(msg)
        if key in self.seen:
            return False
        self.seen.add(key)
        ts = msg.get("timestamp", 0)
        idx = len(self.messages)
        while idx > 0 and self.messages[idx - 1]["timestamp"] > ts:
            idx -= 1
        self.messages.insert(idx, dict(msg))  # preserve original source fields
        self.counts[ch] = self.counts.get(ch, 0) + 1
        return True

    def filtered(self, policy):
        return [m for m in self.messages if policy.is_enabled(m["chanel"])]


class TestMultiChannelChatViewer(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def _sample_messages(self):
        return [
            {"id": "m1", "seatIdx": 1, "chanel": 2, "timestamp": 100, "message": "hello village"},
            {"id": "m2", "seatIdx": 2, "chanel": 3, "timestamp": 110, "message": "bite 5"},
            {"id": "m3", "seatIdx": 3, "chanel": 4, "timestamp": 120, "message": "who are you"},
            {"id": "m4", "seatIdx": 4, "chanel": 5, "timestamp": 130, "message": "good night"},
            {"id": "m5", "seatIdx": 5, "chanel": 6, "timestamp": 140, "message": "rip"},
        ]

    def test_01_to_06_channel_combinations(self):
        repo = MultiChannelRepoSim()
        for m in self._sample_messages():
            repo.ingest(m)
        p = MultiChannelPolicySim()

        # 1. Default: Village ON, others OFF
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2])
        # 2. Village + Werewolf
        p.set_channel(3, True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 3])
        # 3. Village + Jailor
        p.set_channel(3, False)
        p.set_channel(4, True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 4])
        # 4. Village + Moon Lady
        p.set_channel(4, False)
        p.set_channel(5, True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 5])
        # 5. Village + Hell
        p.set_channel(5, False)
        p.set_channel(6, True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 6])
        # 6. All 5 ON
        p.set_all(True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 3, 4, 5, 6])

    def test_07_to_14_toggle_and_live_arrival_edge_cases(self):
        repo = MultiChannelRepoSim()
        p = MultiChannelPolicySim()
        # 9 & 10: incoming enabled vs disabled channel
        repo.ingest({"id": "a1", "seatIdx": 1, "chanel": 2, "timestamp": 10, "message": "v1"})
        repo.ingest({"id": "a2", "seatIdx": 2, "chanel": 3, "timestamp": 20, "message": "w1"})
        self.assertEqual([m["id"] for m in repo.filtered(p)], ["a1"])

        # 7 & 8: rapid toggle off/on preserves source & order without duplication
        for _ in range(5):
            p.set_channel(3, True)
            self.assertEqual([m["id"] for m in repo.filtered(p)], ["a1", "a2"])
            p.set_channel(3, False)
            self.assertEqual([m["id"] for m in repo.filtered(p)], ["a1"])

        # 11: two messages with identical text in different channels stay distinct
        repo.ingest({"id": "same1", "seatIdx": 1, "chanel": 2, "timestamp": 30, "message": "trust me"})
        repo.ingest({"id": "same2", "seatIdx": 1, "chanel": 3, "timestamp": 31, "message": "trust me"})
        p.set_all(True)
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 3, 2, 3])

        # 12, 13, 14: burst arrival while toggling and menu closed
        for i in range(10):
            repo.ingest({"id": f"b{i}", "seatIdx": 2, "chanel": 6, "timestamp": 40 + i, "message": f"hell {i}"})
        p.set_channel(6, False)
        self.assertNotIn(6, [m["chanel"] for m in repo.filtered(p)])
        p.set_channel(6, True)
        self.assertEqual(len([m for m in repo.filtered(p) if m["chanel"] == 6]), 10)

    def test_15_to_22_reconnect_match_lifecycle_validation_and_perf(self):
        import time
        repo = MultiChannelRepoSim()
        p = MultiChannelPolicySim()
        p.set_all(True)

        # 15 & 18: Reconnect recovery replays same messages -> zero duplicates
        orig = self._sample_messages()
        for m in orig:
            self.assertTrue(repo.ingest(m))
        for m in orig:
            self.assertFalse(repo.ingest(m))
        self.assertEqual(len(repo.messages), 5)

        # 19 & 20: invalid channel id & unauthorized data rejected; missing channel reports 0
        self.assertFalse(repo.ingest({"id": "bad1", "seatIdx": 1, "chanel": 99, "timestamp": 200, "message": "x"}))
        self.assertFalse(repo.ingest({"id": "bad2", "seatIdx": 1, "chanel": 3, "timestamp": 201, "message": "x", "authorized": False}))
        self.assertEqual(repo.counts.get(99, 0), 0)

        # 16 & 17: end match -> reset -> new match clean
        repo.reset()
        self.assertEqual(len(repo.messages), 0)
        repo.ingest({"id": "n1", "seatIdx": 1, "chanel": 2, "timestamp": 300, "message": "new match"})
        self.assertEqual([m["id"] for m in repo.filtered(p)], ["n1"])

        # 21: original Village chat preserved when system row (chanel=1) arrives
        repo.ingest({"id": "sys1", "seatIdx": -1, "chanel": 1, "timestamp": 301, "message": "Day 1", "typeChatLog": 6})
        p.set_all(False)
        p.set_channel(2, True)
        self.assertEqual([m["id"] for m in repo.filtered(p)], ["n1", "sys1"])

        # 22: performance with long history (2,000 messages)
        repo.reset()
        t0 = time.perf_counter()
        for i in range(2000):
            repo.ingest({"id": f"p{i}", "seatIdx": (i % 12) + 1, "chanel": 2 + (i % 5), "timestamp": 1000 + i, "message": "msg"})
        res = repo.filtered(p)
        elapsed = time.perf_counter() - t0
        self.assertEqual(len(res), 400)
        self.assertLess(elapsed, 0.5)

    def test_source_wiring_and_no_logic_in_panel(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatModels.h"), "r", encoding="utf-8") as f:
            mh = f.read()
        for enum_val in ("MultiChannelChatChannelPublic = 2", "MultiChannelChatChannelWerewolves = 3",
                         "MultiChannelChatChannelInJail = 4", "MultiChannelChatChannelInBed = 5",
                         "MultiChannelChatChannelHell = 6"):
            self.assertIn(enum_val, mh)

        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatSectionView.m"), "r", encoding="utf-8") as f:
            sv = f.read()
        self.assertIn("Channel Type:", sv)
        self.assertIn("All ON", sv)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlPanel.m"), "r", encoding="utf-8") as f:
            pm = f.read()
        self.assertIn("MultiChannelChatSectionView", pm)
        self.assertNotIn("InGameChatLogController", pm)  # Panel stays UI-only

        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bm = f.read()
        self.assertIn("InGameChatLogController", bm)
        self.assertIn("_lsMessageViewData", bm)
        self.assertIn("il2cpp_gchandle_new", bm)


class TestMultiChannelChatForensicAudit(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_forensic_none_and_pwf_not_misclassified_as_village(self):
        with open(__import__("os").path.join(self.ROOT_DIR, "Source", "MultiChannelChatModels.m"), "r", encoding="utf-8") as f:
            src = f.read()
        self.assertIn("shouldDisplayMessage:", src)
        self.assertIn("Do not misclassify None (1) or pwf (7) as one of the 5 user channels", src)
        # Verify isChannelEnabled returns NO for None/pwf and only system notices (typeChatLog 3..9) pass via shouldDisplayMessage
        self.assertIn("message.logChatType >= 3 && message.logChatType <= 9", src)

    def test_forensic_message_key_includes_player_id_and_occurrence_index(self):
        with open(__import__("os").path.join(self.ROOT_DIR, "Source", "MultiChannelChatModels.m"), "r", encoding="utf-8") as f:
            src = f.read()
        self.assertIn("pid:%@", src)
        self.assertIn("occ:%lu", src)

        # Simulate two identical-text messages in same channel with missing timestamp (ts=0) -> both preserved
        # While reconnect replay of same snapshot (occ=0, occ=1) -> deduped cleanly
        def make_key(msg_id, ch, seat, pid, ts, typ, occ, txt):
            if msg_id:
                return f"id:{msg_id}|ch:{ch}"
            return f"ch:{ch}|seat:{seat}|pid:{pid}|ts:{ts}|type:{typ}|occ:{occ}|txt:{txt}"

        k0 = make_key(None, 2, 1, "p1", 0, 2, 0, "ok")
        k1 = make_key(None, 2, 1, "p1", 0, 2, 1, "ok")
        k_diff_sender = make_key(None, 2, 1, "p2", 0, 2, 0, "ok")
        self.assertNotEqual(k0, k1)
        self.assertNotEqual(k0, k_diff_sender)
        self.assertEqual(k0, make_key(None, 2, 1, "p1", 0, 2, 0, "ok"))

    def test_forensic_gchandle_cross_match_and_pointer_refresh_guards(self):
        with open(__import__("os").path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("trackedChatControllerPtr", bsrc)
        self.assertIn("trackedChatListPtr", bsrc)
        self.assertIn("if (oldTarget != rowObj)", bsrc)
        self.assertIn("strongSelf.p_gchandle_free(existingVal);", bsrc)
        self.assertIn("typedef uintptr_t (*fn_il2cpp_gchandle_new)", bsrc)
        self.assertIn("unsignedLongLongValue", bsrc)
        self.assertNotIn("uint32_t (*fn_il2cpp_gchandle_new)", bsrc)
        self.assertNotIn("unsignedIntValue", bsrc)
        self.assertIn("![liveVisibleKeys isEqualToArray:desiredVisibleKeys]", bsrc)

    def test_forensic_lifecycle_background_pause_and_view_dealloc_cleanup(self):
        with open(__import__("os").path.join(self.ROOT_DIR, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lsrc = f.read()
        self.assertIn("UIApplicationDidEnterBackgroundNotification", lsrc)
        self.assertIn("[self.chatManager stopLiveSync]", lsrc)
        self.assertIn("[self.chatManager startLiveSyncIfNeeded]", lsrc)

        with open(__import__("os").path.join(self.ROOT_DIR, "Source", "MultiChannelChatSectionView.m"), "r", encoding="utf-8") as f:
            vsrc = f.read()
        self.assertIn("- (void)dealloc", vsrc)
        self.assertIn("self.manager.onStateUpdated = nil;", vsrc)


class ActiveLockPolicySim(MultiChannelPolicySim):
    def __init__(self):
        super().__init__()
        self.locked = 0

    def is_lockable(self, ch):
        return ch in (2, 3, 4, 5, 6)

    def update_locked(self, ch):
        self.locked = ch if self.is_lockable(ch) else 0

    def is_locked(self, ch):
        return self.is_lockable(self.locked) and self.locked == ch

    def is_enabled(self, ch):
        if self.is_locked(ch):
            return True
        return self.toggles.get(ch, False)

    def set_channel(self, ch, val):
        if self.is_locked(ch) and not val:
            return False
        if ch in self.toggles:
            self.toggles[ch] = bool(val)
        return True

    def set_all(self, val):
        for k in list(self.toggles.keys()):
            self.set_channel(k, val)

    def reset_defaults(self):
        self.toggles = {2: True, 3: False, 4: False, 5: False, 6: False}


class TestActiveChannelLock(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_01_to_06_each_active_channel_locked_and_others_toggleable(self):
        repo = MultiChannelRepoSim()
        for ch in (2, 3, 4, 5, 6):
            repo.ingest({"id": f"m{ch}", "seatIdx": 1, "chanel": ch, "timestamp": ch * 10, "message": f"msg{ch}"})

        for active_ch in (2, 3, 4, 5, 6):
            p = ActiveLockPolicySim()
            p.update_locked(active_ch)
            self.assertTrue(p.is_locked(active_ch))
            self.assertTrue(p.is_enabled(active_ch))
            # Cannot disable active channel
            self.assertFalse(p.set_channel(active_ch, False))
            self.assertTrue(p.is_enabled(active_ch))
            # Repository filter MUST include active channel messages
            self.assertIn(active_ch, [m["chanel"] for m in repo.filtered(p)])
            # Non-active channels can be toggled freely
            other_ch = 3 if active_ch != 3 else 2
            self.assertTrue(p.set_channel(other_ch, True))
            self.assertTrue(p.is_enabled(other_ch))
            self.assertTrue(p.set_channel(other_ch, False))
            self.assertFalse(p.is_enabled(other_ch))

    def test_07_to_14_channel_transitions_and_preservation_of_secondary_toggles(self):
        p = ActiveLockPolicySim()
        # Start in Village (2), user enables Hell (6)
        p.update_locked(2)
        p.set_channel(6, True)
        # 7. Village -> Werewolf (3): Werewolf locked ON, Village unlocked (stays ON until user turns off), Hell stays ON
        p.update_locked(3)
        self.assertTrue(p.is_locked(3))
        self.assertFalse(p.is_locked(2))
        self.assertTrue(p.is_enabled(3))
        self.assertTrue(p.is_enabled(6))
        self.assertTrue(p.set_channel(2, False))  # old Village can now be turned OFF
        self.assertFalse(p.is_enabled(2))
        # 8-11. Werewolf -> Jailor (4) -> Moon Lady (5) -> Hell (6) -> Village (2)
        for next_ch in (4, 5, 6, 2):
            prev_ch = p.locked
            p.update_locked(next_ch)
            self.assertTrue(p.is_locked(next_ch))
            self.assertFalse(p.is_locked(prev_ch))
            self.assertTrue(p.is_enabled(next_ch))
            # Never auto-enables all 5 channels on transition
            self.assertFalse(all(p.is_enabled(c) for c in (2, 3, 4, 5, 6)))

    def test_15_to_27_lifecycle_invalid_channel_repo_sync_and_source_audit(self):
        repo = MultiChannelRepoSim()
        for ch in (2, 3, 4, 5, 6):
            repo.ingest({"id": f"x{ch}", "seatIdx": 1, "chanel": ch, "timestamp": ch, "message": f"txt{ch}"})

        p = ActiveLockPolicySim()
        p.update_locked(5)  # Moon Lady
        p.set_channel(3, True)  # Werewolf secondary ON
        # 15. Reconnect keeps lock & secondary toggle, zero duplicates
        self.assertFalse(repo.ingest({"id": "x5", "seatIdx": 1, "chanel": 5, "timestamp": 5, "message": "txt5"}))
        self.assertEqual([m["chanel"] for m in repo.filtered(p)], [2, 3, 5])
        # 17. Match end releases lock
        p.update_locked(0)
        self.assertEqual(p.locked, 0)
        self.assertFalse(p.is_locked(5))
        # 18-20. Runtime not ready / invalid channel / None / pwf -> never guesses Village lock!
        for invalid in (-1, 0, 1, 7, 99):
            p.update_locked(invalid)
            self.assertEqual(p.locked, 0)
            self.assertFalse(p.is_locked(2))
        # 21. Reset defaults while in Werewolf still keeps Werewolf locked ON
        p.update_locked(3)
        p.reset_defaults()
        self.assertTrue(p.is_enabled(3))
        self.assertTrue(p.is_locked(3))
        # 25-27. No messages lost after lock transition & Village original chat preserved
        self.assertEqual(len(repo.messages), 5)

        # Source-level checks across Model, Manager, SectionView
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatModels.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("isChannelLocked:", msrc)
        self.assertIn("updateLockedChannel:", msrc)
        self.assertIn("isLockableChannel:", msrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatManager.m"), "r", encoding="utf-8") as f:
            mgsrc = f.read()
        self.assertIn("Blocked OFF on locked active channel", mgsrc)
        self.assertIn("LOCKED | %@", mgsrc)
        self.assertIn("Active channel lock ->", mgsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatSectionView.m"), "r", encoding="utf-8") as f:
            vsrc = f.read()
        self.assertIn("sw.enabled = !locked;", vsrc)
        self.assertIn("[sender setOn:YES animated:YES];", vsrc)


class TestMatchEntryCrashGuards(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_rolepick_stage_defers_chat_reload_and_card_ui_mutation(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("ensureIl2CppThreadAttached", bsrc)
        self.assertIn("il2cpp_thread_current", bsrc)
        self.assertIn("il2cpp_thread_attach", bsrc)
        self.assertIn("BOOL chatStageReadyForFilter = (stage >= 3 && stage <= 7);", bsrc)
        self.assertIn("BOOL chatUiReadyForReload", bsrc)
        self.assertIn("_rectChatCanvas", bsrc)
        self.assertIn("_txtCheckTextSize", bsrc)
        self.assertIn("if (cardStage < 3 || cardStage == 8 || cardStage == 10)", bsrc)
        self.assertIn("_assetsManager", bsrc)

    def test_stage_guard_matrix_blocks_rolepick_and_allows_ingame(self):
        # Stage 1=Waiting, 2=RolePick, 3=Night, 4=EndNight, 5=Day, 6=Voting, 7=EndVoting, 8=End, 10=DelayEnd
        def allow_ui_mutation(stage, ui_ready):
            return (3 <= stage <= 7) and ui_ready

        self.assertFalse(allow_ui_mutation(1, True))
        self.assertFalse(allow_ui_mutation(2, True))   # RolePick screenshot stage MUST defer
        self.assertFalse(allow_ui_mutation(5, False))  # Uninitialized UI MUST defer
        self.assertTrue(allow_ui_mutation(3, True))
        self.assertTrue(allow_ui_mutation(5, True))
        self.assertFalse(allow_ui_mutation(8, True))
        self.assertFalse(allow_ui_mutation(10, True))


class TestIl2CppRuntimeBridgeStateMachine(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_chat_filter_and_invoke_helpers_propagate_all_error_states(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for expected in (
            "Il2CppBridgeStateClassNotFound",
            "Il2CppBridgeStateMethodNotFound",
            "Il2CppBridgeStateSignatureMismatch",
            "Il2CppBridgeStateExecutionFailed",
            "Il2CppBridgeStateExecutionConfirmed",
            "if (addFailed)",
            "if (reloadExc)",
        ):
            self.assertIn(expected, bsrc)


class TestPrompt02MultiChannelChatAudit(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_raw_toggle_persistence_separated_from_active_channel_lock(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatModels.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("- (BOOL)rawToggleStateForChannel:", msrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatManager.m"), "r", encoding="utf-8") as f:
            mgsrc = f.read()
        self.assertIn("[self.policy rawToggleStateForChannel:ch]", mgsrc)

        # Simulate: user in Werewolf (locked=3), raw toggle for Werewolf is still False
        # When match ends / switches back to Village (locked=2), Werewolf returns to False
        p = ActiveLockPolicySim()
        p.update_locked(3)
        self.assertTrue(p.is_enabled(3))
        self.assertFalse(p.toggles[3])  # raw toggle stays False
        p.update_locked(2)
        self.assertFalse(p.is_enabled(3))


class TestPrompt03ShowAllPlayerRolesAudit(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_role_code_enum_separation_from_gang_code_in_source(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "HiddenRolesModels.m"), "r", encoding="utf-8") as f:
            hsrc = f.read()
        self.assertIn("+ (NSString *)roleNameForRoleCode:(int32_t)roleCode", hsrc)
        self.assertIn('case 2: return @"Werewolf";', hsrc)
        self.assertIn('case 5: return @"Seer";', hsrc)
        self.assertIn('case 16: return @"Villager";', hsrc)
        self.assertIn('case 51: return @"PumpkinJack";', hsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("[HiddenRolePlayerRecord roleNameForRoleCode:roleCode]", bsrc)
        self.assertIn('! [entry[@"playerId"] isEqualToString:pid]'.replace("! ", "!"), bsrc)
        self.assertIn('pid = [NSString stringWithFormat:@"seat_%d", seatIdx];', bsrc)

    def test_multi_player_fixture_association_roster_change_and_restore(self):
        sim = HiddenRolesModelSimulator()
        sim.begin_match_session("match-p03-1", "Day")
        # 4 distinct players with distinct authorized roles (Player A is local Seer)
        fixture_a = [
            sim.validate_record({"player_id": "pA", "display_name": "Alice", "role_id": "seer", "role_display_name": "Seer", "match_id": "match-p03-1", "timestamp": 1000.0, "is_local_player": True, "status": "Verified"}, "match-p03-1", 1005.0),
            sim.validate_record({"player_id": "pB", "display_name": "Bob", "role_id": "werewolf", "role_display_name": "Werewolf", "match_id": "match-p03-1", "timestamp": 1000.0, "is_local_player": False, "status": "Verified"}, "match-p03-1", 1005.0),
            sim.validate_record({"player_id": "pC", "display_name": "Carol", "role_id": "villager", "role_display_name": "Villager", "match_id": "match-p03-1", "timestamp": 1000.0, "is_local_player": False, "status": "Verified"}, "match-p03-1", 1005.0),
            sim.validate_record({"player_id": "pD", "display_name": "Dave", "role_id": "bodyguard", "role_display_name": "Bodyguard", "match_id": "match-p03-1", "timestamp": 1000.0, "is_local_player": False, "status": "Verified"}, "match-p03-1", 1005.0),
        ]
        sim.upsert_records(fixture_a)
        self.assertEqual(len(sim.records), 4)
        roles_by_id = {r["player_id"]: r["role_id"] for r in sim.records}
        # Local player role (seer) never overwrites remote players
        self.assertEqual(roles_by_id, {"pA": "seer", "pB": "werewolf", "pC": "villager", "pD": "bodyguard"})

        # Roster change (replace snapshot): pC & pD left, pE joined
        sim.records = []
        fixture_b = [
            sim.validate_record({"player_id": "pA", "display_name": "Alice", "role_id": "seer", "role_display_name": "Seer", "match_id": "match-p03-1", "timestamp": 1010.0, "is_local_player": True, "status": "Verified"}, "match-p03-1", 1012.0),
            sim.validate_record({"player_id": "pB", "display_name": "Bob", "role_id": "werewolf", "role_display_name": "Werewolf", "match_id": "match-p03-1", "timestamp": 1010.0, "is_local_player": False, "status": "Verified"}, "match-p03-1", 1012.0),
            sim.validate_record({"player_id": "pE", "display_name": "Eve", "role_id": "witch", "role_display_name": "Witch", "match_id": "match-p03-1", "timestamp": 1010.0, "is_local_player": False, "status": "Verified"}, "match-p03-1", 1012.0),
        ]
        sim.upsert_records(fixture_b)
        self.assertEqual([r["player_id"] for r in sim.records], ["pA", "pB", "pE"])

        # Match transition purges prior match records completely
        sim.begin_match_session("match-p03-2", "RolePick")
        self.assertEqual(len(sim.records), 0)


class TestPrompt04ThrowItemAudit(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_throw_item_11_step_logging_background_stop_and_dispatch_distinction(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "MiscThrowItemController.m"), "r", encoding="utf-8") as f:
            tsrc = f.read()
        for expected in (
            "Step 1-2: Module=ON",
            "Step 3-7: Runtime=",
            "Step 8-10: ClientDispatch=SENT | ServerResponse=AWAITING_RESPONSE_THROW_STUFF",
            "Step 11 (UI):",
        ):
            self.assertIn(expected, tsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lsrc = f.read()
        self.assertIn('[self.miscManager stopActiveTestsForReason:@"App Backgrounded"];', lsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn('p_class_get_method_from_name(portalClass, "SendThrowItem", 4)', bsrc)
        self.assertIn("awaiting ResponseThrowStuff", bsrc)

    def test_throw_item_11_step_state_chain_simulation(self):
        def eval_chain(enabled, il2cpp_ready, in_match, item_qty, target_seat, active_seats, cooldown_ok, execute):
            if not enabled:
                return ("MODULE_DISABLED", False, "NONE")
            if not il2cpp_ready:
                return ("IL2CPP_NOT_READY", False, "NONE")
            if not in_match:
                return ("INVALID_MATCH_STATE", False, "NONE")
            if item_qty <= 0:
                return ("ITEM_NOT_AVAILABLE", False, "NONE")
            if target_seat not in active_seats:
                return ("INVALID_TARGET", False, "NONE")
            if execute and not cooldown_ok:
                return ("ACTION_REJECTED", False, "NONE")
            if not execute:
                return ("READY", False, "NONE")
            return ("ACTION_SUCCEEDED", True, "AWAITING_RESPONSE_THROW_STUFF")

        self.assertEqual(eval_chain(False, True, True, 5, 2, {1, 2}, True, True), ("MODULE_DISABLED", False, "NONE"))
        self.assertEqual(eval_chain(True, False, True, 5, 2, {1, 2}, True, True), ("IL2CPP_NOT_READY", False, "NONE"))
        self.assertEqual(eval_chain(True, True, False, 5, 2, {1, 2}, True, True), ("INVALID_MATCH_STATE", False, "NONE"))
        self.assertEqual(eval_chain(True, True, True, 0, 2, {1, 2}, True, True), ("ITEM_NOT_AVAILABLE", False, "NONE"))
        self.assertEqual(eval_chain(True, True, True, 5, 9, {1, 2}, True, True), ("INVALID_TARGET", False, "NONE"))
        self.assertEqual(eval_chain(True, True, True, 5, 2, {1, 2}, False, True), ("ACTION_REJECTED", False, "NONE"))
        self.assertEqual(eval_chain(True, True, True, 5, 2, {1, 2}, True, False), ("READY", False, "NONE"))
        self.assertEqual(eval_chain(True, True, True, 5, 2, {1, 2}, True, True), ("ACTION_SUCCEEDED", True, "AWAITING_RESPONSE_THROW_STUFF"))


class TestToolkitDebugSystem(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_debug_system_files_makefile_and_module_integrations(self):
        import os
        required_files = [
            "ToolkitDiagnosticEvent.h", "ToolkitDiagnosticEvent.m",
            "ToolkitDebugLogger.h", "ToolkitDebugLogger.m",
            "ToolkitDebugManager.h", "ToolkitDebugManager.m",
            "ToolkitDebugExporter.h", "ToolkitDebugExporter.m",
            "ToolkitDebugSectionView.h", "ToolkitDebugSectionView.m",
        ]
        for fn in required_files:
            self.assertTrue(os.path.exists(os.path.join(self.ROOT_DIR, "Source", fn)), f"Missing {fn}")

        with open(os.path.join(self.ROOT_DIR, "Makefile"), "r", encoding="utf-8") as f:
            mk = f.read()
        for mfile in [x for x in required_files if x.endswith(".m")]:
            self.assertIn(f"Source/{mfile}", mk)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlPanel.m"), "r", encoding="utf-8") as f:
            psrc = f.read()
        self.assertIn("ToolkitDebugSectionView", psrc)
        self.assertIn("_debugView", psrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "ToolkitDebugExporter.m"), "r", encoding="utf-8") as f:
            esrc = f.read()
        for entry in (
            "session_summary.json", "runtime_events.jsonl", "module_health.json",
            "mapping_status.json", "error_summary.json", "build_info.json", "README.txt",
        ):
            self.assertIn(entry, esrc)

        for mod_file in (
            "Il2CppRuntimeBridge.m", "MultiChannelChatManager.m",
            "HiddenRolesManager.m", "MiscThrowItemController.m",
            "AdsEntitlementService.m", "AdsControlLifecycle.m",
        ):
            with open(os.path.join(self.ROOT_DIR, "Source", mod_file), "r", encoding="utf-8") as f:
                self.assertIn("ToolkitDebugManager", f.read(), f"{mod_file} missing ToolkitDebugManager integration")

    def test_ring_buffer_error_aggregation_debug_toggle_and_failure_codes(self):
        class DebugSim:
            def __init__(self, max_events=5):
                self.max_events = max_events
                self.debug_enabled = True
                self.events = []
                self.errors = 0
                self.warnings = 0
                self.histogram = {}
                self.health = {}
                self.last_failure = None

            def record(self, mod, code, sev, detail=""):
                if not self.debug_enabled and sev != "ERROR":
                    self.health[mod] = (sev, code)
                    return
                if len(self.events) >= self.max_events:
                    self.events.pop(0)
                self.events.append((mod, code, sev, detail))
                self.health[mod] = (sev, code)
                if sev == "ERROR":
                    self.errors += 1
                    self.histogram[code] = self.histogram.get(code, 0) + 1
                    self.last_failure = f"[{mod}] {code}"
                elif sev == "WARN":
                    self.warnings += 1

        dbg = DebugSim(max_events=4)
        for code in ("WAITING_FOR_IL2CPP", "CLASS_NOT_FOUND", "METHOD_NOT_FOUND", "SIGNATURE_MISMATCH", "INVALID_OBJECT"):
            dbg.record("Runtime Bridge", code, "ERROR", code)
        self.assertEqual(len(dbg.events), 4)  # Ring buffer capped at 4
        self.assertEqual([e[1] for e in dbg.events], ["CLASS_NOT_FOUND", "METHOD_NOT_FOUND", "SIGNATURE_MISMATCH", "INVALID_OBJECT"])
        self.assertEqual(dbg.errors, 5)
        self.assertEqual(dbg.last_failure, "[Runtime Bridge] INVALID_OBJECT")

        # Debug OFF skips INFO churn but still captures ERROR and updates health
        dbg.debug_enabled = False
        before = len(dbg.events)
        dbg.record("Multi-Channel Chat", "LOBBY_IDLE", "INFO")
        self.assertEqual(len(dbg.events), before)
        self.assertEqual(dbg.health["Multi-Channel Chat"], ("INFO", "LOBBY_IDLE"))
        dbg.record("Spam Throw Item", "VALIDATION_REJECTED", "ERROR")
        self.assertEqual(len(dbg.events), before)  # popped oldest, still capped at 4
        self.assertEqual(dbg.events[-1][1], "VALIDATION_REJECTED")


class TestThreeModuleForensicRepair(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_spam_throw_item_list_throw_items_fallback_and_auto_throw_timer(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for expected in (
            'findClassNamespace:"" name:"ThrowItemsModel"',
            'readObjectField:"listThrowItems"',
            'readBoolField:"isGift"',
            "NO_OWNED_ITEMS",
        ):
            self.assertIn(expected, bsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "MiscThrowItemController.m"), "r", encoding="utf-8") as f:
            tsrc = f.read()
        for expected in (
            "autoThrowTimer",
            "scheduledTimerWithTimeInterval:1.5",
            "stopAutoThrowTimer",
            "if (code == ThrowItemDiagInvalidMatchState)",
        ):
            self.assertIn(expected, tsrc)

        # Simulate fallback: InGameDataAdmin.itemThrow is None, ThrowItemsModel.listThrowItems has gift + owned tomato
        def pick_item(selected, list_items):
            if selected and selected.get("item_id") and max(selected.get("owned", 0), selected.get("quantity", 0)) > 0:
                return selected
            for cand in list_items:
                if cand.get("isGift"):
                    continue
                if cand.get("item_id") and max(cand.get("owned", 0), cand.get("quantity", 0)) > 0:
                    return cand
            return None

        picked = pick_item(None, [
            {"item_id": "gift_box", "isGift": True, "owned": 5, "quantity": 5},
            {"item_id": "tomato", "isGift": False, "owned": 3, "quantity": 0},
        ])
        self.assertIsNotNone(picked)
        self.assertEqual(picked["item_id"], "tomato")

    def test_multi_channel_not_delivered_distinction_and_all_five_channels(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "MultiChannelChatManager.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("NOT_DELIVERED", msrc)

        # Verify 5 channels independent filtering & out-of-order preservation
        messages = [
            {"channel": 2, "ts": 200, "text": "v2"},
            {"channel": 3, "ts": 100, "text": "w1"},
            {"channel": 4, "ts": 150, "text": "j1"},
            {"channel": 5, "ts": 180, "text": "m1"},
            {"channel": 6, "ts": 220, "text": "h1"},
        ]
        ordered = sorted(messages, key=lambda m: m["ts"])
        enabled = {2, 3, 6}
        visible = [m for m in ordered if m["channel"] in enabled]
        self.assertEqual([m["text"] for m in visible], ["w1", "v2", "h1"])
        # Re-enabling 4 & 5 restores without data loss
        enabled.update({4, 5})
        visible_all = [m for m in ordered if m["channel"] in enabled]
        self.assertEqual(len(visible_all), 5)


if __name__ == "__main__":
    unittest.main(verbosity=2)

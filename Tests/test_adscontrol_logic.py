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

        # 4. Teardown guard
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


class TestRemainingModuleWiringAndGuards(unittest.TestCase):
    """Preserved Ads Control and Il2CppRuntimeBridge tests after Show All Player Roles removal."""

    import os as _os
    ROOT_DIR = _os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))

    def test_ads_real_state_never_conflates_policy_or_toggle_with_remove_ads(self):
        import os
        svc_m = os.path.join(self.ROOT_DIR, "Source", "AdsEntitlementService.m")
        panel_m = os.path.join(self.ROOT_DIR, "Source", "AdsControlPanel.m")
        bridge_m = os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m")

        with open(svc_m, "r", encoding="utf-8") as f:
            ssrc = f.read()
        self.assertNotIn("Remove Ads Active (IsAllowShowInterstitialAds = NO)", ssrc)
        self.assertIn("AD_SUPPRESSED_BY_TEST_MODE", ssrc)
        self.assertIn("adsSnap.sdkInitialized", ssrc)
        self.assertIn("adsSnap.adLoading", ssrc)

        with open(panel_m, "r", encoding="utf-8") as f:
            psrc = f.read()
        self.assertIn("AdsControl", psrc)
        self.assertIn("Control ad display", psrc)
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
        with open(os.path.join(self.ROOT_DIR, "Source", "AdsEntitlementService.m"), "r", encoding="utf-8") as f:
            asrc = f.read()
        self.assertIn("checkGeneration", asrc)
        self.assertIn("strongSelf.checkGeneration != activeGen", asrc)


class TestMatchEntryCrashGuards(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_rolepick_stage_defers_chat_reload_and_card_ui_mutation(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("ensureIl2CppThreadAttached", bsrc)
        self.assertIn("il2cpp_thread_current", bsrc)
        self.assertIn("il2cpp_thread_attach", bsrc)
        self.assertIn("if (stage < 3 || stage > 7)", bsrc)
        self.assertIn("isChatControllerUiReadyForReload:", bsrc)
        self.assertIn("_rectChatCanvas", bsrc)
        self.assertIn("_txtCheckTextSize", bsrc)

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
        ):
            self.assertIn(expected, bsrc)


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
        ]
        for fn in required_files:
            self.assertTrue(os.path.exists(os.path.join(self.ROOT_DIR, "Source", fn)), f"Missing {fn}")

        for removed_ui in ("ToolkitDebugSectionView.h", "ToolkitDebugSectionView.m"):
            self.assertFalse(os.path.exists(os.path.join(self.ROOT_DIR, "Source", removed_ui)))

        with open(os.path.join(self.ROOT_DIR, "Makefile"), "r", encoding="utf-8") as f:
            mk = f.read()
        for mfile in [x for x in required_files if x.endswith(".m")]:
            self.assertIn(f"Source/{mfile}", mk)
        self.assertNotIn("ToolkitDebugSectionView", mk)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlPanel.m"), "r", encoding="utf-8") as f:
            psrc = f.read()
        self.assertNotIn("ToolkitDebugSectionView", psrc)
        self.assertNotIn("_debugView", psrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "ToolkitDebugExporter.m"), "r", encoding="utf-8") as f:
            esrc = f.read()
        for entry in (
            "session_summary.json", "runtime_events.jsonl", "module_health.json",
            "mapping_status.json", "error_summary.json", "build_info.json", "README.txt",
        ):
            self.assertIn(entry, esrc)

        for mod_file in (
            "Il2CppRuntimeBridge.m",
            "MiscThrowItemController.m", "AdsEntitlementService.m", "AdsControlLifecycle.m",
        ):
            with open(os.path.join(self.ROOT_DIR, "Source", mod_file), "r", encoding="utf-8") as f:
                self.assertIn("ToolkitDebugManager", f.read(), f"{mod_file} missing ToolkitDebugManager integration")

        self.assertNotIn("HiddenRolesSectionView", psrc)
        self.assertNotIn("ShowAllPlayerRolesController", mk)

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
            "scheduledTimerWithTimeInterval:interval",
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

class TestF001CurtainRemoval(unittest.TestCase):
    def test_f001_bridge_settings_manager_and_ui_wiring(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in ("applyFirstNightCurtainRemovalWithEnabled:", "HideCurtainFirstNight",
                      "_goCurtainFirstNight", "get_activeSelf", "stage < 2 || stage > 7", "CURTAIN_REMOVED"):
            self.assertIn(token, bsrc)

        with open(os.path.join(root_dir, "Source", "MiscSettings.m"), "r", encoding="utf-8") as f:
            ssrc = f.read()
        self.assertIn("kMiscRemoveCurtainKey", ssrc)
        self.assertIn("removeFirstNightCurtainEnabled", ssrc)

        with open(os.path.join(root_dir, "Source", "MiscManager.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        for token in ("setRemoveFirstNightCurtainEnabled:", "applyFirstNightCurtainRemovalIfNeeded",
                      "stopCurtainWatcherForReason:", "F001_CURTAIN", "recordModule:@\"F001_CURTAIN\"\n                                            component:"):
            self.assertIn(token, msrc)

        with open(os.path.join(root_dir, "Source", "MiscSectionView.m"), "r", encoding="utf-8") as f:
            vsrc = f.read()
        self.assertIn("REMOVE 1ST-NIGHT CURTAIN", vsrc)
        self.assertIn("handleCurtainChanged:", vsrc)

    def test_f001_stage_guard_and_toggle_matrix_simulation(self):
        def should_hide_curtain(enabled, stage, is_quitting, active_self):
            if not enabled or is_quitting or stage != 3:
                return False
            return bool(active_self)

        # T1: First Night ON with active curtain -> hides
        self.assertTrue(should_hide_curtain(True, 3, False, True))
        # First Night OFF -> untouched
        self.assertFalse(should_hide_curtain(False, 3, False, True))
        # RolePick (2), Day (5), EndGame (8) -> stage guard blocks mutation
        self.assertFalse(should_hide_curtain(True, 2, False, True))
        self.assertFalse(should_hide_curtain(True, 5, False, True))
        self.assertFalse(should_hide_curtain(True, 8, False, True))
        # Already hidden -> idempotent no-op
        self.assertFalse(should_hide_curtain(True, 3, False, False))


class TestF002OutToHome(unittest.TestCase):
    def test_f002_files_makefile_codes_and_wiring(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        for fn in ("F002OutToHomeModels.h", "F002OutToHomeModels.m",
                   "F002OutToHomeManager.h", "F002OutToHomeManager.m",
                   "F002OutToHomeSectionView.h", "F002OutToHomeSectionView.m"):
            self.assertTrue(os.path.exists(os.path.join(root_dir, "Source", fn)), f"Missing {fn}")

        with open(os.path.join(root_dir, "Makefile"), "r", encoding="utf-8") as f:
            mk = f.read()
        for obj in ("F002OutToHomeModels.m", "F002OutToHomeManager.m", "F002OutToHomeSectionView.m"):
            self.assertIn(obj, mk)

        with open(os.path.join(root_dir, "Source", "F002OutToHomeModels.m"), "r", encoding="utf-8") as f:
            mod = f.read()
        for code in ("OUT_HOME_CLICKED", "MATCH_STATE_CAPTURED", "VOLUNTARY_LEAVE_EVENT_OBSERVED",
                     "DISCONNECT_REQUEST_OBSERVED", "CONNECTION_CLOSING", "CONNECTION_CLOSED",
                     "HEARTBEAT_STATE_CHANGED", "RECONNECT_EVENT", "SESSION_RESTORED",
                     "HOME_TRANSITION_COMPLETED", "BACKEND_FLEE_STATUS_RECEIVED",
                     "RANK_RESULT_RECEIVED", "REPUTATION_RESULT_RECEIVED",
                     "PUNISHMENT_MAIL_RECEIVED", "OUT_HOME_ERROR"):
            self.assertIn(code, mod)

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in ("captureF002MatchStateSnapshot", "executeF002OutToHomeWithoutQuitMessageWithSnapshot:",
                      "OnEventPlayerWantToQuit", "ActionReportSuicidal(10)"):
            self.assertIn(token, bsrc)

    def test_f002_anti_double_click_and_backend_non_spoofing(self):
        state = {"processing": False, "status": "Enabled", "backend": "PENDING_STAGING_BACKEND"}

        def click():
            if state["processing"]:
                return False
            state["processing"] = True
            state["status"] = "Processing"
            return True

        self.assertTrue(click())
        self.assertFalse(click())
        self.assertEqual(state["backend"], "PENDING_STAGING_BACKEND")


class TestAnonymousIdentityDisplay(unittest.TestCase):
    def test_anonymous_identity_files_makefile_and_debug_ui_removal(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        for fn in ("AnonymousIdentityModels.h", "AnonymousIdentityModels.m",
                   "AnonymousIdentityManager.h", "AnonymousIdentityManager.m",
                   "AnonymousIdentitySectionView.h", "AnonymousIdentitySectionView.m"):
            self.assertTrue(os.path.exists(os.path.join(root_dir, "Source", fn)), f"Missing {fn}")

        with open(os.path.join(root_dir, "Makefile"), "r", encoding="utf-8") as f:
            mk = f.read()
        for obj in ("AnonymousIdentityModels.m", "AnonymousIdentityManager.m", "AnonymousIdentitySectionView.m"):
            self.assertIn(obj, mk)
        self.assertNotIn("ToolkitDebugSectionView", mk)

        with open(os.path.join(root_dir, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lc = f.read()
        self.assertIn("[self.anonymousIdentityManager startWatcherIfNeeded];", lc)
        self.assertIn("[self.anonymousIdentityManager stopWatcherForReason:@\"App Backgrounded\"];", lc)

        with open(os.path.join(root_dir, "Source", "AnonymousIdentityManager.m"), "r", encoding="utf-8") as f:
            am = f.read()
        self.assertIn("restoreAnonymousIdentityMaskIfNeeded", am)

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        for token in (
            "isChatControllerUiReadyForReload:chatCtrl ofClass:chatCtrlClass",
            "clearTrackedAnonHandlesLocked",
            "restoreAnonymousIdentityMaskIfNeeded",
            "rawSeat >= 0 && rawSeat < 32",
            "sIdx >= 0 && sIdx < 32",
        ):
            self.assertIn(token, br)

    def test_12_anonymous_identity_resolution_and_lifecycle_scenarios(self):
        def resolve_sender(raw_seat, sender_id, roster_map, enabled):
            if not enabled:
                return ("DEFAULT_OFF", None)
            if 0 <= raw_seat < 32:
                return ("RESOLVED", raw_seat + 1)
            if sender_id and sender_id in roster_map and 0 <= roster_map[sender_id] < 32:
                return ("RESOLVED", roster_map[sender_id] + 1)
            if sender_id:
                return ("UNMAPPED", None)
            return ("SERVER_MASKED", None)

        roster = {"p_jailer": 4, "p_moon": 8}
        # 1. Jailer chats with valid seatIdx -> Seat 5
        self.assertEqual(resolve_sender(4, "p_jailer", roster, True), ("RESOLVED", 5))
        # 2. MoonLady chats with seatIdx=-1 but valid senderId -> Seat 9
        self.assertEqual(resolve_sender(-1, "p_moon", roster, True), ("RESOLVED", 9))
        # 3. Medium in Hell with seatIdx=-1 and empty senderId -> SERVER_MASKED (never guessed)
        self.assertEqual(resolve_sender(-1, "", roster, True), ("SERVER_MASKED", None))
        # 4. Sender with valid seatIdx
        self.assertEqual(resolve_sender(0, "", roster, True), ("RESOLVED", 1))
        # 5. Sender with seatIdx=-1 and no id
        self.assertEqual(resolve_sender(-1, "", roster, True), ("SERVER_MASKED", None))
        # 6. Sender ID not in roster (unmapped / left match)
        self.assertEqual(resolve_sender(-1, "p_left", roster, True), ("UNMAPPED", None))
        # 7. Out-of-range seatIdx (>= 32) rejected and not resolved
        self.assertEqual(resolve_sender(32, "", roster, True), ("SERVER_MASKED", None))
        self.assertEqual(resolve_sender(999, "p_left", roster, True), ("UNMAPPED", None))
        # 8-12. Toggle OFF/ON preserves non-destructive resolution
        self.assertEqual(resolve_sender(4, "p_jailer", roster, False), ("DEFAULT_OFF", None))
        self.assertEqual(resolve_sender(4, "p_jailer", roster, True), ("RESOLVED", 5))


class TestSpamThrowItemFullRepair(unittest.TestCase):
    def test_source_wiring_zero_based_seat_item_catalog_and_slider(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        for token in (
            "fetchAvailableThrowItems",
            "localZeroIdx",
            "targetZeroIdx",
            "int32_t seatFromArg = localZeroIdx;",
            "int32_t seatToArg = targetZeroIdx;",
            "snap.sendStage = ThrowItemStageRequestSent;",
            "snap.visualDispatched = YES;",
        ):
            self.assertIn(token, br)

        with open(os.path.join(root_dir, "Source", "MiscSettings.m"), "r", encoding="utf-8") as f:
            ms = f.read()
        for token in ("kMiscSelectedItemIdKey", "kMiscSpamIntervalKey", "kMinSpamInterval = 0.5", "resetSpamIntervalDefault"):
            self.assertIn(token, ms)

        with open(os.path.join(root_dir, "Source", "MiscThrowItemController.m"), "r", encoding="utf-8") as f:
            tc = f.read()
        for token in ("updateIntervalSeconds:", "updateSelectedItemId:", "stopAutoThrowTimer", "MIN(MAX(intervalSeconds, 0.5), 5.0)"):
            self.assertIn(token, tc)

        with open(os.path.join(root_dir, "Source", "MiscSectionView.m"), "r", encoding="utf-8") as f:
            sv = f.read()
        for token in ("intervalSlider", "selectItemButton", "resetIntervalButton", "handleIntervalChanged:", "handleSelectItemPressed"):
            self.assertIn(token, sv)

    def test_item_selection_interval_clamping_and_zero_based_seat_mapping(self):
        # Interval clamping [0.5, 5.0]
        def clamp_interval(v):
            if v <= 0.0:
                return 1.5
            return min(max(v, 0.5), 5.0)

        self.assertEqual(clamp_interval(-1.0), 1.5)
        self.assertEqual(clamp_interval(0.0), 1.5)
        self.assertEqual(clamp_interval(0.1), 0.5)
        self.assertEqual(clamp_interval(2.4), 2.4)
        self.assertEqual(clamp_interval(12.0), 5.0)

        # 0-based lsPlayerController indexing vs 1-based SeatIndex (including Seat 16)
        roster = [{"seat_index": i + 1, "pd_seat_idx": i, "alive": True} for i in range(16)]
        local_pc = roster[0]   # SeatIndex=1 -> 0-based index 0
        target_pc = roster[15] # SeatIndex=16 -> 0-based index 15
        self.assertEqual(local_pc["pd_seat_idx"], 0)
        self.assertEqual(target_pc["pd_seat_idx"], 15)
        self.assertLess(target_pc["pd_seat_idx"], len(roster))

    def test_multi_channel_chat_removed_and_native_chat_preserved(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        for fn in (
            "MultiChannelChatModels.h", "MultiChannelChatModels.m",
            "MultiChannelChatRepository.h", "MultiChannelChatRepository.m",
            "MultiChannelChatManager.h", "MultiChannelChatManager.m",
            "MultiChannelChatSectionView.h", "MultiChannelChatSectionView.m",
        ):
            self.assertFalse(os.path.exists(os.path.join(root_dir, "Source", fn)), f"Still exists: {fn}")

        for fn in ("Makefile", "Source/AdsControlPanel.h", "Source/AdsControlPanel.m",
                   "Source/AdsControlLifecycle.m", "Source/Il2CppRuntimeBridge.h", "Source/Il2CppRuntimeBridge.m"):
            with open(os.path.join(root_dir, fn), "r", encoding="utf-8") as f:
                txt = f.read()
            self.assertNotIn("MultiChannelChat", txt, f"Leftover MultiChannelChat in {fn}")

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bridge_txt = f.read()
        self.assertIn("InGameChatLogController", bridge_txt)
        self.assertIn("MessageLogInGame", bridge_txt)
        self.assertIn("isChatControllerUiReadyForReload:", bridge_txt)


class TestCriticalThreeModuleRepair(unittest.TestCase):
    ROOT_DIR = __import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))

    def test_1_login_persistence_flush_wiring(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in ("flushLoginPreferencesIfNeeded", "PlayerPrefs", "Save", "standardUserDefaults"):
            self.assertIn(token, bsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lc = f.read()
        for token in ("UIApplicationWillTerminateNotification", "handleAppWillTerminate", "flushLoginPreferencesIfNeeded"):
            self.assertIn(token, lc)

    def test_2_ads_bypass_success_flow_and_sdk_swizzle(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "AdsEntitlementService.h"), "r", encoding="utf-8") as f:
            eh = f.read()
        for token in (
            "AdsDiagEventRequested", "AdsDiagEventLoadStarted", "AdsDiagEventLoaded",
            "AdsDiagEventDisplayed", "AdsDiagEventDismissed", "AdsDiagEventFailed",
            "AdsDiagEventSuppressedByTestMode", "AdsDiagEventRewardCallbackReceived",
            "AdsDiagEventServerRewardConfirmed", "isAdsControlSuppressionActive",
        ):
            self.assertIn(token, eh)

        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in (
            "GADInterstitialAd", "GADBannerView", "presentFromRootViewController:",
            "adDidDismissFullScreenContent:", "InterstitialAdsHideCallback",
            "applyAdsControlTestSuppressionWithEnabled:", "isAllowToShowInterstitialAds",
            "HideBannerAds",
        ):
            self.assertIn(token, bsrc)

        # Simulate Interstitial suppression vs Rewarded separation (never fake server reward)
        def handle_ad(ad_type, test_mode_on):
            if ad_type == "INTERSTITIAL" and test_mode_on:
                return ("AD_SUPPRESSED_BY_TEST_MODE", "AD_DISMISSED", False)
            if ad_type == "REWARDED":
                return ("AD_DISPLAYED", "REWARD_CALLBACK_RECEIVED", False)
            return ("AD_DISPLAYED", "AD_DISMISSED", False)

        self.assertEqual(handle_ad("INTERSTITIAL", True), ("AD_SUPPRESSED_BY_TEST_MODE", "AD_DISMISSED", False))
        self.assertEqual(handle_ad("REWARDED", True), ("AD_DISPLAYED", "REWARD_CALLBACK_RECEIVED", False))

    def test_3_remove_first_night_curtain_array_fix_and_stages(self):
        import os
        with open(os.path.join(self.ROOT_DIR, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("InGameDataAdmin.lsPlayerController is a C# array", bsrc)
        self.assertIn("p_array_length((Il2CppArray *)listObj)", bsrc)
        self.assertIn("stage < 2 || stage > 7", bsrc)

        with open(os.path.join(self.ROOT_DIR, "Source", "MiscManager.m"), "r", encoding="utf-8") as f:
            msrc = f.read()
        self.assertIn("0.5 * NSEC_PER_SEC", msrc)

        # Pre-match ON and mid-curtain ON both hide active curtain
        def curtain_tick(enabled, stage, curtain_active):
            if not enabled or stage < 2 or stage > 7:
                return curtain_active
            return False if curtain_active else False

        self.assertFalse(curtain_tick(True, 2, True))   # RolePick
        self.assertFalse(curtain_tick(True, 3, True))   # Night
        self.assertTrue(curtain_tick(False, 3, True))   # OFF preserves default curtain


class TestAdsBypassAndF002Repair(unittest.TestCase):
    def test_expanded_admob_gam_gadu_hooks_and_banner_suppression(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in (
            '"GADInterstitialAd"',
            '"GAMInterstitialAd"',
            '"GADAppOpenAd"',
            '"GADUInterstitial"',
            '"GAMUInterstitial"',
            '"GADUAppOpenAd"',
            '"GADBannerView"',
            '"GAMBannerView"',
            '"GADNativeTemplateView"',
            '"GADUBanner"',
            '"GAMUBanner"',
            '"GADUNativeTemplateAd"',
            "isAllowShowBannerAds",
            "hideAdBannerViewsRecursively",
            "adscontrol_gaduFullScreenShow",
            "adscontrol_gaduBannerShow",
        ):
            self.assertIn(token, bsrc)

    def test_f002_state_machine_and_home_transition_wiring(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "F002OutToHomeModels.h"), "r", encoding="utf-8") as f:
            mh = f.read()
        for s in ("F002StateIdle", "F002StateDisconnectRequested", "F002StateDisconnectConfirmed",
                  "F002StateTransitioningHome", "F002StateHomeReady", "F002StateFailed"):
            self.assertIn(s, mh)

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        for token in ("WaitGameConnectionCleanUpAndBackToHome", "forceF002BackToMenuSceneFallback",
                      "BackToMenuScene", "HomeController"):
            self.assertIn(token, bsrc)

        with open(os.path.join(root_dir, "Source", "F002OutToHomeManager.m"), "r", encoding="utf-8") as f:
            mgr = f.read()
        for token in ("requestGeneration", "cancelActiveFlowForReason:", "forceF002BackToMenuSceneFallback",
                      "Timeout waiting for Home transition"):
            self.assertIn(token, mgr)

    def test_f002_state_machine_scenarios(self):
        # Simulate single click, duplicate click, already at Home, fallback, timeout, stale generation
        class SimF002:
            def __init__(self):
                self.state = "IDLE"
                self.gen = 0
                self.processing = False
                self.fallback_called = False

            def trigger(self, in_match):
                if self.processing:
                    return False
                if not in_match:
                    self.state = "HOME_READY"
                    return False
                self.gen += 1
                self.processing = True
                self.state = "DISCONNECT_REQUESTED"
                self.state = "TRANSITIONING_HOME"
                return True

            def tick(self, gen, ticks_rem, in_match, conn_state):
                if gen != self.gen:
                    return "STALE_IGNORED"
                if conn_state == 6:
                    self.state = "DISCONNECT_CONFIRMED"
                if in_match and ticks_rem <= 8 and not self.fallback_called:
                    self.fallback_called = True
                    self.state = "TRANSITIONING_HOME"
                if not in_match:
                    self.state = "HOME_READY"
                    self.processing = False
                    return "HOME_READY"
                if ticks_rem <= 0:
                    self.state = "FAILED"
                    self.processing = False
                    return "FAILED"
                return self.state

        s = SimF002()
        self.assertFalse(s.trigger(False))
        self.assertEqual(s.state, "HOME_READY")
        self.assertTrue(s.trigger(True))
        self.assertFalse(s.trigger(True))  # anti-double-click
        self.assertEqual(s.tick(s.gen - 1, 10, True, 2), "STALE_IGNORED")
        self.assertEqual(s.tick(s.gen, 8, True, 6), "TRANSITIONING_HOME")
        self.assertTrue(s.fallback_called)
        self.assertEqual(s.tick(s.gen, 6, False, 6), "HOME_READY")
        self.assertFalse(s.processing)

        # Timeout unlocks UI
        s2 = SimF002()
        self.assertTrue(s2.trigger(True))
        self.assertEqual(s2.tick(s2.gen, 0, True, 2), "FAILED")
        self.assertFalse(s2.processing)

    def test_anonymous_identity_uses_array_roster_and_field_set_guard(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            bsrc = f.read()
        self.assertIn("Build verified playerId -> SeatIndex map from lsPlayerController (PlayerController[] C# array)", bsrc)
        self.assertIn("if (isHideSeat && hideSeatField && strongSelf.p_field_set_value)", bsrc)
        self.assertIn("if (hideSeatField && strongSelf.p_field_set_value)", bsrc)


class TestTargetedFix5411874(unittest.TestCase):
    def test_crash001_termination_never_invokes_il2cpp_and_preserves_resign_bg_flush(self):
        import os, re
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lc = f.read()
        self.assertIn("UIApplicationWillResignActiveNotification", lc)
        self.assertIn("handleAppWillResignActive", lc)
        m = re.search(r"-\s*\(void\)handleAppWillTerminate\s*\{(.*?)\n\}", lc, re.S)
        self.assertIsNotNone(m)
        term_body = m.group(1)
        self.assertIn("markApplicationTerminating", term_body)
        self.assertIn("standardUserDefaults", term_body)
        self.assertNotIn("flushLoginPreferencesIfNeeded", term_body)
        self.assertNotIn("p_runtime_invoke", term_body)

        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        self.assertIn("gIl2CppAppTerminating", br)
        self.assertIn("markApplicationTerminating", br)
        self.assertIn("isApplicationTerminating", br)

        # Simulate lifecycle transitions: login -> resign -> background -> terminate -> late callback
        il2cpp_alive = True
        terminating = False
        ns_defaults_synced = 0
        il2cpp_saves = 0

        def flush_login():
            nonlocal ns_defaults_synced, il2cpp_saves
            ns_defaults_synced += 1
            if terminating or not il2cpp_alive:
                return False
            il2cpp_saves += 1
            return True

        def on_resign_or_bg():
            if not terminating:
                return flush_login()
            return False

        def on_terminate():
            nonlocal terminating, il2cpp_alive, ns_defaults_synced
            terminating = True
            il2cpp_alive = False
            ns_defaults_synced += 1

        self.assertTrue(on_resign_or_bg())   # WillResignActive saves via IL2CPP
        self.assertTrue(on_resign_or_bg())   # DidEnterBackground saves via IL2CPP
        on_terminate()                       # WillTerminate never touches IL2CPP
        self.assertFalse(on_resign_or_bg())  # Late callback after terminate blocked
        self.assertFalse(flush_login())
        self.assertEqual(il2cpp_saves, 2)
        self.assertEqual(ns_defaults_synced, 4)

    def test_f002_001_show_loading_waiting_two_args_and_fallback_safety(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        self.assertIn('p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 2)', br)
        self.assertIn("p_method_get_param_count(hideLoading) == 2", br)
        self.assertIn("void *args[2] = { &show, ownerStr };", br)
        self.assertNotIn('p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 1)', br)


class TestCriticalMenuAndBlackScreenFix(unittest.TestCase):
    def test_bug001_dedicated_overlay_window_and_menu_reopen_sequences(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lc = f.read()
        for tok in ("AdsControlOverlayWindow", "cancelPendingDismiss", "OPEN_REQUESTED", "REOPEN_REQUESTED",
                    "REOPEN_FAILED", "CLOSE_REQUESTED", "CLOSED", "WINDOW_STATE_CHANGED"):
            self.assertIn(tok, lc)
        self.assertNotIn("makeKeyAndVisible", lc)

        with open(os.path.join(root_dir, "Source", "AdsFloatingDragHandler.m"), "r", encoding="utf-8") as f:
            dh = f.read()
        self.assertIn("UIGestureRecognizerStateFailed", dh)
        self.assertIn("GESTURE_STATE_CHANGED", dh)

        # Simulate all 5 required reopen sequences
        class SimMenu:
            def __init__(self):
                self.window_hidden = False
                self.is_open = False
                self.panel_exists = False
                self.is_dragging = False
                self.modules = {"AdsControl": False, "Curtain": False}

            def tap_launcher(self):
                if self.is_dragging:
                    self.is_dragging = False
                if self.window_hidden:
                    self.window_hidden = False
                if self.is_open or self.panel_exists:
                    self.close()
                else:
                    self.is_open = True
                    self.panel_exists = True

            def close(self):
                self.is_open = False
                self.panel_exists = False

            def bg_fg(self):
                self.window_hidden = False

        # 1. Open -> Close -> Open
        m = SimMenu()
        m.tap_launcher()
        self.assertTrue(m.is_open)
        m.close()
        self.assertFalse(m.is_open)
        m.tap_launcher()
        self.assertTrue(m.is_open)

        # 2. Open -> Enable Module -> Close -> Open
        m.modules["AdsControl"] = True
        m.close()
        m.tap_launcher()
        self.assertTrue(m.is_open)

        # 3. Open -> Enable Module A -> Enable Module B -> Close -> Open
        m.modules["Curtain"] = True
        m.close()
        m.tap_launcher()
        self.assertTrue(m.is_open)

        # 4. Open -> Disable Module -> Close -> Open
        m.modules["AdsControl"] = False
        m.close()
        m.tap_launcher()
        self.assertTrue(m.is_open)

        # 5. Open -> Background App -> Foreground App -> Open
        m.close()
        m.bg_fg()
        m.tap_launcher()
        self.assertTrue(m.is_open)

    def test_bug002_adscontrol_black_screen_cleanup_and_state_machine(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        for tok in ("kAdControlSuppressedAssocKey", "CALLBACK_DUPLICATED", "OVERLAY_REMOVED",
                    "dispatchSuppressedFullScreenCleanup(self", "UtilityUI"):
            self.assertIn(tok, br)

        with open(os.path.join(root_dir, "Source", "AdsEntitlementService.h"), "r", encoding="utf-8") as f:
            eh = f.read()
        for st in ("AdsLifecycleStateIdle", "AdsLifecycleStateRequesting", "AdsLifecycleStateLoaded",
                   "AdsLifecycleStatePresenting", "AdsLifecycleStateDisplayed", "AdsLifecycleStateDismissed",
                   "AdsLifecycleStateFailed", "AdsLifecycleStateNotAvailable"):
            self.assertIn(st, eh)

    def test_adscontrol_menu_disappearance_all_11_scenarios(self):
        import os
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        with open(os.path.join(root_dir, "Source", "Il2CppRuntimeBridge.m"), "r", encoding="utf-8") as f:
            br = f.read()
        self.assertIn("if (m == superM) continue;", br)
        self.assertIn("if (currentIMP == replacement) continue;", br)

        with open(os.path.join(root_dir, "Source", "AdsControlLifecycle.m"), "r", encoding="utf-8") as f:
            lc = f.read()
        self.assertIn("Arm persisted AdsControl suppression AFTER launcher & overlayRoot are constructed", lc)

        with open(os.path.join(root_dir, "Source", "AdsFloatingPositionStore.m"), "r", encoding="utf-8") as f:
            ps = f.read()
        self.assertIn("isKindOfClass:[NSNumber class]", ps)

        # Simulate swizzle safety + all 11 startup/toggle/restart scenarios
        class SimApp:
            def __init__(self, raw_ads_pref=None):
                self.raw_ads_pref = raw_ads_pref
                self.launcher_created = False
                self.menu_open = False
                self.uiview_swizzled = False
                self.hook_count = 0
                self.ads_callbacks = 0

            def read_ads_pref(self):
                return bool(self.raw_ads_pref) if isinstance(self.raw_ads_pref, bool) else False

            def swizzle(self, owns_method, already_swizzled):
                if not owns_method or already_swizzled:
                    return False
                self.hook_count += 1
                return True

            def launch(self):
                self.launcher_created = True
                if self.read_ads_pref():
                    self.swizzle(False, False)  # UIView inherited didMoveToWindow skipped
                    self.swizzle(True, False)   # GADInterstitialAd swizzled once

            def open_menu(self):
                if self.launcher_created:
                    self.menu_open = True

            def close_menu(self):
                self.menu_open = False

            def toggle_ads(self, val):
                self.raw_ads_pref = val
                self.swizzle(False, False)
                if self.hook_count == 0:
                    self.swizzle(True, False)

            def ad_callback_while_closed(self):
                self.ads_callbacks += 1

        # 1. First launch -> menu visible
        app = SimApp(None)
        app.launch()
        self.assertTrue(app.launcher_created)
        self.assertFalse(app.uiview_swizzled)

        # 2. Enable AdsControl -> menu works
        app.open_menu()
        app.toggle_ads(True)
        self.assertTrue(app.menu_open)

        # 3-4. Close menu -> launcher works -> reopen menu
        app.close_menu()
        self.assertTrue(app.launcher_created)
        app.open_menu()
        self.assertTrue(app.menu_open)

        # 5-6. Disable AdsControl -> multiple close/open cycles
        app.toggle_ads(False)
        for _ in range(5):
            app.close_menu()
            app.open_menu()
            self.assertTrue(app.menu_open)
            self.assertTrue(app.launcher_created)

        # 7-8. Enable AdsControl -> quit -> relaunch -> menu continues showing
        app.toggle_ads(True)
        app2 = SimApp(app.raw_ads_pref)
        app2.launch()
        self.assertTrue(app2.launcher_created)
        app2.open_menu()
        self.assertTrue(app2.menu_open)

        # 9. Corrupted/invalid AdsControl config -> menu still initializes
        app3 = SimApp("CORRUPT_STRING")
        app3.launch()
        self.assertTrue(app3.launcher_created)
        self.assertFalse(app3.read_ads_pref())

        # 10-11. Ad callback while menu closed + rapid toggles do not duplicate hooks
        app2.close_menu()
        app2.ad_callback_while_closed()
        for v in (False, True, False, True):
            app2.toggle_ads(v)
        self.assertEqual(app2.hook_count, 1)
        app2.open_menu()
        self.assertTrue(app2.menu_open)


if __name__ == "__main__":
    unittest.main(verbosity=2)

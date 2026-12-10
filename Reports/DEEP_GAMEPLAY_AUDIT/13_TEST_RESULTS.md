# 13 — Test Results (`5.41.1874` Audit & Regression Suite)

**Verification Classification:** `UNIT TEST VERIFIED` + `STATIC VERIFIED` (local execution on Windows) | `BUILD VERIFIED` (CI Run `#109`, `48562286981`, `c9ae51e`)

---

## 1. Local Static Audit & Unit/Simulation Test Runs

Executed after creating `Tests/test_deep_gameplay_audit.py`:

### 1.1 `python Tests/static_audit.py`
- **Exit Code:** `0`
- **Observed Output:**
  ```
  STATIC_AUDIT files=52 checks=245 errors=0
  ```

### 1.2 `python Tests/test_adscontrol_logic.py`
- **Exit Code:** `0`
- **Observed Output:**
  ```
  Ran 64 tests in 0.041s

  OK
  ```

### 1.3 `python Tests/test_deep_gameplay_audit.py`
- **Exit Code:** `0`
- **Observed Output:**
  ```
  test_01_role_data_mapping_respects_server_hidden_role (__main__.TestDeepGameplayAudit.test_01_role_data_mapping_respects_server_hidden_role) ... ok
  test_02_player_state_mapping_array_bounds_and_nulls (__main__.TestDeepGameplayAudit.test_02_player_state_mapping_array_bounds_and_nulls) ... ok
  test_03_match_stage_transitions (__main__.TestDeepGameplayAudit.test_03_match_stage_transitions) ... ok
  test_04_role_transformation_sworn_ally (__main__.TestDeepGameplayAudit.test_04_role_transformation_sworn_ally) ... ok
  test_05_death_and_revival_borrowed_life_expiration (__main__.TestDeepGameplayAudit.test_05_death_and_revival_borrowed_life_expiration) ... ok
  test_06_ability_update_and_match_end_clear (__main__.TestDeepGameplayAudit.test_06_ability_update_and_match_end_clear) ... ok
  test_07_item_update_owned_and_quantity_validation (__main__.TestDeepGameplayAudit.test_07_item_update_owned_and_quantity_validation) ... ok
  test_08_chat_sender_mapping_hide_seat_and_sentinel (__main__.TestDeepGameplayAudit.test_08_chat_sender_mapping_hide_seat_and_sentinel) ... ok
  test_09_object_lifecycle_destroyed_and_scene_change (__main__.TestDeepGameplayAudit.test_09_object_lifecycle_destroyed_and_scene_change) ... ok
  test_10_memory_management_match_reset_clears_stale_state (__main__.TestDeepGameplayAudit.test_10_memory_management_match_reset_clears_stale_state) ... ok
  test_11_thread_safety_and_background_foreground (__main__.TestDeepGameplayAudit.test_11_thread_safety_and_background_foreground) ... ok
  test_12_module_init_idempotent_and_clean_shutdown (__main__.TestDeepGameplayAudit.test_12_module_init_idempotent_and_clean_shutdown) ... ok

  ----------------------------------------------------------------------
  Ran 12 tests in 0.002s

  OK
  ```

---

## 2. Scope & Limitations

- `Tests/test_adscontrol_logic.py` and `Tests/test_deep_gameplay_audit.py` are **local Python static/simulation tests** (`UNIT TEST VERIFIED`). They do not execute ARM64 iOS binaries or connect to live Wolvesville servers.
- ARM64 compilation is `BUILD VERIFIED` via GitHub Actions Run `#109` (`48562286981`, `Success`, `320 KB`) on commit `c9ae51e` (no `Source/` files were modified in this audit).
- Live on-device execution on `5.41.1874` remains `UNVERIFIED`.

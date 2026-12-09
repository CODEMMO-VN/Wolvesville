# TOOLKIT DEBUG EVENT CATALOG

Every diagnostic event uses stable `diagnosticCode` identifiers across all 5 tracked modules:

## 1. Runtime Bridge (`Il2CppRuntimeBridge`)
- `RUNTIME_READY` (`INFO`): `il2cpp_domain_get() != NULL` and required symbols resolved.
- `WAITING_FOR_IL2CPP` (`WARN`): `UnityFramework` IL2CPP domain or symbols not yet ready.
- `CLASS_NOT_FOUND` (`ERROR`): `findClassNamespace:name:` failed to locate target class (logs expected namespace/class).
- `METHOD_NOT_FOUND` (`ERROR`): `il2cpp_class_get_method_from_name` returned `NULL` (logs method name & expected arity).
- `EXECUTION_FAILED` (`ERROR`): `il2cpp_runtime_invoke` returned a managed exception (`exc != NULL`).

## 2. Multi-Channel Chat (`MultiChannelChatManager`)
- `WAITING_FOR_RUNTIME` (`WARN`): IL2CPP runtime not ready during chat sync.
- `LOBBY_IDLE` (`INFO`): Not in active match (`stage == Lobby`).
- `NO_AUTHORIZED_DATA` (`INFO`): In match, zero authorized messages received for secondary/unjoined channels.
- `CHAT_INGESTED` (`INFO`): Messages captured and stored in `MultiChannelChatRepository`.
- `CHAT_FILTER_APPLIED` (`INFO`): `InGameChatLogController._lsMessageViewData` updated and `Reload()` invoked.

## 3. Show All Player Roles (`HiddenRolesManager` / `ShowAllPlayerRolesController`)
- `LOBBY_IDLE` (`INFO`): No active match ID.
- `ROLES_SYNCED` (`INFO`): Snapshot validated and `PlayerCardRoleRenderer` applied active badges.
- `ROLE_FETCH_ERROR` (`ERROR`): Authorized feed request or validation returned an error.

## 4. Spam Throw Item (`MiscThrowItemController`)
- `MODULE_OFF` (`INFO`): Spam Throw Item toggle is OFF.
- `WAITING_FOR_RUNTIME` (`WARN`): IL2CPP runtime unavailable.
- `WAITING_FOR_MATCH` (`WARN`): `InGameDataAdmin` inactive or `gameStage` invalid.
- `INVALID_ITEM` (`WARN`): `InGameDataAdmin.itemThrow` missing or `owned/quantity <= 0`.
- `INVALID_TARGET` (`ERROR`): `targetSeatIdx` out of `1..16` or not present in `lsPlayerController[]`.
- `VALIDATION_REJECTED` (`ERROR`): Client cooldown `< 1.0s` or `SendThrowItem` managed exception.
- `VALIDATION_READY` (`INFO`): Pre-flight validation passed (`ValidateOnly`).
- `CLIENT_DISPATCHED` (`INFO`): `SendThrowItem` invoked on `RealTimeManagerPortal`; awaiting `ResponseThrowStuff`.
- `EXECUTION_FAILED` (`ERROR`): Unexpected failure or missing `il2cpp_string_new`.

## 5. Ads Control (`AdsEntitlementService`)
- `ADS_DIAG_OK` (`INFO`): `DataAdmin` / `AdsManager` inspected; logs policy, SDK init, loading, and availability separately.
- `ADS_DIAG_UNAVAILABLE` (`INFO` / `WARN`): Offline, timeout, or `DataAdmin` not instantiated yet.

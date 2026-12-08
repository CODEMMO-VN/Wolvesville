# SECURITY FINDINGS & CONTROL BOUNDARIES
**Target:** Làng Sói `5.40.1196` | **Commit:** `5c0a772`

---

| Area | Client Behavior | Server Control | Test Result | Recommendation |
|---|---|---|---|---|
| **Ads / RemoveAds** | `DataAdmin.IsAllowShowInterstitialAds` & `Helios.Ads.AdsManager` check `PlayFabCustomDataKey.RemoveAds` | PlayFab server-side UserData | `AdsControl` refuses to spoof `RemoveAds`; isolated test harness verified (`UNIT TESTED`) | Keep `RemoveAds` server-authoritative; use official test entitlement in staging |
| **Hidden Roles** | Client receives `PlayerPublic` for all & `PlayerPrivate` for local player (`PlayerWerewolf`/etc. for narrow teammates) | Unrevealed `PlayerPrivate` is `SERVER_PROTECTED` | `RoleDataValidator` preserves `SERVER_PROTECTED` / `Unknown`; live staging check `BLOCKED` | Verify in staging that `PlayerPublic` & `NoticeGangCodeEvent` never leak `RoleNow` pre-reveal |
| **Voice When Dead** | `InGameDataAdmin.lsSeatDead` & `UpdateHellChannelPatch` track death state | SFU room `AuthToken` & channel membership are server-enforced | Local test harness verified (`UNIT TESTED`); live SFU check `BLOCKED` | Keep SFU channel authorization server-enforced |
| **Voice When Muted** | `BlockVoiceMuteController` handles peer mutes (`_sfuMutes`) & local mic | Server `MutedUplink` & moderation mute | 4-way mute matrix verified (`UNIT TESTED`); live SFU check `BLOCKED` | Never allow client to clear peer/moderation SFU mutes |
| **Throw Item (`seatIdxTo`)** | `RealTimeManagerPortal.SendThrowItem` sends `seatIdxTo` (`1..16`) & item ID | Server validates `ItemThrow.owned`, `quantity`, and cooldown | Bounded test harness (<=5, >=1s cooldown) verified (`UNIT TESTED`); live check `BLOCKED` | Enforce server-side rate limits & atomic inventory deduction |

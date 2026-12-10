# 12 — Module Feasibility Matrix (`5.41.1874`)

**Verification Classification:** `STATIC VERIFIED` (architecture & metadata feasibility against `UnityFramework` v5.41.1874)

---

## 1. Feasibility Classification Legend

- **FEASIBLE (Client-Authorized):** Data and APIs exist in the client and are legitimately authorized by the server for the local player.
- **PARTIAL / BOUNDED:** Client UI/actions can be modified locally, but final gameplay truth or penalty enforcement is server-authoritative.
- **INFEASIBLE (Server-Controlled):** Required data is never transmitted to the client (`SERVER_HIDDEN_ROLE`, unowned items, private unauthorized chat channels).

---

## 2. Feature & Module Matrix

| Feature / Module | Feasibility | Client Data / API | Server Authority Boundary | Toolkit Status |
|---|---|---|---|---|
| **Ads Control (Interstitial/Rewarded Suppression)** | **FEASIBLE (Client-Authorized UI/SDK)** | `AdsManager`, `AdsService`, `DataAdmin.IsAllowShowInterstitialAds`, `AdsAnnouncePopup` | Server entitlement (`RemoveAds`) remains separate from client ad-display suppression | Implemented in `Source/` (`c9ae51e`) |
| **F-001 Remove First-Night Curtain** | **FEASIBLE (Client-Display Only)** | `ShowCurtainFirstNight`, `HideCurtainFirstNight`, `_goCurtainFirstNight` | Purely visual overlay; does not alter night phase or role state | Implemented in `Source/` (`c9ae51e`) |
| **F-002 OUT TO HOME (Disconnect Lifecycle)** | **PARTIAL / BOUNDED** | `WaitGameConnectionCleanUpAndBackToHome` (`0x5C35ACC`), `SendQuitGameMessage` (`0x5C33A10`), `UtilityUI.ShowLoadingWaiting(bool, string)` (`0x5F24760`) | Client transition works locally; backend Flee/Reputation/Rank penalty is server-controlled (`UNVERIFIED` live) | Implemented in `Source/` (`c9ae51e`) |
| **Spam Throw Item** | **FEASIBLE (Client-Authorized)** | `ThrowItemsModel` (`0x20` `listThrowItems`), `ItemThrow` (`0x10`..`0x48`), `SendThrowItem` (`0x5C33C28`, `ClientOpCode 12`) | Server validates `owned` & `quantity`; local cache edits alone do not grant items | Implemented in `Source/` (`c9ae51e`) |
| **Anonymous Identity Display** | **PARTIAL / BOUNDED** | `InGameChatLogController._lsMessageViewData` (`0x70`) -> `_lsMessage` (`0x20`) -> `MessageLogInGame` (`seatIdx` `0x7C`, `isHideSeat` `0x81`, `chanel` `0x88`) | Works only when server populates `seatIdx`; if server masks/strips `seatIdx`, client cannot recover it | Implemented in `Source/` (`c9ae51e`) |
| **Show All Player Roles (Hidden Opponents)** | **INFEASIBLE (Server-Controlled)** | `InGameDataAdmin.lsPlayerController` (`0x58`, `PlayerController[]`) -> `PlayerData.roleCode` | `SERVER_HIDDEN_ROLE` is never sent to client until revealed or authorized (pack/lover/ally) | Removed per policy; must NOT be claimed readable |
| **Multi-Channel Chat (Unauthorized Channels)** | **INFEASIBLE (Server-Controlled)** | `ResponseChatMessage(InGameChatMessageData)` | Server filters `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6` by player permissions | Removed per policy |
| **Auto Vote / Auto Pass Bomb / Auto Cast** | **FEASIBLE (Client-Authorized Automation)** | `ClientOpCode`: `ActionVillagerVote=3`, `ActionWerewolfVote=4`, `ActionCastAbility=7`, `ActionBlasterBombHolderPassBomb=18` | Server validates eligibility, phase, cooldown, and target validity | Not implemented (research only) |
| **5.41.1874 Nameless / Sworn Ally / Borrowed Life Inspection** | **PARTIAL / BOUNDED** | `gangPublic`, `namelessGangSworn`, `necromancerReviveRemain`, `_borrowedLifeEndsAtNight`, `OnAllyResponse`, `_allySignature` | Only authorized ally/revive data sent to client is readable | Documented in audit (`03_ROLE_SYSTEM_DEEP_ANALYSIS.md`) |

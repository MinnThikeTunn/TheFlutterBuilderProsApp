# UX Flows, Route Topology & Behavioral Specification

This document defines the exact navigation topology, startup state machine, end-to-end user journeys, role switching, QR acquisition rules, and controller lifecycle invariants for the Builder Rewards application.

---

## 1. Integration Scope Selection

- **Full Dual-Role Scope (Default)**: Implement all **26 named routes** (18 Builder Wallet + 8 App Master) plus the SDK-owned **`RewardsRecoveryPage`** (**27 surfaces total**).
- **Builder-Only Scope** (only if the host project explicitly excludes App Master): Implement the 18 Builder Wallet routes + `RewardsRecoveryPage`, and omit the 8 App Master routes and the `"Open App Master"` entry controls on `/wallet` and `/wallet/overview`.

---

## 2. Complete Route Table (26 Named Routes + `RewardsRecoveryPage`)

### Builder Wallet Routes (18)
| Route Path | Screen | Entry / Purpose |
|---|---|---|
| `/wallet` | `WalletNotActivatedScreen` | **Initial route**. Builder identity entry, start activation, restore from backup |
| `/wallet/activation` | `WalletActivationRequestScreen` | Step 1/3: Request QR, request ID, copy, scan/import response, cancel |
| `/wallet/activation/scan` | `WalletActivationScanScreen` | Full-screen QR scanner for App Master activation response |
| `/wallet/activation/review` | `WalletActivationReviewScreen` | Step 2/3: Verified activation details, biometric approve & reconcile |
| `/wallet/overview` | `WalletOverviewScreen` | Active Rewards home: balance, Receive/Send cards, 5-item menu, App Master switch |
| `/wallet/receive` | `WalletReceiveScreen` | Public Rewards account QR + copyable address |
| `/wallet/send/scan` | `WalletSendScanScreen` | Inline camera/gallery/manual recipient inspection |
| `/wallet/send/amount` | `WalletSendAmountScreen` | Amount entry & transfer preparation |
| `/wallet/send/review` | `WalletSendReviewScreen` | Immutable transfer review, native auth & send |
| `/wallet/send/outcome` | `WalletSendOutcomeScreen` | Transfer outcome, ledger re-check & uncertain-transfer resolution |
| `/wallet/history` | `WalletHistoryScreen` | Paginated confirmed direct Rewards payment history |
| `/wallet/settings/configuration` | `WalletConfigurationRequestScreen` | Step 1/3: Device configuration update request QR |
| `/wallet/settings/configuration/scan` | `WalletConfigurationScanScreen` | Full-screen QR scanner for configuration update |
| `/wallet/settings/configuration/review` | `WalletConfigurationReviewScreen` | Step 2/3: Review verified service update & apply |
| `/wallet/settings/configuration/outcome` | `WalletConfigurationOutcomeScreen` | Step 3/3: Service updated confirmation |
| `/wallet/locked` | `WalletLockedScreen` | Locked or access-disabled screen with unlock/restore actions |
| `/wallet/authentication` | `WalletAuthenticationScreen` | Legacy authentication route |
| `/wallet/remove` | `WalletRemoveScreen` | Authenticated local access disablement confirmation |

### App Master Routes (8)
| Route Path | Screen | Entry / Purpose |
|---|---|---|
| `/app-master` | `AppMasterDashboardScreen` | Overview: capacity, Rewards available, scan/import activation request, Builder roster |
| `/app-master/advanced` | `AppMasterAdvancedScreen` | NOWNodes config, activation settings, status summary, config rotation, distributor import/remove, roster |
| `/app-master/activation/scan` | `AppMasterActivationScanScreen` | Full-screen QR scanner with centered square overlay for Builder request |
| `/app-master/activation/review` | `AppMasterActivationReviewScreen` | Review Builder identity & setup steps, create activation QR |
| `/app-master/activation/qr` | `AppMasterActivationQrScreen` | Display generated activation response QR for Builder |
| `/app-master/configuration/scan` | `AppMasterConfigurationScanScreen` | Full-screen QR scanner for Builder configuration request |
| `/app-master/configuration/review` | `AppMasterConfigurationReviewScreen` | Review Builder configuration request & create update QR |
| `/app-master/configuration/qr` | `AppMasterConfigurationQrScreen` | Display generated configuration update QR |

### SDK-Owned Imperative Surface (1)
- `RewardsRecoveryPage(sdk: walletSdk, onChanged: ...)` from `package:rewards_sdk/rewards_recovery_page.dart`.
- Pushed imperatively (`Navigator.push` / `Get.to`) — **do not** re-implement in host controllers.

---

## 3. Startup Routing State Machine

Initial route opens `/wallet`. On controller ready (`onReady` / post-init), if current route is `/wallet` and not already preparing activation:

1. Call `sdk.getRewardsAccessState()`.
   - If `RewardsAccessState.removed` → **replace stack** (`offAllNamed`) with `/wallet/locked`. Stop.
2. Call `sdk.getActivationStatus()`.
   - If `status.state == WalletActivationState.pending` or `WalletActivationState.uncertain` → call `sdk.reconcileActivation()`.
3. If `status.state == WalletActivationState.active` → **replace stack** (`offAllNamed`) with `/wallet/overview`. Stop.
4. Otherwise call `sdk.restoreActivationRequest()`.
   - If non-null AND current route is still `/wallet`: populate `builderName` and `phone` text fields from `restored.builder`, store `activationRequest`, and **push** (`toNamed`) `/wallet/activation`.
5. If any step throws during startup restoration, swallow safely and keep the user on `/wallet`.

---

## 4. End-to-End User Journeys (Push vs. Replace Semantics)

### Journey 1: Builder Activation Request & Cancellation
1. User enters Builder name and phone number (`+...`, length >= 8) on `/wallet` and taps `'Start activation'`.
2. Controller validates locally, calls `sdk.startActivation(...)`, and **pushes** `/wallet/activation`.
3. Tapping `'Cancel activation'` opens an `AlertDialog` (`'Cancel activation?'`). Confirming (`'Cancel activation'`) calls `sdk.cancelActivation()`, clears `activationRequest`, `builderName`, and `phone`, and **replaces stack** with `/wallet`.

### Journey 2: App Master Initial Setup (Provider & Distributor)
1. From `/app-master`, select `'Advanced'` in the `SegmentedButton` → **replaces stack** with `/app-master/advanced`.
2. Edit NOWNodes endpoint, Environment (`Production` / `Test`), NOWNodes API key, Account funding per activation (default `'2.1'`), and Initial Rewards points (default `'1'`), then tap `'Save and verify settings'`.
   - Calls `sdk.saveAppMasterProviderConfiguration(...)` with `version: (currentVersion ?? 0) + 1`.
   - In `finally`, always clear `nowNodesApiKey = ''` and increment `providerKeyFieldRevision` so the obscured field resets empty even on failure.
3. Under `'Distributor account'`, enter the secret key and tap `'Import and verify account'`:
   - Opens `AlertDialog` (`'Import distributor account?'`).
   - Confirming (`'Import securely'`) calls `sdk.importDistributorSecret(...)`.
   - In `finally`, always clear `distributorSecret = ''` and increment `distributorSecretFieldRevision`.
4. If verified (`DistributorAuthorityState.ready`), `'Remove distributor account'` `TextButton.icon` appears → opens `AlertDialog` (`'Remove distributor account?'`) → confirming (`'Remove account'`) calls `sdk.removeDistributorAuthority()`.

### Journey 3: App Master Builder Approval
1. On `/app-master`, tap `'Scan activation request'` (**pushes** `/app-master/activation/scan`) or `'Import QR image'` (calls `qrInputAdapter.importFromGallery()`).
2. Decoded QR string is passed byte-for-byte to `sdk.inspectBuilderRequest(value)`.
   - On success: if from scanner, **replace top route** (`offNamed`) with `/app-master/activation/review`; if from gallery, **replace top route** (`offNamed`) or push `/app-master/activation/review`.
   - On error from scanner: set `qrInputError` and **pop** back to `/app-master`.
3. Dashboard also shows `'Resume Builder review'` above `'Scan activation request'` whenever `activationRequestReview != null` (restored on startup).
4. On `/app-master/activation/review`, tap `'Create activation QR'` → calls `sdk.approveBuilderRequest(review.requestId)` → **pushes** `/app-master/activation/qr`.
5. On `/app-master/activation/qr`, `'Done'` **replaces stack** with `/app-master`.

### Journey 4: Builder Activation Completion
1. On `/wallet/activation`, tap `'Scan activation QR'` (**pushes** `/wallet/activation/scan`) or `'Import QR image'`.
2. Decoded QR string is passed to `sdk.inspectActivationResponse(value)`.
   - On success: `offNamed('/wallet/activation/review')`.
   - On `WalletSdkException` while on `/wallet/activation/scan`: set `activationResponseError` and **pop** back.
3. On `/wallet/activation/review`, tap `'Approve and activate'`:
   - Calls `sdk.approveActivation(review.responseId)`.
   - If outcome state is not `rejected`, calls `sdk.reconcileActivation()`.
   - If reconciled state is `active` → **replaces stack** with `/wallet/overview`.
   - Otherwise updates `activationOutcome` (`rejected` if `failed`, else `uncertain`) and displays the outcome notice on the review screen.

### Journey 5: Daily Overview, Receive & History
1. `/wallet/overview` triggers `refreshRewardsBalance()` via `addPostFrameCallback` on mount.
   - Refresh failure preserves the previously loaded balance and sets `isBalanceStale = true`, *unless* error code is `rewardsIdentityUnavailable` (which clears `rewardsBalance = null`).
2. Tapping `'Receive'` **pushes** `/wallet/receive` and invokes `loadReceiveIdentity()` (`sdk.getRewardsReceiveIdentity()`).
3. Tapping `'Rewards history'` **pushes** `/wallet/history`, which calls `loadRewardsHistory()` via `addPostFrameCallback` on mount.
   - `'Load more history'` appends `page.items` deduplicated by `item.id` and validates that `publicAccount`, `environment`, and `assetCode` match the previous page (otherwise clears items/page and throws `rewardsIdentityUnavailable`).
   - Refresh failure preserves existing rows and sets `isHistoryStale = historyPage != null` (unless `rewardsIdentityUnavailable`).

### Journey 6: Send Transfer, Auth, Outcome & Pending Resolution
1. Tapping `'Send'` on `/wallet/overview` clears recipient observation & text, then **pushes** `/wallet/send/scan`.
2. Recipient can be checked via inline camera (`'Scan receiving QR'`), gallery (`'Import QR image'`), or manual input (`'Check recipient'`).
   - Editing the text field immediately calls `clearRecipientObservation()`.
   - Checking calls `sdk.inspectRewardsRecipient(value)` and overwrites the field text with `result.publicAccount`.
3. Tapping `'Enter amount'` clears `transferReview`, `transferError`, and `amountController`, then **pushes** `/wallet/send/amount`.
4. Editing amount clears `transferReview`. Tapping `'Prepare transfer review'` calls `sdk.prepareRewardsTransfer(...)` then `sdk.getPreparedRewardsTransfer(review.reviewId)`, and **pushes** `/wallet/send/review`.
5. `/wallet/send/review` wraps the page in `PopScope(canPop: !isSendingTransfer)`:
   - Popping automatically calls `sdk.cancelRewardsTransferAuthorization()`.
   - `'Confirm and send'` calls `sdk.approveRewardsTransfer(review.reviewId)` → `offNamed('/wallet/send/outcome')` + `refreshRewardsBalance()`.
   - If `approveRewardsTransfer` throws `WalletSdkException`, controller checks `sdk.getRewardsTransferStatus()` without retrying submission; if non-null, navigates `offNamed('/wallet/send/outcome')`.
6. `/wallet/send/outcome` (also reachable from Overview's `'Latest transfer status'` tile via `checkRewardsTransfer()` + push):
   - `'Check saved transfer'` calls `sdk.getRewardsTransferStatus(reconcile: true)`.
   - When `outcome.state == RewardsTransferState.uncertain`, renders the pending resolution controls (`'Resolve expired transfer'` and optional 64-char conflicting hash `'Verify support reference'`).
   - `'Return to Rewards'` **replaces stack** with `/wallet/overview`.

### Journey 7: Provider Configuration Rotation (Builder ↔ App Master)
- **Builder side**: Overview `'Update Rewards service'` → `sdk.createConfigurationRequest()` → **pushes** `/wallet/settings/configuration` → scan (`offNamed` to review) or import update → `'Apply service update'` (`offNamed('/wallet/settings/configuration/outcome')`) → `'Return to Rewards'` **replaces stack** with `/wallet/overview`.
- **App Master side**: Advanced `'Scan Builder update request'` (**pushes** `/app-master/configuration/scan`) or `'Import Builder request image'` → `sdk.inspectConfigurationRequest()` → `offNamed('/app-master/configuration/review')` → `'Create update QR'` (**pushes** `/app-master/configuration/qr`) → `'Done'` **replaces stack** with `/app-master/advanced`.

### Journey 8: Lock, Unlock & Local Access Removal
- Overview header lock button calls `sdk.lockRewards()`, clears `transferReview` & `authorizationMessage`, refreshes `accessState`, and **pushes** `/wallet/locked`.
- On `/wallet/locked`, `'Unlock Rewards'` / `'Restore Rewards access'` calls `sdk.unlockRewards()`; if `accessState == unlocked`, **replaces stack** with `/wallet/overview`.
- Overview `'Remove Rewards access'` **pushes** `/wallet/remove` (protected by `PopScope(canPop: !isChangingAccess)`). `'Authenticate and disable access'` calls `sdk.removeRewardsAccess()`, clears all derived wallet state/inputs, and **replaces stack** with `/wallet/locked` (which renders the `removed` copy variant).

### Journey 9: Off-Device Encrypted Backup, Restore & Permanent Device Erasure
- Entry points: `/wallet` (`'Restore Rewards from backup'`), `/wallet/overview` (`'Back up or restore Rewards'`), `/wallet/locked` (`'Restore from backup'`).
- All three push `RewardsRecoveryPage(sdk: walletSdk, onChanged: ...)`.
- Inside `onChanged`: clear all cached wallet observables (`rewardsBalance`, `receiveIdentity`, `rewardsRecipient`, `transferReview`, `transferOutcome`, `historyItems`, `historyPage`, `amountController`, `recipientController`), call `refreshAccessState()`, and **replace stack** with `/wallet/locked` if `accessState == removed`, else `/wallet/overview`.
- `RewardsRecoveryPage` itself clears password/backup state on `AppLifecycleState.paused`/`hidden`/`detached` and blocks back navigation while busy.

---

## 5. Role-Switching Matrix

| From | Control | Action |
|---|---|---|
| `/wallet` | Header trailing icon (`Icons.hub_outlined`, tooltip `'Open App Master'`) | `offAllNamed('/app-master')` |
| `/wallet/overview` | Body `OutlinedButton.icon` (`Icons.hub_outlined`, `'Open App Master'`) | `offAllNamed('/app-master')` |
| `/app-master` | Header trailing icon (`Icons.card_giftcard_outlined`, tooltip `'Open User Rewards'`) | `offAllNamed('/wallet')` |
| `/app-master` & `/app-master/advanced` | `SegmentedButton` segment `'My Rewards'` | `offAllNamed('/wallet')` |
| `/app-master` ↔ `/app-master/advanced` | `SegmentedButton` `'Overview'` / `'Advanced'` | `offAllNamed('/app-master')` / `offAllNamed('/app-master/advanced')` |

---

## 6. App Master Startup & Roster Rules

- On `AppMasterController.onReady()`, fire 5 unawaited calls:
  1. `restoreProviderConfigurationStatus()` (also populates `activationFunding`, `initialRewards`, `providerEnvironment`)
  2. `restoreDistributorAuthorityStatus()`
  3. `restoreActivationRequestReview()`
  4. `refreshOverview()`
  5. `loadRoster()`
- `loadRoster({bool more = false})`:
  - When `more == true`, verify `page.environment == previous?.environment` and `page.authorityAccount == previous?.authorityAccount` (else throw `WalletSdkException(code: rosterAccessDenied, safeMessage: 'Refresh Builder access after changing App Master settings.', canRetry: false)`), and reject duplicate entry IDs with `StateError('Non-progressing roster.')`.
  - On any error, clear `rosterEntries` and `rosterPage`.

---

## 7. QR Input Adapter Rules (`QrInputAdapter`)

Both camera capture and gallery import normalize through one shared rule:
1. Restrict scanner/decoder to `BarcodeFormat.qrCode`.
2. Deduplicate all non-empty `barcode.rawValue` strings into a `Set<String>`.
3. If `0` values → `QrInputFailure.unreadable`.
4. If `> 1` distinct values → `QrInputFailure.multipleCodes`.
5. If `1` value → `QrInputResult.value(values.single)` forwarded byte-for-byte to the SDK.
6. Gallery picker returning `null` → `QrInputFailure.cancelled` (must NOT display an error message).

---

## 8. Controller Lifetime & Security Invariants

- **Application-scoped controllers**: `WalletController` and `AppMasterController` (or their Riverpod/Bloc equivalents) MUST be permanent/app-scoped so shared `TextEditingController`s (`builderName`, `phone`, `amount`, `recipient`) are never disposed while route replacements rebuild screens.
- **Secret field clearing**: `nowNodesApiKey` and `distributorSecret` MUST be cleared in `finally` and their form fields forced to recreate empty via `ValueKey<int>` revision counters.
- **Safe error surfacing**: Always display `error.safeMessage` from `WalletSdkException` and never expose raw secrets, private keys, or stack traces.

# UI/UX Parity Verification Checklist

Run this checklist after integrating Builder Rewards into any host Flutter app to confirm **100% flow, layout, button, copy, and security parity** with zero missing screens or misplaced text.

---

## 1. Surface & Route Coverage (27 Surfaces)

### Builder Wallet (18 Named Routes)
- [ ] `/wallet` (`WalletNotActivatedScreen`) — initial route, App Master header button, editable `BuilderIdentityCard`, `'Start activation'`, `'Restore Rewards from backup'`, `WalletPreviewNotice`
- [ ] `/wallet/activation` (`WalletActivationRequestScreen`) — `Request • 1 of 3`, summary card (`'Waiting for activation'`), QR + `requestId` + `Expires at HH:mm`, `'Copy activation request'`, `'Scan activation QR'`, `'Import QR image'`, `'Cancel activation'` + confirmation dialog, 2 boundary notices
- [ ] `/wallet/activation/scan` (`WalletActivationScanScreen`) — `AppBar('Scan activation QR')`, `MobileScanner`, permission/unavailable copy
- [ ] `/wallet/activation/review` (`WalletActivationReviewScreen`) — `Review • 2 of 3`, `'Activation verified'`, `'Approve and activate'`, `'Choose another QR image'`
- [ ] `/wallet/overview` (`WalletOverviewScreen`) — Lock trailing icon, `_RewardsBalanceCard` (auto-refresh on mount), 2-column `Receive` & `Send` `WalletActionCard`s, 5-item menu card (`Rewards history`, `Latest transfer status`, `Update Rewards service`, `Remove Rewards access`, `Back up or restore Rewards`), `'Open App Master'`, `WalletPreviewNotice`
- [ ] `/wallet/receive` (`WalletReceiveScreen`) — loading / error+retry / QR + `'Public Rewards account'` + `'Copy Rewards account'` + `'Done'`
- [ ] `/wallet/send/scan` (`WalletSendScanScreen`) — inline 250px camera toggle (`'Scan receiving QR'` / `'Close camera'`), `'Import QR image'`, `'Public receiving account'` clearing observation on edit, `'Check recipient'`, checked summary + `'Enter amount'`
- [ ] `/wallet/send/amount` (`WalletSendAmountScreen`) — `'Receiving account'`, `'Rewards amount'` with `assetCode` suffix clearing review on edit, `'Prepare transfer review'`
- [ ] `/wallet/send/review` (`WalletSendReviewScreen`) — `PopScope` cancel-on-pop guard, 6 `WalletReviewRow`s, `'Confirm and send'`, `'Go back'`
- [ ] `/wallet/send/outcome` (`WalletSendOutcomeScreen`) — 4 outcome headlines, `'Check saved transfer'`, conditional `_PendingResolution` (`'Resolve expired transfer'`, 64-char reference field, `'Verify support reference'`), `'Return to Rewards'`
- [ ] `/wallet/history` (`WalletHistoryScreen`) — auto-load on mount, refresh icon, `'Retry history'`, stale banner, `'No Rewards payments on the pages checked.'`, `'Load more history'`
- [ ] `/wallet/settings/configuration` (`WalletConfigurationRequestScreen`) — `Request • 1 of 3`, QR, Request ID & Valid until `YYYY-MM-DD HH:mm`, `'Scan update QR'`, `'Import update QR image'`
- [ ] `/wallet/settings/configuration/scan` (`WalletConfigurationScanScreen`) — `AppBar('Scan configuration update')`
- [ ] `/wallet/settings/configuration/review` (`WalletConfigurationReviewScreen`) — `Review • 2 of 3`, `'Update verified'`, `'Apply service update'`
- [ ] `/wallet/settings/configuration/outcome` (`WalletConfigurationOutcomeScreen`) — `Complete • 3 of 3`, `'Configuration ready'`, `'Return to Rewards'`
- [ ] `/wallet/locked` (`WalletLockedScreen`) — dual-mode copy (`locked` vs `removed`), `'Unlock Rewards'` / `'Restore Rewards access'`, `'Restore from backup'`
- [ ] `/wallet/authentication` (`WalletAuthenticationScreen`) — `'Authenticate'`, `'Cancel'`
- [ ] `/wallet/remove` (`WalletRemoveScreen`) — `PopScope` guard, `'Authenticate and disable access'`, `'Keep Rewards access'`

### App Master (8 Named Routes)
- [ ] `/app-master` (`AppMasterDashboardScreen`) — `'Open User Rewards'` header icon, 3-way `SegmentedButton`, `'Refresh status'`, Activation capacity card, Rewards available card, conditional `'Resume Builder review'`, `'Scan activation request'`, `'Import QR image'`, `BuilderRosterSection`
- [ ] `/app-master/advanced` (`AppMasterAdvancedScreen`) — 3-way `SegmentedButton`, NOWNodes + Activation settings card, Status Summary card, Builder configuration updates card, Distributor account card + 2 confirmation dialogs, `BuilderRosterSection`, `WalletBoundaryNotice`
- [ ] `/app-master/activation/scan` (`AppMasterActivationScanScreen`) — `AppBar('Scan activation request')`, 72% white rounded-20 overlay, icon+text error builder
- [ ] `/app-master/activation/review` (`AppMasterActivationReviewScreen`) — empty guard + `'Back to App Master'`, OR `'Request verified'` + `'Activation package'` cards, `'Create activation QR'`, `'Cancel'`
- [ ] `/app-master/activation/qr` (`AppMasterActivationQrScreen`) — bordered QR frame, `'Builder activation package'`, `'Save QR image'` snackbar, `'Done'`
- [ ] `/app-master/configuration/scan` (`AppMasterConfigurationScanScreen`) — `AppBar('Scan configuration request')`, no overlay, text-only error
- [ ] `/app-master/configuration/review` (`AppMasterConfigurationReviewScreen`) — `'Request verified'` card, `'Create update QR'`
- [ ] `/app-master/configuration/qr` (`AppMasterConfigurationQrScreen`) — QR, Update ID & Request ID rows, `'Done'`

### SDK-Owned Surface (1)
- [ ] `RewardsRecoveryPage` pushed directly from `package:rewards_sdk/rewards_recovery_page.dart` with `onChanged` clearing derived wallet state and re-routing

---

## 2. Behavioral & Security Parity Checks

- [ ] Startup state machine routes `removed -> /wallet/locked`, `active -> /wallet/overview`, pending request -> `/wallet/activation`
- [ ] Shared `TextEditingController`s survive route replacements (`offNamed` / `offAllNamed`)
- [ ] `nowNodesApiKey` and `distributorSecret` clear in `finally` via revision `ValueKey` even on error
- [ ] `QrInputAdapter` rejects multi-QR captures and treats cancelled gallery pick without an error banner
- [ ] Stale balance & stale history rows stay visible on refresh failure (except `rewardsIdentityUnavailable`)
- [ ] Design system resolution: uses host app theme if present, or `default-design-system.md` if host has none
- [ ] Zero `rewards_sdk/sandbox.dart` imports in `lib/`

---

## 3. Widget-Test Parity Assertions Template

Add widget tests using `SeedableSandbox` / fake `WalletSdk` verifying key copy and actions exist:

```dart
// Initial route
expect(find.text('Rewards is not activated'), findsOneWidget);
expect(find.text('Start activation'), findsOneWidget);
expect(find.text('Restore Rewards from backup'), findsOneWidget);

// Overview
expect(find.text('Available balance'), findsOneWidget);
expect(find.text('Receive'), findsOneWidget);
expect(find.text('Send'), findsOneWidget);
expect(find.text('Rewards history'), findsOneWidget);
expect(find.text('Latest transfer status'), findsOneWidget);
expect(find.text('Update Rewards service'), findsOneWidget);
expect(find.text('Remove Rewards access'), findsOneWidget);
expect(find.text('Back up or restore Rewards'), findsOneWidget);

// App Master Dashboard & Advanced
expect(find.text('Activation capacity'), findsOneWidget);
expect(find.text('Rewards available'), findsOneWidget);
expect(find.text('Builders and Rewards'), findsOneWidget);
expect(find.text('Save and verify settings'), findsOneWidget);
expect(find.text('Import and verify account'), findsOneWidget);
```

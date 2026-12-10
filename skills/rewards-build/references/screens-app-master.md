# App Master Screens: Exhaustive Slot-by-Slot Specification (8 Routes)

This document specifies **every** shared App Master primitive and all **8 App Master routes** in exact top-to-bottom order. When adapting to a host design system, replace visual styling tokens/widgets via `default-design-system.md` while keeping **100% of the slot order, button hierarchy, icons, dialogs, snackbars, and literal copy**.

---

## Section A: Shared App Master Primitives

### `AppMasterPage({required String title, required String subtitle, required List<Widget> children, Widget? trailing})`
- `Scaffold` (no `AppBar`, no `bottomNavigationBar`, no `Drawer`)
- `SafeArea` -> `ListView(padding: EdgeInsets.fromLTRB(20, 18, 20, 32), children: [FeatureHeader(title, subtitle, trailing), SizedBox(height: 24), ...children])`
- When `trailing` is omitted, `FeatureHeader` renders the default no-op `'Notifications preview'` tonal icon button (`Icons.notifications_none_rounded`).

### Top-Level 3-Way `SegmentedButton<String>`
Rendered at index 0 of both `AppMasterDashboardScreen` (`selected: {'overview'}`) and `AppMasterAdvancedScreen` (`selected: {'advanced'}`):
- Segment 1: `value: 'overview'`, `label: Text('Overview')`, `icon: Icon(Icons.hub_outlined)` -> `offAllNamed('/app-master')`
- Segment 2: `value: 'advanced'`, `label: Text('Advanced')`, `icon: Icon(Icons.tune)` -> `offAllNamed('/app-master/advanced')`
- Segment 3: `value: 'rewards'`, `label: Text('My Rewards')`, `icon: Icon(Icons.card_giftcard_outlined)` -> `offAllNamed('/wallet')`

### `BuilderRosterSection`
`Column(crossAxisAlignment: CrossAxisAlignment.stretch)`:
1. `Row`:
   - `Expanded`: `Text('Builders and Rewards', style: titleLarge)`
   - `IconButton(icon: Icons.refresh, tooltip: 'Refresh Builder access', onPressed: isLoadingRoster ? null : loadRoster)`
2. Conditional `if (isLoadingRoster)`: `LinearProgressIndicator()`
3. Conditional `if (rosterError.isNotEmpty)`: `WalletCard(child: Text(rosterError))`
4. Conditional `if (!isLoadingRoster && rosterError.isEmpty && rosterEntries.isEmpty)`: `WalletCard(child: Text('No Builders are listed for this App Master.'))`
5. For each `entry` in `rosterEntries`:
   - `Padding(only(bottom: 10))` -> `WalletCard` -> `ListTile`:
     - `title`: `Text(entry.displayName)`
     - `subtitle`: `Text('${entry.publicAccount ?? 'Account not linked'}\nUpdated ${entry.updatedAt.toLocal()}')`
     - `isThreeLine`: `true`
     - `trailing`: `Text(...)`:
       - `BuilderAccessState.pending`: `'Awaiting approval'`
       - `BuilderAccessState.active`: `'${entry.rewardsBalance ?? '—'} points'`
       - `BuilderAccessState.suspended`: `'${entry.rewardsBalance ?? '—'} points\nRestricted'`
6. Conditional `if (rosterPage?.nextCursor != null)`:
   - **`OutlinedButton`**: `onPressed: isLoadingRoster ? null : () => loadRoster(more: true)`, `child: Text('Load more Builders')`

---

## Section B: All 8 App Master Screens

### 1. `AppMasterDashboardScreen` (`'/app-master'`)
- **Header (`AppMasterPage`)**:
  - Title: `'App Master'`
  - Subtitle: `'Activate Builders and manage Rewards access.'`
  - Trailing: `IconButton.filledTonal(icon: Icons.card_giftcard_outlined, tooltip: 'Open User Rewards', onPressed: openBuilderWallet)`
- **Body (top to bottom)**:
  1. `SegmentedButton<String>` (`selected: {'overview'}`)
  2. `SizedBox(height: 16)`
  3. `Align(alignment: Alignment.centerRight)` -> **`TextButton.icon`**:
     - Disabled when `isRefreshingOverview`
     - Icon: loading `16x16 CircularProgressIndicator(strokeWidth: 2)` / idle `Icons.refresh`
     - Label: `'Refresh status'`
     - Action: `refreshOverview()`
  4. `WalletCard` (Activation capacity card) -> `Row`:
     - `CircleAvatar(backgroundColor: violetSoft, child: Icon(Icons.group_add_outlined, color: violet))`
     - `SizedBox(width: 14)`
     - `Expanded` -> `Column(crossAxisAlignment: start)`:
       - `Text('Activation capacity')`
       - `SizedBox(height: 4)`
       - `Text(overview == null ? '—' : '${overview.activationCapacity} Builders', style: TextStyle(fontSize: 26, fontWeight: w800))`
       - `SizedBox(height: 4)`
       - `Text(overview?.serviceStatus ?? 'Complete setup in Advanced')`
  5. `SizedBox(height: 12)`
  6. `WalletCard` (Rewards available card) -> `Row`:
     - `CircleAvatar(backgroundColor: primarySoft, child: Icon(Icons.loyalty_outlined, color: primaryDark))`
     - `SizedBox(width: 14)`
     - `Expanded` -> `Column(crossAxisAlignment: start)`:
       - `Text('Rewards available')`
       - `SizedBox(height: 4)`
       - `Text(overview == null ? '—' : '${overview.rewardsAvailable} Rewards', style: TextStyle(fontSize: 20, fontWeight: w800))`
  7. Conditional `if (overviewError.isNotEmpty)`: `Padding(top: 8)` -> `Text(overviewError, style: TextStyle(color: colorScheme.error))`
  8. `SizedBox(height: 18)`
  9. `Column(crossAxisAlignment: stretch)` (Activation actions):
     - Conditional `if (activationRequestReview != null)`:
       - **`OutlinedButton.icon`**: icon `Icons.fact_check_outlined`, label `'Resume Builder review'`, action `openActivationReview()` → pushes `/app-master/activation/review`
       - `SizedBox(height: 4)`
     - **`FilledButton.icon`**: icon `Icons.qr_code_scanner`, label `'Scan activation request'`, action `openActivationScanner()` → pushes `/app-master/activation/scan`
     - **`OutlinedButton.icon`** *(no `SizedBox` gap above)*:
       - Disabled when `isImportingActivationRequest`
       - Icon: loading `18x18 CircularProgressIndicator(strokeWidth: 2)` / idle `Icons.image_outlined`
       - Label: `isImportingActivationRequest ? 'Reading QR image…' : 'Import QR image'`
       - Action: `importActivationRequest()`
     - Conditional `if (qrInputError.isNotEmpty)`: `Padding(top: 8)` -> `Text(qrInputError, style: TextStyle(color: colorScheme.error))`
  10. `SizedBox(height: 22)`
  11. `BuilderRosterSection`

---

### 2. `AppMasterAdvancedScreen` (`'/app-master/advanced'`)
- **Header (`AppMasterPage`)**:
  - Title: `'Advanced'`
  - Subtitle: `'App Master service configuration and support details.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `SegmentedButton<String>` (`selected: {'advanced'}`)
  2. `SizedBox(height: 16)`
  3. **`WalletCard` #1 — NOWNodes Configuration & Activation Settings** -> `Column(crossAxisAlignment: start)`:
     1. `Text('NOWNodes configuration', style: titleLarge)`
     2. `SizedBox(height: 8)`
     3. `Text('App Master only. The Wallet SDK protects this configuration and provisions it to a Builder during activation.', style: bodyMedium)`
     4. `SizedBox(height: 16)`
     5. `TextFormField`: `initialValue: nowNodesEndpoint` (default `'https://xlm.nownodes.io'`), `keyboardType: TextInputType.url`, `decoration: InputDecoration(labelText: 'NOWNodes endpoint')`
     6. `SizedBox(height: 12)`
     7. `DropdownButtonFormField<ProviderEnvironment>`: `decoration: InputDecoration(labelText: 'Environment')`, items `ProviderEnvironment.production` (`'Production'`) & `ProviderEnvironment.test` (`'Test'`), disabled when `isSavingProviderConfiguration`
     8. `SizedBox(height: 12)`
     9. `TextFormField`: `key: ValueKey<int>(providerKeyFieldRevision)`, `obscureText: true`, `enableSuggestions: false`, `autocorrect: false`, `decoration: InputDecoration(labelText: 'NOWNodes API key')` *(resets empty in `finally` via revision bump)*
     10. `SizedBox(height: 14)`
     11. `WalletStatusBadge(label: _statusLabel(providerConfigurationStatus))`:
         - `notConfigured`: `'Not configured'`
         - `pendingVerification`: `'Verification pending'`
         - `ready`: `'Configuration v${status.version} ready'`
     12. `SizedBox(height: 14)`
     13. `Text('Activation settings', style: titleMedium)`
     14. `SizedBox(height: 12)`
     15. `TextFormField`: `key: ValueKey('funding-${status.version}')`, `initialValue: activationFunding` (default `'2.1'`), `keyboardType: TextInputType.numberWithOptions(decimal: true)`, `decoration: InputDecoration(labelText: 'Account funding per activation', helperText: 'Behind-the-scenes account funding. Minimum 1.5.')`
     16. `SizedBox(height: 12)`
     17. `TextFormField`: `key: ValueKey('rewards-${status.version}')`, `initialValue: initialRewards` (default `'1'`), `keyboardType: TextInputType.numberWithOptions(decimal: true)`, `decoration: InputDecoration(labelText: 'Initial Rewards points', helperText: 'Points granted to each newly activated Builder.')`
     18. Conditional `if (providerConfigurationError.isNotEmpty)`: `Padding(top: 10)` -> `Text(providerConfigurationError, style: TextStyle(color: colorScheme.error))`
     19. `SizedBox(height: 14)`
     20. `SizedBox(width: double.infinity)` -> **`FilledButton.icon`**: disabled when `isSavingProviderConfiguration`, icon loading `18x18` spinner / idle `Icons.health_and_safety_outlined`, label `isSavingProviderConfiguration ? 'Checking settings…' : 'Save and verify settings'`, action `saveProviderConfiguration()`
     21. `SizedBox(height: 10)`
     22. `Text('The API key is checked directly with NOWNodes and retained only in protected storage after verification.', style: bodySmall)`
  4. `SizedBox(height: 16)`
  5. **`WalletCard` #2 — Status Summary** -> `Column(crossAxisAlignment: start)`:
     1. `WalletStatusBadge(label: _statusLabel(providerConfigurationStatus))`
     2. `SizedBox(height: 18)`
     3. `WalletReviewRow(label: 'Environment', value: ...)` (`'Test'` or `'Production'`)
     4. `WalletReviewRow(label: 'Configuration version', value: 'v${status.version ?? 0}')`
     5. `WalletReviewRow(label: 'Activation capacity', value: overview == null ? 'Not refreshed' : '${overview.activationCapacity} Builders')`
     6. `WalletReviewRow(label: 'Rewards available', value: overview == null ? 'Not refreshed' : '${overview.rewardsAvailable} Rewards')`
     7. `WalletReviewRow(label: 'Last service check', value: lastCheckedAt == null ? 'Not checked' : 'YYYY-MM-DD HH:mm')`
  6. `SizedBox(height: 18)`
  7. **`WalletCard` #3 — Builder Configuration Updates** -> `Column(crossAxisAlignment: start)`:
     1. `Text('Builder configuration updates', style: titleLarge)`
     2. `SizedBox(height: 8)`
     3. `Text('Scan a Builder request to create an expiring, device-bound update from the current verified configuration.')`
     4. Conditional `if (configurationRotationError.isNotEmpty)`: `Padding(top: 10)` -> `Text(configurationRotationError, style: TextStyle(color: colorScheme.error))`
     5. `SizedBox(height: 14)`
     6. `SizedBox(width: double.infinity)` -> **`FilledButton.icon`**: icon `Icons.qr_code_scanner`, label `'Scan Builder update request'`, action `openConfigurationScanner()` → pushes `/app-master/configuration/scan`
     7. `SizedBox(width: double.infinity)` -> **`OutlinedButton.icon`** *(no `SizedBox` gap above)*: disabled when `isImportingConfigurationRequest`, icon loading `18x18` spinner / idle `Icons.image_outlined`, label `'Import Builder request image'`, action `importConfigurationRequest()`
  8. `SizedBox(height: 18)`
  9. **`WalletCard` #4 — Distributor Account** -> `Column(crossAxisAlignment: start)`:
     1. `Text('Distributor account', style: titleLarge)`
     2. `SizedBox(height: 8)`
     3. `Text('App Master only. Import the existing account secret once. It will be verified and kept in protected device storage.')`
     4. `SizedBox(height: 14)`
     5. `TextFormField`: `key: ValueKey<int>(distributorSecretFieldRevision)`, `obscureText: true`, `enableSuggestions: false`, `autocorrect: false`, `decoration: InputDecoration(labelText: 'Distributor secret key', helperText: 'Entered once and never displayed again')`
     6. `SizedBox(height: 12)`
     7. `WalletStatusBadge(label: distributorAuthorityStatus.state == ready ? 'Distributor verified' : 'Distributor not configured')`
     8. Conditional `if (distributorAuthorityStatus.maskedAccountId != null)`: `SizedBox(height: 12)` + `WalletReviewRow(label: 'Account', value: maskedAccountId)`
     9. Conditional `if (distributorAuthorityError.isNotEmpty)`: `Padding(top: 10)` -> `Text(distributorAuthorityError, style: TextStyle(color: colorScheme.error))`
     10. `SizedBox(height: 14)`
     11. `SizedBox(width: double.infinity)` -> **`FilledButton.icon`**: disabled when `isSavingDistributorAuthority`, icon loading `18x18` spinner / idle `Icons.key_outlined`, label `isSavingDistributorAuthority ? 'Verifying account…' : 'Import and verify account'`, action opens `AlertDialog`:
         - Title: `'Import distributor account?'`
         - Content: `'Anyone with this secret controls the distributor account. Continue only on the App Master device.'`
         - Actions: `TextButton('Cancel')`, `FilledButton('Import securely')` -> calls `importDistributorAuthority()`
     12. Conditional `if (distributorAuthorityStatus.state == ready)`:
         - **`TextButton.icon`** *(left-aligned)*: icon `Icons.delete_outline`, label `'Remove distributor account'`, action opens `AlertDialog`:
           - Title: `'Remove distributor account?'`
           - Content: `'New Builder activations will stop until an account is imported again.'`
           - Actions: `TextButton('Keep account')`, `FilledButton('Remove account')` -> calls `removeDistributorAuthority()`
  10. `SizedBox(height: 18)`
  11. `BuilderRosterSection`
  12. `WalletBoundaryNotice` *(no `SizedBox` gap above)*: icon `Icons.admin_panel_settings_outlined`, text `'The API key is masked here. The Wallet SDK validates it, stores it securely, and will include it only in an encrypted, device-bound activation payload.'`

---

### 3. `AppMasterActivationScanScreen` (`'/app-master/activation/scan'`)
- **Header (`AppBar`)**: `Scaffold(appBar: AppBar(title: const Text('Scan activation request')))` (automatic back button, no trailing).
- **Body**: `MobileScanner(formats: [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates)`:
  - `overlayBuilder`: `Center` -> `Container(width: maxWidth * 0.72, height: maxWidth * 0.72, decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(20)))`
  - `errorBuilder`: `Center` -> `Padding(all: 32)` -> `Column(mainAxisSize: MainAxisSize.min)`:
    - `Icon(denied ? Icons.no_photography_outlined : Icons.qr_code_2, size: 48)`
    - `SizedBox(height: 16)`
    - `Text(denied ? 'Camera access was denied. You can import a QR image instead.' : 'The camera scanner is unavailable on this device.', textAlign: TextAlign.center)`
  - On invalid QR capture: calls `handleQrFailure(result.failure!)` and stays on scanner.
  - On valid QR: stops scanner, calls `acceptActivationRequest(value)` → `offNamed('/app-master/activation/review')` or pops back with `qrInputError`.

---

### 4. `AppMasterActivationReviewScreen` (`'/app-master/activation/review'`)
- **Header (`AppMasterPage`)**:
  - Title: `'Activate Builder'`
  - Subtitle: `'Review the Builder request and activation setup.'`
  - Trailing: default `'Notifications preview'`
- **Body**:
  - **If `activationRequestReview == null`**:
    1. `WalletBoundaryNotice(icon: Icons.qr_code_2, text: 'Scan or import a valid Builder activation request first.')`
    2. `SizedBox(height: 16)`
    3. **`OutlinedButton`**: label `'Back to App Master'`, action `finishActivation()` (`offAllNamed('/app-master')`)
  - **Else (`review != null`)**:
    1. `WalletCard` #1 -> `Column(crossAxisAlignment: start)`:
       - `WalletStatusBadge(label: 'Request verified')`
       - `SizedBox(height: 18)`
       - `WalletReviewRow(label: 'Builder', value: review.builder.displayName)`
       - `WalletReviewRow(label: 'Phone', value: review.builder.phone)`
       - `WalletReviewRow(label: 'Activation ID', value: review.requestId)`
       - `WalletReviewRow(label: 'Valid until', value: _formatExpiry(review.expiresAt))` *(local `H:mm`, hour NOT zero-padded)*
    2. `SizedBox(height: 14)`
    3. `WalletCard` #2 -> `Column(crossAxisAlignment: start)`:
       - `Text('Activation package', style: TextStyle(fontSize: 18, fontWeight: w800))`
       - `SizedBox(height: 16)`
       - For `index = 0 .. review.setupSteps.length - 1`: `WalletReviewRow(label: '${index + 1}. ${review.setupSteps[index]}', value: index == 0 ? 'Activation costs covered' : 'Ready')`
       - `WalletReviewRow(label: 'Setup cost', value: 'Covered by App Master')`
    4. `SizedBox(height: 14)`
    5. `WalletBoundaryNotice(icon: Icons.verified_user_outlined, text: 'The Builder reviews and approves this activation on their own device.')`
    6. `SizedBox(height: 16)`
    7. `Column(crossAxisAlignment: stretch)`:
       - Conditional `if (activationResponseError.isNotEmpty)`: `Text(activationResponseError, style: TextStyle(color: Colors.red))`
       - **`FilledButton.icon`**: disabled when `isCreatingActivationResponse`, icon loading `18x18` spinner / idle `Icons.draw_outlined`, label `'Create activation QR'`, action `openActivationQr()` → pushes `/app-master/activation/qr`
    8. **`OutlinedButton`** *(direct child below)*: label `'Cancel'`, action `finishActivation()` (`offAllNamed('/app-master')`)

---

### 5. `AppMasterActivationQrScreen` (`'/app-master/activation/qr'`)
- **Header (`AppMasterPage`)**:
  - Title: `'Activation QR'`
  - Subtitle: `'Let the Builder scan or import this activation.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
     1. `Center` -> `DecoratedBox(color: Colors.white, borderRadius: 20, border: BorderSide(color: border))` -> `Padding(all: 16)`:
        - `response == null ? Icon(Icons.qr_code_2, size: 190) : QrImageView(data: response.qrValue, size: 190, errorCorrectionLevel: QrErrorCorrectLevel.L)`
     2. `SizedBox(height: 16)`
     3. `Text('Builder activation package', textAlign: center, style: TextStyle(fontWeight: w800))`
     4. `SizedBox(height: 6)`
     5. `Text(response == null ? 'Activation package unavailable' : '${response.responseId} • valid until ${_expiry(response.expiresAt)}', textAlign: center)` *(local `H:mm`, hour NOT zero-padded)*
     6. `SizedBox(height: 18)`
     7. **`OutlinedButton.icon`**: disabled when `response == null`, icon `Icons.download_outlined`, label `'Save QR image'`, action shows snackbar `('Activation QR', 'Use your device screenshot action to save this QR.')`
     8. **`FilledButton`** *(no `SizedBox` gap above)*: label `'Done'`, action `finishActivation()` (`offAllNamed('/app-master')`)
  2. `SizedBox(height: 14)`
  3. `WalletBoundaryNotice(icon: Icons.info_outline, text: 'The Builder must review and approve this package on their device.')`

---

### 6. `AppMasterConfigurationScanScreen` (`'/app-master/configuration/scan'`)
- **Header (`AppBar`)**: `Scaffold(appBar: AppBar(title: const Text('Scan configuration request')))` (automatic back button, no trailing).
- **Body**: `MobileScanner(formats: [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates)` *(no overlay)*:
  - `errorBuilder`: `Center` -> `Padding(all: 32)` -> `Text(..., textAlign: center)`:
    - `permissionDenied`: `'Camera access was denied. Import a request QR image instead.'`
    - Else: `'The camera scanner is unavailable.'`
  - On invalid QR capture: silently returns. On valid QR: stops scanner, calls `acceptConfigurationRequest(value)` → `offNamed('/app-master/configuration/review')` or pops back with `configurationRotationError`.

---

### 7. `AppMasterConfigurationReviewScreen` (`'/app-master/configuration/review'`)
- **Header (`AppMasterPage`)**:
  - Title: `'Review Configuration Request'`
  - Subtitle: `'Confirm the Builder device request before creating an update.'`
  - Trailing: default `'Notifications preview'`
- **Body**:
  - **If `configurationRequestReview == null`**:
    - `WalletBoundaryNotice(icon: Icons.qr_code_2, text: 'Scan or import a valid configuration request first.')` *(no Back button)*
  - **Else (`review != null`)**:
    1. `WalletCard` -> `Column(crossAxisAlignment: start)`:
       - `WalletStatusBadge(label: 'Request verified')`
       - `SizedBox(height: 16)`
       - `WalletReviewRow(label: 'Request ID', value: review.requestId)`
       - `WalletReviewRow(label: 'Current version', value: 'v${review.currentVersion}')`
       - `WalletReviewRow(label: 'Environment', value: review.environment == ProviderEnvironment.test ? 'Test' : 'Production')`
    2. `SizedBox(height: 14)`
    3. `WalletBoundaryNotice(icon: Icons.admin_panel_settings_outlined, text: 'The SDK creates an authorized update encrypted for this Builder device only.')`
    4. `SizedBox(height: 16)`
    5. **`FilledButton.icon`**: disabled when `isCreatingConfigurationUpdate`, icon loading `18x18` spinner / idle `Icons.qr_code_2`, label `'Create update QR'`, action `createConfigurationUpdate()` → pushes `/app-master/configuration/qr`
  - **Always after**: Conditional `if (configurationRotationError.isNotEmpty)`: `Text(configurationRotationError, style: TextStyle(color: colorScheme.error))` *(no Cancel button)*

---

### 8. `AppMasterConfigurationQrScreen` (`'/app-master/configuration/qr'`)
- **Header (`AppMasterPage`)**:
  - Title: `'Configuration Update QR'`
  - Subtitle: `'Let the requesting Builder device scan this protected update.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
     1. `Center`: `update == null ? Icon(Icons.qr_code_2, size: 190) : QrImageView(data: update.qrValue, size: 190, errorCorrectionLevel: QrErrorCorrectLevel.L)`
     2. `SizedBox(height: 16)`
     3. `WalletReviewRow(label: 'Update ID', value: update?.updateId ?? 'Unavailable')`
     4. `WalletReviewRow(label: 'Request ID', value: update?.requestId ?? 'Unavailable')`
     5. `SizedBox(height: 14)`
     6. **`FilledButton`**: label `'Done'`, action `finishConfigurationUpdate()` (`offAllNamed('/app-master/advanced')`)
  2. `SizedBox(height: 14)`
  3. `WalletBoundaryNotice(icon: Icons.security_outlined, text: 'This update expires and can be applied only by the requesting device.')`

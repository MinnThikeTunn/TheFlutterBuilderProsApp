# Builder Wallet Screens: Exhaustive Slot-by-Slot Specification (19 Surfaces)

This document specifies **every** shared Wallet primitive, all **18 Builder Wallet routes**, and the SDK-owned **`RewardsRecoveryPage`** in exact top-to-bottom order. When adapting to a host design system, replace visual styling tokens/widgets via `default-design-system.md` while keeping **100% of the slot order, button hierarchy, icons, dialogs, snackbars, and literal copy**.

---

## Section A: Shared Wallet Primitives

### `FeatureHeader({required String title, required String subtitle, Widget? trailing})`
`Column(crossAxisAlignment: CrossAxisAlignment.start)`:
1. `Row`:
   - Left: Logo (`height: 58, width: 100, fit: BoxFit.contain, alignment: Alignment.centerLeft`)
   - `Spacer()`
   - Right: `trailing ?? IconButton.filledTonal(onPressed: () {}, tooltip: 'Notifications preview', icon: const Icon(Icons.notifications_none_rounded))`
     *(Every `WalletPage` that omits `trailing` renders this default no-op `'Notifications preview'` button.)*
2. `SizedBox(height: 20)`
3. `Text(title, style: headlineMedium)`
4. `SizedBox(height: 5)`
5. `Text(subtitle, style: bodyMedium)`
6. `SizedBox(height: 12)`
7. Accent bar (`32%` width, height `3`, pill radius `99`, 76% orange / 24% violet — or host accent divider).

### `WalletPage({required String title, required String subtitle, required List<Widget> children, Widget? trailing})`
- `Scaffold` (no `AppBar`, no `bottomNavigationBar`, no `Drawer` — back navigation uses system back or explicit in-body buttons)
- `SafeArea` -> `ListView(padding: EdgeInsets.fromLTRB(20, 18, 20, 32), children: [FeatureHeader(title, subtitle, trailing), SizedBox(height: 24), ...children])`

### `WalletCard({required Widget child})`
- `Card` -> `Padding(padding: EdgeInsets.all(18), child: child)`

### `WalletStatusBadge({required String label, bool pending = false})`
- Pill (`borderRadius: 999`, `padding: horizontal 12, vertical 7`, `fontWeight: FontWeight.w700`):
  - `pending == false`: soft violet bg / violet text
  - `pending == true`: soft orange bg / dark orange text

### `WalletStepIndicator({required int current, required int total, required String label})`
- `Row`: `[Expanded(child: LinearProgressIndicator(value: current / total, minHeight: 8, borderRadius: BorderRadius.circular(99))), SizedBox(width: 12), Text('$label • $current of $total')]`

### `WalletBoundaryNotice({required IconData icon, required String text})`
- `WalletCard` -> `Row(crossAxisAlignment: CrossAxisAlignment.start)`: `[Icon(icon, color: violet), SizedBox(width: 12), Expanded(child: Text(text))]`

### `WalletPreviewNotice()`
- `WalletCard` -> `Row(crossAxisAlignment: CrossAxisAlignment.start)`: `[Icon(Icons.science_outlined), SizedBox(width: 12), Expanded(child: Text('Every send requires device authentication.'))]`

### `WalletActionCard({required IconData icon, required String label, required VoidCallback onTap})`
- `Card(clipBehavior: Clip.antiAlias)` -> `InkWell(onTap: onTap)` -> `Padding(padding: EdgeInsets.symmetric(vertical: 24))` -> `Column`:
  1. `Icon(icon, size: 34, color: violet)`
  2. `SizedBox(height: 10)`
  3. `Text(label, style: titleMedium)`

### `WalletReviewRow({required String label, required String value})`
- `Padding(padding: EdgeInsets.only(bottom: 16))` -> `Column(crossAxisAlignment: CrossAxisAlignment.start)`:
  1. `Text(label, style: labelLarge)`
  2. `SizedBox(height: 4)`
  3. `Text(value, style: bodyLarge)`

### `BuilderIdentityCard`
- Two constructors: `.editable({nameController, phoneController, errorText = '', enabled = true})` and `.summary({name, phone, status})`.
- `Card` -> `Padding(all: 18)` -> `Column(crossAxisAlignment: CrossAxisAlignment.stretch)`:
  1. `Row`:
     - `CircleAvatar(radius: 26, backgroundColor: violetSoft, child: Icon(Icons.person_outline, color: violet))`
     - `SizedBox(width: 12)`
     - `Expanded(Column(crossAxisAlignment: start))`:
       - `Text('Builder details', style: titleMedium)`
       - `SizedBox(height: 3)`
       - `Text(editable ? 'Used for your Rewards activation request.' : 'Included in this activation request.')`
     - Conditional `if (status != null)`: `Chip(label: Text(status!), visualDensity: VisualDensity.compact)`
  2. `SizedBox(height: 18)`
  3. **If `editable`**:
     - `TextField(controller: nameController, enabled: enabled, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: 'Builder name', prefixIcon: Icon(Icons.badge_outlined)))`
     - `SizedBox(height: 12)`
     - `TextField(controller: phoneController, enabled: enabled, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: 'Phone number with country code', hintText: '+95 ...', prefixIcon: Icon(Icons.phone_outlined)))`
     - Conditional `if (errorText.isNotEmpty)`: `SizedBox(height: 10)` + `Text(errorText, style: TextStyle(color: primaryDark, fontWeight: FontWeight.w600))`
  4. **Else (`summary`)**:
     - `ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.badge_outlined), title: Text(name ?? ''), subtitle: Text('Builder name'))`
     - `ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.phone_outlined), title: Text(phone ?? ''), subtitle: Text('Phone number'))`

---

## Section B: All 18 Builder Wallet Screens

### 1. `WalletNotActivatedScreen` (`'/wallet'`) — Initial Route
- **Header (`WalletPage`)**:
  - Title: `'Rewards'`
  - Subtitle: `'Activate Builder Rewards on this device.'`
  - Trailing: `IconButton.filledTonal(icon: Icons.hub_outlined, tooltip: 'Open App Master', onPressed: openAppMaster)`
- **Body (top to bottom)**:
  1. `BuilderIdentityCard.editable(nameController, phoneController, errorText: activationError, enabled: !isPreparingActivation)`
  2. `SizedBox(height: 16)`
  3. `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
     - `Icon(Icons.account_balance_wallet_outlined, size: 54, color: violet)`
     - `SizedBox(height: 16)`
     - `Text('Rewards is not activated', textAlign: center, style: titleLarge)`
     - `SizedBox(height: 8)`
     - `Text('Activate Rewards on this device to view your balance, receive Rewards, and send Rewards.', textAlign: center)`
     - `SizedBox(height: 20)`
     - **`FilledButton.icon`** (Primary):
       - Disabled when `isPreparingActivation`
       - Icon: loading `18x18 CircularProgressIndicator(strokeWidth: 2)` / idle `Icons.arrow_forward`
       - Label: loading `'Preparing your activation request…'` / idle `'Start activation'`
       - Action: `startActivation()` -> pushes `/wallet/activation`
  4. `SizedBox(height: 16)`
  5. **`OutlinedButton.icon`** (Secondary):
     - Icon: `Icons.restore`
     - Label: `'Restore Rewards from backup'`
     - Action: `openRewardsRecovery()` -> pushes `RewardsRecoveryPage`
  6. `WalletPreviewNotice()` *(no `SizedBox` gap between button and notice)*

---

### 2. `WalletActivationRequestScreen` (`'/wallet/activation'`)
- **Header (`WalletPage`)**:
  - Title: `'Activation Request'`
  - Subtitle: `'Let an App Master scan your activation request.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletStepIndicator(current: 1, total: 3, label: 'Request')`
  2. `SizedBox(height: 16)`
  3. `BuilderIdentityCard.summary(name: builderName, phone: phoneNumber, status: 'Waiting for activation')`
  4. `SizedBox(height: 16)`
  5. **If `activationRequest == null`**: `WalletCard(child: Center(child: CircularProgressIndicator()))`
  6. **Else (`request != null`)**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
     1. `Semantics(label: 'Activation request QR', image: true, child: Center(child: QrImageView(data: request.qrValue, size: 190, semanticsLabel: 'Activation request QR')))`
     2. `SizedBox(height: 12)`
     3. `Text('Your activation request', textAlign: center, style: TextStyle(fontWeight: FontWeight.w700))`
     4. `SizedBox(height: 6)`
     5. `SelectableText(request.requestId, textAlign: center)`
     6. `SizedBox(height: 4)`
     7. `Text('Expires at ${_formatTime(request.expiresAt)}', textAlign: center)` *(local `HH:mm`, zero-padded)*
     8. `SizedBox(height: 16)`
     9. **`OutlinedButton.icon`**: icon `Icons.copy_outlined`, label `'Copy activation request'`, action copies `request.qrValue` + snackbar `('Copied', 'Activation request copied.')`
     10. **`FilledButton.icon`**: icon `Icons.qr_code_scanner`, label `'Scan activation QR'`, action clears `activationResponseError` & pushes `/wallet/activation/scan`
     11. **`TextButton.icon`**: icon `Icons.image_outlined`, label `'Import QR image'`, action `importActivationResponse()`
     12. Conditional `if (activationResponseError.isNotEmpty)`: `Text(activationResponseError, textAlign: center)`
     13. `SizedBox(height: 8)`
     14. **`OutlinedButton.icon`**:
         - Disabled when `isCancellingActivation`
         - Icon: loading `18x18 CircularProgressIndicator(strokeWidth: 2)` / idle `Icons.close`
         - Label: loading `'Cancelling…'` / idle `'Cancel activation'`
         - Action opens `AlertDialog`:
           - Title: `'Cancel activation?'`
           - Content: `'This request will stop working. You can start again with a new request.'`
           - Actions: `TextButton('Keep request')` -> `pop(false)`, `FilledButton('Cancel activation')` -> `pop(true)` -> calls `cancelActivation()` -> `offAllNamed('/wallet')`
     15. Conditional `if (activationCancellationError.isNotEmpty)`: `Padding(top: 8)` -> `Text(activationCancellationError, textAlign: center, style: TextStyle(color: colorScheme.error))`
  7. `SizedBox(height: 16)`
  8. `WalletBoundaryNotice(icon: Icons.security_outlined, text: 'Your private activation details stay protected on this device.')`
  9. `SizedBox(height: 8)`
  10. `WalletBoundaryNotice(icon: Icons.science_outlined, text: 'QR scanning and image import are previews and do not activate Rewards yet.')`

---

### 3. `WalletActivationScanScreen` (`'/wallet/activation/scan'`)
- **Header (`AppBar`)**: `Scaffold(appBar: AppBar(title: const Text('Scan activation QR')))` (automatic back button, no trailing).
- **Body**: `MobileScanner(formats: [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates)`:
  - `errorBuilder`: `Center` -> `Padding(all: 32)` -> `Text(..., textAlign: center)`:
    - `permissionDenied`: `'Camera access was denied. Import a QR image instead.'`
    - Else: `'The camera scanner is unavailable.'`
  - On first valid QR: stops scanner, calls `inspectActivationResponse(value)` → on success `offNamed('/wallet/activation/review')`; on `WalletSdkException` sets `activationResponseError` and pops back.

---

### 4. `WalletActivationReviewScreen` (`'/wallet/activation/review'`)
- **Header (`WalletPage`)**:
  - Title: `'Review Activation'`
  - Subtitle: `'Confirm the Rewards setup prepared for you.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletStepIndicator(current: 2, total: 3, label: 'Review')`
  2. `SizedBox(height: 16)`
  3. **If `activationReview == null`**:
     - `WalletBoundaryNotice(icon: Icons.qr_code_2, text: 'Scan or import a verified activation QR first.')`
  4. **Else (`review != null`)**:
     - `WalletCard` -> `Column(crossAxisAlignment: start)`:
       - `WalletStatusBadge(label: 'Activation verified')`
       - `SizedBox(height: 18)`
       - `WalletReviewRow(label: 'Activation ID', value: review.responseId)`
       - `WalletReviewRow(label: 'Prepared by', value: review.preparedBy)`
       - For each `step` in `review.setupSteps`: `WalletReviewRow(label: 'Setup', value: step)`
     - `SizedBox(height: 16)`
     - `WalletBoundaryNotice(icon: Icons.verified_user_outlined, text: 'This activation only sets up Rewards access and starting Rewards.')`
     - `SizedBox(height: 16)`
     - **If `activationOutcome == null`**:
       - **`FilledButton.icon`**: disabled when `isApprovingActivation`, icon loading `18x18` spinner / idle `Icons.fingerprint`, label `'Approve and activate'`, action `approveActivation()` → `offAllNamed('/wallet/overview')` if active.
     - **Else**:
       - `WalletBoundaryNotice(icon: Icons.schedule_outlined, text: activationOutcome.message)`
     - Conditional `if (activationResponseError.isNotEmpty)`: `Text(activationResponseError)`
  5. **`OutlinedButton`**: label `'Choose another QR image'`, action `importActivationResponse()`

---

### 5. `WalletOverviewScreen` (`'/wallet/overview'`)
- **Header (`WalletPage`)**:
  - Title: `'Rewards'`
  - Subtitle: `'Your Builder Rewards.'`
  - Trailing: `IconButton.filledTonal(icon: Icons.lock_outline, tooltip: 'Lock protected Rewards actions', onPressed: openLocked)`
- **Mount Lifecycle**: Post-frame callback calls `refreshRewardsBalance()`.
- **Body (top to bottom)**:
  1. `_RewardsBalanceCard` (`WalletCard`) -> `Column(crossAxisAlignment: start)`:
     - `Row`: `[Text('Available balance'), Spacer(), IconButton(tooltip: 'Refresh Rewards balance', icon: Icons.refresh, onPressed: loading ? null : refreshRewardsBalance)]`
     - Conditional `if (loading)`: `LinearProgressIndicator()`
     - `SizedBox(height: 8)`
     - **If `balance != null`**:
       - `Text('${balance.available} ${balance.assetCode}', style: headlineMedium)`
       - `Text('Total Rewards: ${balance.total} ${balance.assetCode}')`
       - `Text('Last checked: ${balance.observedAt.toLocal()}')`
       - Conditional `if (isBalanceStale)`: `Text('Previously checked balance — refresh unavailable.')`
     - **Else if `!loading`**:
       - `Text('Balance unavailable')`
     - Conditional `if (balanceError.isNotEmpty)`: `Text(balanceError)`
  2. `SizedBox(height: 18)`
  3. `Row` (equal-width `Expanded` `WalletActionCard`s, `SizedBox(width: 12)` between):
     - Left: `WalletActionCard(icon: Icons.qr_code_2, label: 'Receive', onTap: openReceive)`
     - Right: `WalletActionCard(icon: Icons.send_outlined, label: 'Send', onTap: openSend)`
  4. `SizedBox(height: 12)`
  5. `WalletCard` -> `Column` of 5 menu items:
     1. `ListTile(contentPadding: zero, leading: Icon(Icons.history), title: Text('Rewards history'), subtitle: Text('Review confirmed Rewards payments'), trailing: Icon(Icons.chevron_right), onTap: openHistory)`
     2. `Divider()`
     3. `ListTile(leading: Icon(Icons.receipt_long_outlined), title: Text('Latest transfer status'), subtitle: Text('Restore or verify a saved transfer'), trailing: Icon(Icons.chevron_right), onTap: openTransferStatus)` *(no `contentPadding: zero`, no `Divider` below)*
     4. `ListTile(contentPadding: zero, leading: Icon(Icons.system_update_alt), title: Text('Update Rewards service'), subtitle: Text(configurationError.isEmpty ? 'Request protected settings from App Master' : configurationError), trailing: isCreatingConfigurationRequest ? 20x20 CircularProgressIndicator(strokeWidth: 2) : Icon(Icons.chevron_right), onTap: isCreatingConfigurationRequest ? null : openConfigurationRequest)`
     5. `Divider()`
     6. `ListTile(contentPadding: zero, leading: Icon(Icons.phonelink_erase_outlined), title: Text('Remove Rewards access'), subtitle: Text('Preview removal from this device'), trailing: Icon(Icons.chevron_right), onTap: openRemoveWallet)`
     7. `ListTile(leading: Icon(Icons.backup_outlined), title: Text('Back up or restore Rewards'), subtitle: Text('Save a backup or remove credentials from this device'), onTap: openRewardsRecovery)` *(no `contentPadding: zero`, no trailing chevron, no `Divider` above)*
  6. `SizedBox(height: 16)`
  7. **`OutlinedButton.icon`**: icon `Icons.hub_outlined`, label `'Open App Master'`, action `openAppMaster()` (`offAllNamed('/app-master')`)
  8. `SizedBox(height: 12)`
  9. `WalletPreviewNotice()`

---

### 6. `WalletReceiveScreen` (`'/wallet/receive'`)
- **Header (`WalletPage`)**:
  - Title: `'Receive Rewards'`
  - Subtitle: `'Share your public Rewards account.'`
  - Trailing: default `'Notifications preview'`
- **Body**: Single `WalletCard`:
  - **If `isLoadingReceive`**: `Center(child: CircularProgressIndicator())`
  - **Else if `receiveIdentity == null`**:
    - `Column`: `[Text(receiveError.isEmpty ? 'Load your Rewards receiving details.' : receiveError), SizedBox(height: 12), FilledButton('Load receiving details', onPressed: loadReceiveIdentity)]`
  - **Else (`identity != null`)**: `Column(crossAxisAlignment: stretch)`:
    1. `Center(child: QrImageView(data: identity.qrValue, size: 196))`
    2. `SizedBox(height: 18)`
    3. `Text('Public Rewards account', textAlign: center)`
    4. `SizedBox(height: 6)`
    5. `SelectableText(identity.publicAccount, textAlign: center)`
    6. `SizedBox(height: 18)`
    7. **`OutlinedButton.icon`**: icon `Icons.copy_outlined`, label `'Copy Rewards account'`, action copies `identity.publicAccount` + snackbar `('Copied', 'Public Rewards account copied.')`
    8. **`FilledButton`**: label `'Done'`, action `back()`

---

### 7. `WalletSendScanScreen` (`'/wallet/send/scan'`)
- **Header (`WalletPage`)**:
  - Title: `'Scan Recipient'`
  - Subtitle: `'Check a public account for your Rewards asset.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)` (`busy = isInspectingRecipient || isImportingRecipient`):
  1. **If inline `_scanner != null`**:
     - `SizedBox(height: 250, child: MobileScanner(..., errorBuilder: Center(child: Text('Camera unavailable. Use gallery or enter the address.'))))`
     - **`OutlinedButton`**: disabled when `busy`, label `'Close camera'`, action closes/disposes inline scanner
  2. **Else (`_scanner == null`)**:
     - **`OutlinedButton.icon`**: disabled when `busy`, icon `Icons.qr_code_scanner`, label `'Scan receiving QR'`, action opens inline scanner
  3. **`OutlinedButton.icon`**: disabled when `busy || _scanner != null`, icon `Icons.image_outlined`, label `'Import QR image'`, action `importRecipientQr()`
  4. `TextField(controller: recipientController, enabled: !busy && _scanner == null, onChanged: (_) => clearRecipientObservation(), autocorrect: false, enableSuggestions: false, decoration: InputDecoration(labelText: 'Public receiving account', hintText: 'G…'))`
  5. `SizedBox(height: 12)`
  6. **`FilledButton`**: disabled when `busy || _scanner != null`, label `busy ? 'Checking recipient…' : 'Check recipient'`, action `inspectRewardsRecipient(recipientController.text)`
  7. Conditional `if (recipientError.isNotEmpty)`: `Padding(top: 12)` -> `Text(recipientError)`
  8. **If `rewardsRecipient != null`**:
     - `SizedBox(height: 16)`
     - `Text('Receiving account checked')`
     - `SelectableText(recipient.publicAccount)`
     - `Text('Can receive up to ${recipient.receivingCapacity} ${recipient.assetCode}')`
     - `Text('Network: ${recipient.environment.name}')`
     - `SizedBox(height: 12)`
     - `Text('Recipient and funds will be checked again when preparing the transfer.')`
     - **`FilledButton`**: disabled when `busy`, label `'Enter amount'`, action `openRewardsAmount()` → pushes `/wallet/send/amount`

---

### 8. `WalletSendAmountScreen` (`'/wallet/send/amount'`)
- **Header (`WalletPage`)**:
  - Title: `'Send Rewards'`
  - Subtitle: `'Enter an amount to prepare a transfer review.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)` (`busy = isPreparingTransfer`):
  1. **If `rewardsRecipient == null`**: `Text('Check a receiving account first.')`
  2. **Else**:
     - `Text('Receiving account')`
     - `SelectableText(recipient.publicAccount)`
     - `TextField(controller: amountController, enabled: !busy, keyboardType: TextInputType.numberWithOptions(decimal: true), onChanged: (_) => transferReview = null, decoration: InputDecoration(labelText: 'Rewards amount', suffixText: recipient.assetCode))`
     - `SizedBox(height: 12)`
     - `Text('Available Rewards, receiving capacity, and native fee funds will be checked before review.')`
  3. Conditional `if (transferError.isNotEmpty)`: `Text(transferError)`
  4. `SizedBox(height: 18)`
  5. **`FilledButton`**: disabled when `busy || recipient == null`, label `busy ? 'Preparing transfer…' : 'Prepare transfer review'`, action `prepareRewardsTransfer()` → pushes `/wallet/send/review`

---

### 9. `WalletSendReviewScreen` (`'/wallet/send/review'`)
- **Navigation Guard**: `PopScope(canPop: !isSendingTransfer, onPopInvokedWithResult: (didPop, _) { if (didPop) cancelTransferAuthorization(); })`
- **Header (`WalletPage`)**:
  - Title: `'Review Send'`
  - Subtitle: `'Prepared transfer details. No payment has been sent.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
  1. **If `transferReview == null`**: `Text('Prepare a transfer before reviewing it.')`
  2. **Else (`review != null`)**:
     - `WalletReviewRow(label: 'Recipient', value: review.publicAccount)`
     - `WalletReviewRow(label: 'Amount', value: '${review.amount} ${review.assetCode}')`
     - `WalletReviewRow(label: 'Asset issuer', value: review.assetIssuer)`
     - `WalletReviewRow(label: 'Network', value: review.environment.name)`
     - `WalletReviewRow(label: 'Maximum native fee', value: '${review.maximumFee} XLM')`
     - `WalletReviewRow(label: 'Review expires', value: review.expiresAt.toLocal().toString())`
     - `Text('Confirming invokes device authentication and sends this exact transfer once on testnet.')`
     - **`FilledButton`**: disabled when `isSendingTransfer`, label `isSendingTransfer ? 'Authorizing and checking transfer…' : 'Confirm and send'`, action `approveRewardsTransfer()` → `offNamed('/wallet/send/outcome')`
  3. Conditional `if (authorizationMessage.isNotEmpty)`: `Text(authorizationMessage)`
  4. Conditional `if (transferError.isNotEmpty)`: `Text(transferError)`
  5. **`OutlinedButton`**: disabled when `isSendingTransfer`, label `'Go back'`, action `back()` (triggers `PopScope` -> `cancelTransferAuthorization()`)

---

### 10. `WalletSendOutcomeScreen` (`'/wallet/send/outcome'`)
- **Header (`WalletPage`)**:
  - Title: `'Transfer Status'`
  - Subtitle: `'Saved evidence and ledger verification.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
  1. **If `transferOutcome == null`**: `Text('No saved transfer is available.')`
  2. **Else (`outcome != null`)**:
     - Headline (`titleLarge`) switched by `outcome.state`:
       - `confirmed`: `'Rewards sent — ledger confirmed'`
       - `failed`: `outcome.resolution == null ? 'Transfer failed on the ledger' : 'Transfer resolved without payment'`
       - `cancelled`: `outcome.resolution == null ? 'Transfer cancelled before submission' : 'Transfer expired without payment'`
       - `uncertain`: `'Transfer outcome is being verified'`
     - `Text('${outcome.amount} ${outcome.assetCode}')`
     - `Text('Receiving account')`
     - `SelectableText(outcome.publicAccount)`
     - `Text('Transaction hash')`
     - `SelectableText(outcome.transactionHash)`
     - Conditional `if (outcome.resolution != null)`: `Text(outcome.resolution!)`
     - Conditional `if (outcome.state == RewardsTransferState.uncertain)`: `Text('Do not send again. A missing transaction or network error does not establish failure.')`
  3. Conditional `if (transferStatusError.isNotEmpty)`: `Text(transferStatusError)`
  4. `SizedBox(height: 16)`
  5. **`OutlinedButton`**: disabled when `isCheckingTransfer`, label `isCheckingTransfer ? 'Checking ledger…' : 'Check saved transfer'`, action `checkRewardsTransfer(reconcile: true)`
  6. **If `outcome?.state == RewardsTransferState.uncertain`** (`_PendingResolution` `Column`):
     1. **`OutlinedButton`**: disabled when `isCheckingTransfer`, label `'Resolve expired transfer'`, action `resolvePendingTransfer()`
     2. `TextField(maxLength: 64, autocorrect: false, decoration: InputDecoration(labelText: 'Conflicting transaction reference (optional)', helperText: 'Use only a reference supplied by support. The SDK verifies it.'))`
     3. **`OutlinedButton`**: disabled when `isCheckingTransfer`, label `'Verify support reference'`, action `resolvePendingTransfer(competingHash: referenceText)`
  7. **`FilledButton`**: label `'Return to Rewards'`, action `openWalletOverview()` (`offAllNamed('/wallet/overview')`)

---

### 11. `WalletHistoryScreen` (`'/wallet/history'`)
- **Header (`WalletPage`)**:
  - Title: `'Rewards History'`
  - Subtitle: `'Confirmed Rewards payments.'`
  - Trailing: default `'Notifications preview'`
- **Mount Lifecycle**: Post-frame callback calls `loadRewardsHistory()`.
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
  1. `Align(alignment: Alignment.centerRight, child: IconButton(tooltip: 'Refresh Rewards history', icon: Icons.refresh, onPressed: loading ? null : () => loadRewardsHistory()))`
  2. Conditional `if (loading)`: `LinearProgressIndicator()`
  3. Conditional `if (historyError.isNotEmpty)`:
     - `Text(historyError)`
     - **`OutlinedButton`**: disabled when `loading`, label `'Retry history'`, action `loadRewardsHistory()`
  4. Conditional `if (isHistoryStale)`: `Text('Previously loaded history — refresh unavailable.')`
  5. Conditional `if (historyPage != null)`: `Text('Last checked: ${page.observedAt.toLocal()}')`
  6. Conditional `if (!loading && historyPage != null && historyItems.isEmpty)`: `Text('No Rewards payments on the pages checked.')`
  7. For each `item` in `historyItems`:
     - `Divider()`
     - `ListTile(contentPadding: EdgeInsets.zero)`:
       - `leading`: `Icon(item.direction == sent ? Icons.arrow_upward : Icons.arrow_downward)`
       - `title`: `item.direction == self ? 'Self payment' : (received ? 'Received Rewards' : 'Sent Rewards')`
       - `subtitle`: `'${item.counterparty}\n${item.createdAt.toLocal()}'`
       - `trailing`: `'${item.amount} ${page?.assetCode ?? ''}'`
  8. Conditional `if (historyPage?.nextCursor != null)`:
     - **`OutlinedButton`**: disabled when `loading`, label `'Load more history'`, action `loadRewardsHistory(more: true)`

---

### 12. `WalletConfigurationRequestScreen` (`'/wallet/settings/configuration'`)
- **Header (`WalletPage`)**:
  - Title: `'Update Rewards Service'`
  - Subtitle: `'Let App Master prepare a protected service update.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletStepIndicator(current: 1, total: 3, label: 'Request')`
  2. `SizedBox(height: 16)`
  3. `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
     - `Center`: `request == null ? Icon(Icons.qr_code_2, size: 190) : QrImageView(data: request.qrValue, size: 190, errorCorrectionLevel: QrErrorCorrectLevel.L)`
     - `SizedBox(height: 16)`
     - `WalletReviewRow(label: 'Request ID', value: request?.requestId ?? 'Unavailable')`
     - `WalletReviewRow(label: 'Valid until', value: request == null ? 'Unavailable' : _formatDate(request.expiresAt))` *(local `YYYY-MM-DD HH:mm`)*
  4. `SizedBox(height: 14)`
  5. `WalletBoundaryNotice(icon: Icons.security_outlined, text: 'This request identifies this device without revealing service credentials.')`
  6. `SizedBox(height: 16)`
  7. **`FilledButton.icon`**: disabled when `request == null`, icon `Icons.qr_code_scanner`, label `'Scan update QR'`, action `openConfigurationScanner()` → pushes `/wallet/settings/configuration/scan`
  8. **`OutlinedButton.icon`**: disabled when `request == null`, icon `Icons.image_outlined`, label `'Import update QR image'`, action `importConfigurationUpdate()`
  9. Conditional `if (configurationError.isNotEmpty)`: `Text(configurationError, style: TextStyle(color: colorScheme.error))`

---

### 13. `WalletConfigurationScanScreen` (`'/wallet/settings/configuration/scan'`)
- **Header (`AppBar`)**: `Scaffold(appBar: AppBar(title: const Text('Scan configuration update')))` (automatic back button, no trailing).
- **Body**: `MobileScanner(formats: [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates)`:
  - `errorBuilder`: `Center` -> `Padding(all: 32)` -> `Text(..., textAlign: center)`:
    - `permissionDenied`: `'Camera access was denied. Import an update QR image instead.'`
    - Else: `'The camera scanner is unavailable.'`
  - On valid QR: stops scanner, calls `inspectConfigurationUpdate(value)` → `offNamed('/wallet/settings/configuration/review')` or pops back with `configurationError`.

---

### 14. `WalletConfigurationReviewScreen` (`'/wallet/settings/configuration/review'`)
- **Header (`WalletPage`)**:
  - Title: `'Review Service Update'`
  - Subtitle: `'Confirm the verified service details before applying them.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletStepIndicator(current: 2, total: 3, label: 'Review')`
  2. `SizedBox(height: 16)`
  3. **If `configurationReview == null`**:
     - `WalletBoundaryNotice(icon: Icons.qr_code_2, text: 'Scan or import a verified configuration update first.')`
  4. **Else (`review != null`)**:
     - `WalletCard` -> `Column(crossAxisAlignment: start)`:
       - `WalletStatusBadge(label: 'Update verified')`
       - `SizedBox(height: 16)`
       - `WalletReviewRow(label: 'Update ID', value: review.updateId)`
       - `WalletReviewRow(label: 'Environment', value: review.environment == ProviderEnvironment.test ? 'Test' : 'Production')`
       - `WalletReviewRow(label: 'Configuration version', value: 'v${review.version}')`
       - `WalletReviewRow(label: 'Service host', value: review.endpointHost)`
     - `SizedBox(height: 14)`
     - `WalletBoundaryNotice(icon: Icons.health_and_safety_outlined, text: 'The current service settings remain active unless this update passes its health check.')`
     - `SizedBox(height: 16)`
     - **`FilledButton.icon`**: disabled when `isApplyingConfigurationUpdate`, icon loading `18x18` spinner / idle `Icons.system_update_alt`, label `'Apply service update'`, action `applyConfigurationUpdate()` → `offNamed('/wallet/settings/configuration/outcome')`
  5. Conditional `if (configurationError.isNotEmpty)`: `Text(configurationError, style: TextStyle(color: colorScheme.error))`

---

### 15. `WalletConfigurationOutcomeScreen` (`'/wallet/settings/configuration/outcome'`)
- **Header (`WalletPage`)**:
  - Title: `'Service Updated'`
  - Subtitle: `'Your Rewards service settings are ready.'`
  - Trailing: default `'Notifications preview'`
- **Body (top to bottom)**:
  1. `WalletStepIndicator(current: 3, total: 3, label: 'Complete')`
  2. `SizedBox(height: 16)`
  3. `WalletCard` -> `Column(crossAxisAlignment: start)`:
     - `WalletStatusBadge(label: 'Configuration ready')`
     - `SizedBox(height: 16)`
     - `WalletReviewRow(label: 'Version', value: status?.version == null ? 'Unavailable' : 'v${status!.version}')`
     - `WalletReviewRow(label: 'Environment', value: status?.environment == ProviderEnvironment.test ? 'Test' : 'Production')`
     - `WalletReviewRow(label: 'Service host', value: status?.endpointHost ?? 'Protected service')`
  4. `SizedBox(height: 16)`
  5. **`FilledButton`**: label `'Return to Rewards'`, action `finishConfigurationUpdate()` (`offAllNamed('/wallet/overview')`)

---

### 16. `WalletLockedScreen` (`'/wallet/locked'`)
- `removed = accessState == RewardsAccessState.removed`
- **Header (`WalletPage`)**:
  - Title: `removed ? 'Rewards Access Disabled' : 'Rewards Locked'`
  - Subtitle: `'Device authentication protects local access.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
  1. `Icon(Icons.lock_outline, size: 58)`
  2. `SizedBox(height: 16)`
  3. `Text(removed ? 'Access is disabled on this device' : 'Protected actions are locked', textAlign: center, style: titleLarge)`
  4. `SizedBox(height: 8)`
  5. `Text(removed ? 'Your account and Rewards are unchanged. If access was only disabled, authenticate to return. If credentials were removed, restore your saved backup.' : 'Locking cancels prepared transfers and approvals. Public balance and receiving details remain available. Every send still requires its own authentication.', textAlign: center)`
  6. Conditional `if (accessError.isNotEmpty)`: `Text(accessError)`
  7. `SizedBox(height: 20)`
  8. **`FilledButton.icon`**: disabled when `isChangingAccess`, icon `Icons.lock_open_outlined`, label `isChangingAccess ? 'Authenticating…' : (removed ? 'Restore Rewards access' : 'Unlock Rewards')`, action `unlockRewards()`
  9. **`OutlinedButton`**: disabled when `isChangingAccess`, label `'Restore from backup'`, action `openRewardsRecovery()`

---

### 17. `WalletAuthenticationScreen` (`'/wallet/authentication'`) — Legacy Route
- **Header (`WalletPage`)**:
  - Title: `'Unlock Rewards'`
  - Subtitle: `'Authenticate with your device.'`
  - Trailing: default `'Notifications preview'`
- **Body** *(NO `WalletCard`, direct children in `ListView`)*:
  1. `Text('Use device authentication to unlock local access. Sending and removal require separate confirmation.')`
  2. Conditional `if (accessError.isNotEmpty)`: `Text(accessError)`
  3. **`FilledButton.icon`**: disabled when `isChangingAccess`, icon `Icons.fingerprint`, label `'Authenticate'`, action `unlockRewards()`
  4. **`TextButton`**: disabled when `isChangingAccess`, label `'Cancel'`, action `back()`

---

### 18. `WalletRemoveScreen` (`'/wallet/remove'`)
- **Navigation Guard**: `PopScope(canPop: !isChangingAccess)`
- **Header (`WalletPage`)**:
  - Title: `'Remove Rewards Access'`
  - Subtitle: `'Disable local access with device authentication.'`
  - Trailing: default `'Notifications preview'`
- **Body**: `WalletCard` -> `Column(crossAxisAlignment: stretch)`:
  1. `Icon(Icons.warning_amber_rounded, size: 58)`
  2. `SizedBox(height: 14)`
  3. `Text('Disable Rewards access on this device?', textAlign: center, style: titleLarge)`
  4. `SizedBox(height: 10)`
  5. `Text('This blocks local Rewards reads and sending after restart. It does not close your account or move your Rewards. Protected signing material and transaction evidence remain on this device so access can be restored using device authentication. Pending transfers must be resolved first.', textAlign: center)`
  6. Conditional `if (accessError.isNotEmpty)`: `Text(accessError)`
  7. `SizedBox(height: 20)`
  8. **`FilledButton.icon`**: disabled when `isChangingAccess`, icon `Icons.phonelink_erase_outlined`, label `isChangingAccess ? 'Disabling access…' : 'Authenticate and disable access'`, action `removeRewardsAccess()`
  9. **`OutlinedButton`**: disabled when `isChangingAccess`, label `'Keep Rewards access'`, action `back()`

---

## Section C: Surface 19 — SDK-Owned `RewardsRecoveryPage`

**Integration Rule**: **DO NOT** re-implement this screen inside host controllers or views. Import `RewardsRecoveryPage` directly from `package:rewards_sdk/rewards_recovery_page.dart` and push it (`Navigator.push` / `Get.to`). It automatically inherits the host `ThemeData` and keeps passwords and encrypted backups out of host feature state.

For parity verification, `RewardsRecoveryPage` contains:
- `PopScope(canPop: !_busy)` and `WidgetsBindingObserver` (clears `_password`, `_repeat`, `_input`, `_backup`, `_saved`, `_removeConfirmed` on `paused`/`hidden`/`detached`).
- `AppBar(title: const Text('Rewards backup and recovery'))`
- `ListView(padding: EdgeInsets.all(20))`:
  1. Intro text: `'Keep your backup and its password somewhere safe outside this device. Both are needed to restore your points. App Master cannot recover them for you.'`
  2. `TextField` (`obscureText: true`): `labelText: 'Backup password'`, `helperText: 'At least 12 characters. Keep it with your recovery records.'`
  3. `TextField` (`obscureText: true`): `labelText: 'Repeat password when creating a backup'`
  4. **`FilledButton`**: `'Back up Rewards'` (validates length >= 12 and match; calls `sdk.createRewardsBackup(password)`)
  5. Conditional when `_backup != null`: `'Your encrypted backup'`, `Text(_backup!)`, **`OutlinedButton.icon`** (`Icons.copy`, `'Copy encrypted backup'`)
  6. `TextField` (`minLines: 3, maxLines: 6, maxLength: 24000`): `labelText: 'Paste your saved encrypted backup'`, `hintText: 'BRB1.…'`
  7. `CheckboxListTile`: `'I saved the backup and password outside this device'`
  8. **`OutlinedButton`** (requires `_saved`): `'Verify saved backup'` -> `sdk.confirmRewardsBackup(...)`
  9. **`OutlinedButton`**: `'Restore Rewards'` -> `sdk.restoreRewardsBackup(...)` + `onChanged()`
  10. `Divider(height: 32)`
  11. Removal warning text: `'Remove from this device deletes its signing key. It does not delete your account or points. You will need your verified backup to return. Pending transfers must be resolved first.'`
  12. `CheckboxListTile`: `'I understand and want to remove credentials from this device'`
  13. **`OutlinedButton`** (requires `_removeConfirmed`): `'Remove from this device'` -> `sdk.eraseRewardsFromDevice()` + `onChanged()`
  14. Conditional `if (_busy)`: `LinearProgressIndicator()`
  15. Conditional `if (_message.isNotEmpty)`: `Padding(top: 12)` -> `Text(_message)`

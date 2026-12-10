# Copy, Date Formatting, Dialogs & Error Placement Guide

This reference catalogs **every** date/time format, dialog, snackbar, client-side validation message, controller fallback error string, and error placement rule across the Builder Wallet and App Master flows.

---

## 1. Date & Time Formatting Rules

| Screen / Widget | Format | Example |
|---|---|---|
| `WalletActivationRequestScreen` (`Expires at ...`) | Local `HH:mm` (hour zero-padded) | `Expires at 09:05` |
| `AppMasterActivationReviewScreen` (`Valid until`) & `AppMasterActivationQrScreen` (`valid until`) | Local `H:mm` (hour NOT zero-padded) | `9:05` |
| `WalletConfigurationRequestScreen` (`Valid until`) & `AppMasterAdvancedScreen` (`Last service check`) | Local `YYYY-MM-DD HH:mm` (all zero-padded; `Not checked` if null) | `2026-10-03 09:05` |
| `WalletOverviewScreen`, `WalletHistoryScreen`, `WalletSendReviewScreen`, `BuilderRosterSection` | `dt.toLocal().toString()` | `2026-10-03 09:05:12.000` |

---

## 2. All Dialogs & Snackbars

### Confirmation Dialogs (`AlertDialog`)
| Trigger Screen & Button | Title | Content | Actions |
|---|---|---|---|
| `WalletActivationRequestScreen` → `'Cancel activation'` | `'Cancel activation?'` | `'This request will stop working. You can start again with a new request.'` | `TextButton('Keep request')`, `FilledButton('Cancel activation')` |
| `AppMasterAdvancedScreen` → `'Import and verify account'` | `'Import distributor account?'` | `'Anyone with this secret controls the distributor account. Continue only on the App Master device.'` | `TextButton('Cancel')`, `FilledButton('Import securely')` |
| `AppMasterAdvancedScreen` → `'Remove distributor account'` | `'Remove distributor account?'` | `'New Builder activations will stop until an account is imported again.'` | `TextButton('Keep account')`, `FilledButton('Remove account')` |

### Snackbars (`Get.snackbar` / `ScaffoldMessenger`)
| Trigger Screen & Button | Title | Message |
|---|---|---|
| `WalletActivationRequestScreen` → `'Copy activation request'` | `'Copied'` | `'Activation request copied.'` |
| `WalletReceiveScreen` → `'Copy Rewards account'` | `'Copied'` | `'Public Rewards account copied.'` |
| `AppMasterActivationQrScreen` → `'Save QR image'` | `'Activation QR'` | `'Use your device screenshot action to save this QR.'` |

---

## 3. Client-Side Validation & Controller Fallback Error Copy

All `WalletSdkException` errors render `error.safeMessage` directly. The strings below are used for client-side validation, QR import failures, and non-SDK `catch (_)` fallbacks.

### Builder Wallet (`WalletController`)
| Condition / Action | Exact Literal String |
|---|---|
| Empty name or phone | `'Enter your Builder name and phone number.'` |
| Phone does not start with `+` or length `< 8` | `'Enter a phone number with its country code.'` |
| `startActivation` generic catch | `"We couldn't prepare your activation request. Try again."` |
| `cancelActivation` generic catch | `"We couldn't cancel this activation. Try again."` |
| `importActivationResponse` failure | `"We couldn't read an activation QR from that image."` |
| `loadReceiveIdentity` generic catch | `'Your Rewards receiving details are unavailable.'` |
| `refreshRewardsBalance` generic catch | `'We could not refresh your Rewards balance.'` |
| `loadRewardsHistory` scope mismatch | `'Your Rewards details changed. Refresh history.'` |
| `loadRewardsHistory` generic catch | `'We could not load Rewards history.'` |
| `inspectRewardsRecipient` generic catch | `'We could not check this recipient. Try again.'` |
| `importRecipientQr` non-cancelled failure | `'Choose an image with one public-account QR code.'` |
| `importRecipientQr` generic catch | `'We could not open the QR image. Try again.'` |
| `prepareRewardsTransfer` when recipient null | `'Check a receiving account first.'` |
| `prepareRewardsTransfer` generic catch | `'We could not prepare this transfer. Try again.'` |
| `authorizeRewardsTransfer` success preview | `'Device authentication completed for this review. No payment was sent; submission is not available yet.'` |
| `authorizeRewardsTransfer` generic catch | `'Device authentication was unavailable. No payment was sent.'` |
| `approveRewardsTransfer` generic catch | `'Check the saved transfer status before trying again.'` |
| `checkRewardsTransfer` generic catch | `'Saved transfer status is unavailable. Contact App Master.'` |
| `resolvePendingTransfer` still uncertain | `'Not enough verified evidence yet. Keep this transfer saved, retry later, or ask App Master for a conflicting transaction reference.'` |
| `resolvePendingTransfer` generic catch | `'Resolution is unavailable. Keep the saved transfer.'` |
| `unlockRewards` generic catch | `'Rewards access could not be restored.'` |
| `removeRewardsAccess` generic catch | `'Check saved Rewards access before continuing.'` |
| `openConfigurationRequest` generic catch | `"We couldn't create a configuration request. Try again."` |
| `importConfigurationUpdate` (`permissionDenied`) | `'Photo access was denied. Scan the update QR instead.'` |
| `importConfigurationUpdate` (`unreadable`) | `"We couldn't find a readable configuration QR in that image."` |
| `importConfigurationUpdate` (`multipleCodes`) | `'Use an image containing only one configuration QR.'` |
| `inspectConfigurationUpdate` generic catch | `"We couldn't verify this configuration update. Try again."` |
| `applyConfigurationUpdate` generic catch | `"We couldn't apply this configuration update. Try again."` |

### App Master (`AppMasterController`)
| Condition / Action | Exact Literal String |
|---|---|
| `loadRoster` scope changed on pagination | `'Refresh Builder access after changing App Master settings.'` |
| `loadRoster` generic catch | `'Builder access is unavailable. Refresh or contact your administrator.'` |
| `restoreProviderConfigurationStatus` catch | `"We couldn't load the service status. Try again."` |
| `saveProviderConfiguration` generic catch | `"We couldn't save these settings. Try again."` |
| `importDistributorAuthority` generic catch | `"We couldn't import the distributor account. Try again."` |
| `refreshOverview` generic catch | `"We couldn't refresh App Master status. Try again."` |
| `importConfigurationRequest` (`permissionDenied`) | `'Photo access was denied. Scan the request QR instead.'` |
| `importConfigurationRequest` (`unreadable`) | `"We couldn't find a readable configuration QR in that image."` |
| `importConfigurationRequest` (`multipleCodes`) | `'Use an image containing only one configuration QR.'` |
| `acceptConfigurationRequest` generic catch | `"We couldn't inspect this configuration request. Try again."` |
| `createConfigurationUpdate` generic catch | `"We couldn't create the configuration update. Try again."` |
| `acceptActivationRequest` generic catch | `"We couldn't inspect this activation request. Try again."` |
| `handleQrFailure` (`permissionDenied`) | `'Camera access was denied. Import a QR image instead.'` |
| `handleQrFailure` (`unreadable`) | `"We couldn't find a readable activation QR in that image."` |
| `handleQrFailure` (`multipleCodes`) | `'Use an image or camera view containing only one QR code.'` |
| `openActivationQr` generic catch | `"We couldn't create the activation package. Try again."` |

---

## 4. Error Placement Rules

| Error Observable | Where It Renders |
|---|---|
| `activationError` | Inside `BuilderIdentityCard.editable` below the phone field (`#D94A08`, `w600`) |
| `activationResponseError` (Wallet) | Centered inside `WalletActivationRequestScreen` card below `'Import QR image'`; or below `'Approve and activate'` / notice on `WalletActivationReviewScreen` |
| `activationCancellationError` | Centered inside `WalletActivationRequestScreen` card below `'Cancel activation'` (`colorScheme.error`) |
| `balanceError` | Bottom of `_RewardsBalanceCard` on `WalletOverviewScreen` |
| `receiveError` | Replaces prompt text in `WalletReceiveScreen` when `receiveIdentity == null` |
| `historyError` | Top of `WalletHistoryScreen` card above `'Retry history'` button |
| `recipientError` | Below `'Check recipient'` button on `WalletSendScanScreen` |
| `transferError` | Above `'Prepare transfer review'` on `WalletSendAmountScreen`; below `'Confirm and send'` on `WalletSendReviewScreen` |
| `transferStatusError` | Below outcome details above `'Check saved transfer'` on `WalletSendOutcomeScreen` |
| `configurationError` | Replaces subtitle of `'Update Rewards service'` `ListTile` on `WalletOverviewScreen`; below action buttons on `WalletConfigurationRequestScreen` & `WalletConfigurationReviewScreen` (`colorScheme.error`) |
| `accessError` | Above action buttons inside `WalletLockedScreen`, `WalletAuthenticationScreen`, and `WalletRemoveScreen` |
| `overviewError` | Below `'Rewards available'` card on `AppMasterDashboardScreen` (`colorScheme.error`) |
| `qrInputError` | Below `'Import QR image'` on `AppMasterDashboardScreen` (`colorScheme.error`) |
| `activationResponseError` (App Master) | Above `'Create activation QR'` on `AppMasterActivationReviewScreen` (`Colors.red`) |
| `providerConfigurationError` | Above `'Save and verify settings'` in Card #1 of `AppMasterAdvancedScreen` (`colorScheme.error`) |
| `configurationRotationError` | Above scan/import buttons in Card #3 of `AppMasterAdvancedScreen`, and at bottom of `AppMasterConfigurationReviewScreen` (`colorScheme.error`) |
| `distributorAuthorityError` | Above `'Import and verify account'` in Card #4 of `AppMasterAdvancedScreen` (`colorScheme.error`) |
| `rosterError` | Inside a `WalletCard` in `BuilderRosterSection` |

---

## 5. Plain-Language & Security Copy Rules

- Builder-facing screens and normal App Master screens (`AppMasterDashboardScreen`, `AppMasterActivation*`) MUST use plain Rewards terminology — never expose Stellar, XLM, Horizon, or NOWNodes terminology there. (The only exception is `WalletSendReviewScreen` displaying `${review.maximumFee} XLM` and `'testnet'` in the review confirmation sentence.)
- Only `AppMasterAdvancedScreen` displays NOWNodes configuration and masked distributor account status.
- Never display raw API keys, distributor seeds, or plaintext signing keys anywhere in the UI.

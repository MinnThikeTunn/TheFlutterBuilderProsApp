# UI Architecture & State Management Wiring Recipes

Use these recipes to wire `WalletSdk` (`package:rewards_sdk/rewards_sdk.dart`), `RewardsRecoveryPage` (`package:rewards_sdk/rewards_recovery_page.dart`), and `QrInputAdapter` into the host app's state management framework while preserving **every** screen, button, flow, and copy rule from `ux-flows.md`, `screens-wallet.md`, `screens-app-master.md`, and `copy-and-errors.md`.

---

## 1. Core Architecture Rules

1. **Application-Scoped State**: Controllers/Notifiers/Blocs owning `WalletSdk` and `TextEditingController`s (`builderName`, `phone`, `amount`, `recipient`) MUST be application-scoped (never disposed during `offNamed` / `offAllNamed` route transitions).
2. **Design System Adaptation**: Build UI primitives using the host app's `ThemeData` and widget kit if one exists, or `default-design-system.md` if the host has none.
3. **SDK-Owned Recovery**: Never re-implement backup/restore/erase in host controllers. Push `RewardsRecoveryPage(sdk: sdk, onChanged: ...)` directly.

---

## 2. Shared `QrInputAdapter` Implementation

```dart
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

enum QrInputFailure { cancelled, permissionDenied, unreadable, multipleCodes }

class QrInputResult {
  const QrInputResult._({this.value, this.failure});
  const QrInputResult.value(String value) : this._(value: value);
  const QrInputResult.failure(QrInputFailure failure) : this._(failure: failure);

  final String? value;
  final QrInputFailure? failure;
  bool get isSuccess => value != null;
}

class QrInputAdapter {
  QrInputAdapter({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  Future<QrInputResult> importFromGallery() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return const QrInputResult.failure(QrInputFailure.cancelled);
    final controller = MobileScannerController(
      formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
      autoStart: false,
    );
    try {
      return fromCapture(await controller.analyzeImage(file.path));
    } catch (_) {
      return const QrInputResult.failure(QrInputFailure.unreadable);
    } finally {
      await controller.dispose();
    }
  }

  QrInputResult fromCapture(BarcodeCapture? capture) {
    final values = (capture?.barcodes ?? const <Barcode>[])
        .map((b) => b.rawValue)
        .whereType<String>()
        .where((v) => v.isNotEmpty)
        .toSet();
    if (values.isEmpty) return const QrInputResult.failure(QrInputFailure.unreadable);
    if (values.length != 1) return const QrInputResult.failure(QrInputFailure.multipleCodes);
    return QrInputResult.value(values.single);
  }
}
```

---

## 3. `RewardsRecoveryPage` Wiring Recipe

```dart
import 'package:rewards_sdk/rewards_recovery_page.dart';
import 'package:rewards_sdk/rewards_sdk.dart';

void pushRewardsRecovery(
  BuildContext context, {
  required WalletSdk sdk,
  required Future<void> Function() onStateClearedAndReRouted,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RewardsRecoveryPage(
        sdk: sdk,
        onChanged: onStateClearedAndReRouted,
      ),
    ),
  );
}
```

Inside `onChanged`:
1. Clear all cached observables (`rewardsBalance`, `receiveIdentity`, `rewardsRecipient`, `transferReview`, `transferOutcome`, `historyItems`, `historyPage`, `amountController`, `recipientController`).
2. Call `await sdk.getRewardsAccessState()`.
3. Replace navigation stack with `/wallet/locked` if `RewardsAccessState.removed`, else `/wallet/overview`.

---

## 4. State Management Recipes

### GetX (Reference Architecture)
Register `WalletSdk` with `Get.lazyPut<WalletSdk>(createWalletSdk, fenix: true)` in `InitialBinding`, and register `WalletController` / `AppMasterController` as `permanent: true` in their route `Bindings`. Use `Rx<T>` / `Rxn<T>` / `RxBool` / `RxString` and `Get.toNamed` / `Get.offNamed` / `Get.offAllNamed` matching `ux-flows.md`.

### Riverpod
Provide `walletSdkProvider = Provider<WalletSdk>((ref) => createWalletSdk())` and keepAlive `NotifierProvider<WalletNotifier, WalletUiState>` / `NotifierProvider<AppMasterNotifier, AppMasterUiState>` (owning `TextEditingController`s disposed in `ref.onDispose`). Drive `GoRouter` or `Navigator` transitions from action callbacks or `ref.listen`.

### Bloc
Provide `RepositoryProvider<WalletSdk>(create: (_) => createWalletSdk())` and app-scoped `WalletBloc` / `AppMasterBloc` at the `MaterialApp` root so controllers outlive route replacements. Map every action in `ux-flows.md` to typed Events and emit immutable States holding all observables + error strings.

### Vanilla Flutter (`ChangeNotifier`)
Provide `WalletState extends ChangeNotifier` and `AppMasterState extends ChangeNotifier` above `MaterialApp` (via `InheritedNotifier` or top-level singletons), exposing the exact observables, `TextEditingController`s, and async methods from `ux-flows.md`.

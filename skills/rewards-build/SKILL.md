---
name: rewards-build
description: Autonomous integration suite for the Builder Rewards headless SDK. Automatically configures dependencies, patches native biometrics/camera/photo permissions, mirrors all 27 UI/UX flows and copy onto the host design system (or default theme fallback), and runs sandbox + parity verification.
---

# Rewards Build Skill Suite

A deterministic, turnkey workflow guide and automation suite for integrating, testing, and deploying the headless `rewards_sdk` across Sandbox, Testnet, and Production environments while mirroring **100% of the Builder Rewards & App Master UI/UX flows, button placements, and copy**.

## Autonomous Agent Instructions (Turnkey Zero-Setup Mode)

When the user asks to integrate, install, or build with Builder Rewards in a Flutter application, **the AI agent must handle the entire setup autonomously without asking the user to manually configure dependencies or native files**:

### Phase 1: Automated Dependency Resolution & Self-Download
1. Inspect the host `pubspec.yaml`:
   - If `packages/rewards_sdk` exists locally, link via `path: packages/rewards_sdk`.
   - If not yet installed, automatically run:
     ```bash
     flutter pub add "rewards_sdk@{git:{url: https://github.com/MinnThikeTunn/TheFlutterBuilderProsApp.git, ref: v0.1.0, path: packages/rewards_sdk}}"
     ```
   - Ensure required UI packages for QR rendering, camera scanning, and gallery QR import are installed:
     - `qr_flutter: ^4.1.0`
     - `mobile_scanner: ^7.4.2`
     - `image_picker: ^1.2.2`
2. Alternatively, executing `.\scripts\bootstrap.ps1` (or `bootstrap.sh`) will automatically detect missing dependencies and auto-inject the Git package.
3. Run `flutter pub get`.

### Phase 2: Native Configuration & Permissions Auto-Patch
Follow [native-setup.md](references/native-setup.md) exactly:
1. **Android Setup**:
   - `android/app/src/main/AndroidManifest.xml`: Declare `CAMERA`, `USE_BIOMETRIC`, and `INTERNET` permissions, `<uses-feature android:name="android.hardware.camera" android:required="false" />`, and `android:allowBackup="false"` on `<application>`.
   - `MainActivity`: Ensure it extends `io.flutter.embedding.android.FlutterFragmentActivity` instead of `FlutterActivity` (required for `BiometricPrompt`).
   - `minSdkVersion`: Ensure `minSdkVersion >= 23` in `android/app/build.gradle` (or `.kts`).
2. **iOS Setup**:
   - `ios/Runner/Info.plist`: Ensure `NSFaceIDUsageDescription`, `NSCameraUsageDescription`, and `NSPhotoLibraryUsageDescription` are present with clear usage strings.

### Phase 3: Full-Flow Mirror Protocol (UI, UX, Copy & Design System)
1. **Scope**: By default, mirror **all 27 surfaces** (18 Builder Wallet routes + 8 App Master routes + SDK-owned `RewardsRecoveryPage`). Only omit App Master routes and `"Open App Master"` controls if the host explicitly requests Builder-only scope.
2. **Detect State Management & Design System**:
   - State management (`pubspec.yaml`): Follow [ui-recipes.md](references/ui-recipes.md) for **GetX**, **Riverpod**, **Bloc**, or **Vanilla Flutter** using application-scoped controllers/notifiers so shared `TextEditingController`s outlive route replacements.
   - Design system: Follow [default-design-system.md](references/default-design-system.md):
     - **If the host app has a design system**: Render every element using the host app's `ThemeData`, colors, typography, and shared components while strictly preserving slot order, button placement, button hierarchy, icons, dialogs, snackbars, and literal copy.
     - **If the host app has NO design system**: Apply the Default Builder Rewards Design System verbatim.
3. **Implement Every Screen, Flow & Copy Rule**:
   - Navigation, startup state machine, role switching, and `QrInputAdapter`: [ux-flows.md](references/ux-flows.md)
   - All 18 Builder Wallet screens + `RewardsRecoveryPage` wiring: [screens-wallet.md](references/screens-wallet.md)
   - All 8 App Master screens + `BuilderRosterSection`: [screens-app-master.md](references/screens-app-master.md)
   - Date/time formats, dialogs, snackbars, validations, fallback errors, and error placement: [copy-and-errors.md](references/copy-and-errors.md)
4. **SDK-Owned Recovery**: Import and push `RewardsRecoveryPage` directly from `package:rewards_sdk/rewards_recovery_page.dart` — never re-implement backup/restore/erase in host controllers.

### Phase 4: Instant Sandbox & UI Parity Verification
1. Run `SeedableSandbox` (`package:rewards_sdk/sandbox.dart`) tests to confirm all 6 headless flows execute deterministically with zero network calls.
2. Verify **100% UI/UX parity** against [parity-checklist.md](references/parity-checklist.md) (all 27 surfaces, startup routing, secret clearing, dialogs, and widget-test `find.text` assertions).
3. Run `flutter analyze` and `flutter test` and report verification results.

---

## Core Architecture & Principles

1. **Headless SDK + Isolated Recovery Boundary**: `packages/rewards_sdk/lib/rewards_sdk.dart` exposes pure Dart async APIs (`Future`), immutable models, and typed error codes (`WalletSdkFailureCode`). `packages/rewards_sdk/lib/rewards_recovery_page.dart` is an intentionally SDK-owned Material recovery page so encrypted backups and passwords never enter host feature state.
2. **Deterministic Sandbox**: `SeedableSandbox` implements pure in-memory cryptographic and transport emulation for all 6 flows without physical networks.
3. **Fail-Closed Security**: Every public method validates state invariants, credentials, and network responses before mutating stores.

---

## Guided Stages

- [00-preflight.md](stages/00-preflight.md): Environment verification, toolchain checks, and repository branch setup.
- [01-sandbox.md](stages/01-sandbox.md): Walking through all 6 headless flows in-memory with zero network calls.
- [02-testnet.md](stages/02-testnet.md): Live Stellar Testnet integration, Friendbot funding, and authority seeding.
- [03-ui-integration.md](stages/03-ui-integration.md): Full-flow UI/UX mirror wiring onto host or default design systems.
- [04-production.md](stages/04-production.md): Mainnet custody, multi-signature policies, security hardening, and production gates.

---

## Automation Scripts

- `.\scripts\bootstrap.ps1`: Automated toolchain detection, branch hygiene, and dependency resolution.
- `.\scripts\verify.ps1 -Act 1`: Comprehensive verification gate checking analysis, formatting, unit tests, sandbox verification, and harness smoke tests.
- `.\scripts\seed-testnet.ps1`: Automated Testnet keypair generation, Friendbot funding, and token distribution.

---

## Technical References

- [ux-flows.md](references/ux-flows.md): Complete 26-route + `RewardsRecoveryPage` topology, startup state machine, and 9 user journeys.
- [screens-wallet.md](references/screens-wallet.md): Exhaustive slot-by-slot spec for all 18 Builder Wallet screens + `RewardsRecoveryPage`.
- [screens-app-master.md](references/screens-app-master.md): Exhaustive slot-by-slot spec for all 8 App Master screens + `BuilderRosterSection`.
- [copy-and-errors.md](references/copy-and-errors.md): Exact date formats, dialogs, snackbars, client validations, fallback copy, and error placement.
- [default-design-system.md](references/default-design-system.md): Host design system resolution rules and complete default Material 3 theme fallback.
- [ui-recipes.md](references/ui-recipes.md): State management wiring (GetX, Riverpod, Bloc, Vanilla), `QrInputAdapter`, and `RewardsRecoveryPage` recipes.
- [parity-checklist.md](references/parity-checklist.md): 27-surface parity checklist and widget-test assertions template.
- [sdk-contract.md](references/sdk-contract.md): Complete public API reference for all 6 flows (`41` methods on `WalletSdk`).
- [failure-codes.md](references/failure-codes.md): Exhaustive failure catalog for `WalletSdkFailureCode`.
- [native-setup.md](references/native-setup.md): Android KeyStore, iOS Keychain, biometric, camera, and photo permissions.
- [test-plan.md](references/test-plan.md): Comprehensive step-by-step test plan and gate matrix across Acts 0 through 3.

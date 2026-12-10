# Stage 00: Preflight & Environment Setup

This stage establishes repository hygiene, toolchain verification, and isolated branch setup for the Builder Rewards build.

## Prerequisites

- **Flutter SDK**: `>=3.24.0` (Stable channel).
- **Dart SDK**: `^3.5.0` (Included with Flutter).
- **Git**: Working tree clean or isolated to feature development.
- **PowerShell**: ExecutionPolicy configured to allow script execution.

## Step 1: Branch Isolation

Create or checkout your dedicated working branch:

```powershell
git checkout -b feature/rewards-build
```

Verify that you are on the correct branch:

```powershell
git rev-parse --abbrev-ref HEAD
```

## Step 2: Bootstrap Toolchains and Dependencies (With User Confirmation)

After confirming with the user, run the bootstrap script from the repository root:

```powershell
.\skills\rewards-build\scripts\bootstrap.ps1
```

This script:
1. Verifies Flutter and Dart toolchains.
2. Checks git working branch hygiene.
3. Resolves local dependencies (`packages/rewards_sdk`, `templates/rewards_harness`, and the host app). If `packages/rewards_sdk` is not present locally, it prompts the user to add `rewards_sdk` from `pub.dev` or their organization's approved repository before running `flutter pub get` and registering `.rewards/installed.json`.

## Step 3: Architecture Boundaries

Remember the headless rules:
- `packages/rewards_sdk/lib/rewards_sdk.dart` and core SDK services must contain zero UI, GetX, or Bloc imports; `packages/rewards_sdk/lib/rewards_recovery_page.dart` is the sole intentionally SDK-owned Material recovery boundary.
- Presentation code in `lib/` interacts solely through `rewards_sdk.dart` models/interfaces and pushes `RewardsRecoveryPage` directly.
- `sandbox.dart` is strictly for tests and local emulation; it is never exported by `rewards_sdk.dart`.

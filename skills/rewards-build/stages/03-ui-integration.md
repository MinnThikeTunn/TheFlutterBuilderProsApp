# Stage 03: Full-Flow UI/UX Mirror & Presentation Wiring

This stage guides the consumer in mirroring the **entire 27-surface Builder Rewards & App Master UI/UX** into their Flutter host application (GetX, Riverpod, Bloc, or Vanilla Flutter) using either the **host app's own design system** or the **Default Builder Rewards Design System**.

## Key Architectural Principles

1. **Strict Decoupling**:
   - `packages/rewards_sdk/lib/rewards_sdk.dart` contains zero UI widgets, dialogs, or framework dependencies.
   - `packages/rewards_sdk/lib/rewards_recovery_page.dart` is an intentionally SDK-owned Material recovery page so encrypted backups and passwords never enter host feature controllers.
2. **Design System Resolution**:
   - Follow [default-design-system.md](../references/default-design-system.md): map all abstract slots to the host app's existing `ThemeData` and widgets if present, or apply the Default Builder Rewards Design System if the host has none.
3. **100% Flow, Layout & Copy Parity**:
   - Never invent screen layouts, reorder buttons, or paraphrase copy. Follow:
     - [ux-flows.md](../references/ux-flows.md) (routes, startup state machine, journeys, role switching, `QrInputAdapter`)
     - [screens-wallet.md](../references/screens-wallet.md) (all 18 Builder Wallet screens + `RewardsRecoveryPage`)
     - [screens-app-master.md](../references/screens-app-master.md) (all 8 App Master screens + `BuilderRosterSection`)
     - [copy-and-errors.md](../references/copy-and-errors.md) (date formats, dialogs, snackbars, validation & fallback copy, error placement)
     - [ui-recipes.md](../references/ui-recipes.md) (GetX, Riverpod, Bloc, Vanilla wiring)
4. **Parity Verification**:
   - Verify all 27 surfaces, behavioral invariants, and widget-test `find.text` assertions using [parity-checklist.md](../references/parity-checklist.md).

## Next Stage

Once your UI is integrated and verified against Sandbox or Testnet:
- [04-production.md](04-production.md): Review production readiness criteria.

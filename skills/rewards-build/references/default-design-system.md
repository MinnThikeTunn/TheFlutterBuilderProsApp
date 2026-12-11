# Design System Resolution & Default Design System

## 1. Design System Resolution Rule (Mandatory)

Before generating any Builder Rewards or App Master UI, inspect the host Flutter app's `MaterialApp` / `ThemeData` / shared widget kit:

- **Case A — Host App HAS a Design System** (custom `ThemeData`, `ColorScheme`, typography, or shared button/card/input components):
  - Render all UI using the **host app's** colors, typography, corner radii, elevations, logo/branding, and shared widgets.
  - Preserve screen slot order, button placement, button hierarchy (primary vs. secondary vs. tertiary vs. icon), icons, dialogs, snackbars, and exact UI copy defined in `screens-wallet.md`, `screens-app-master.md`, and `copy-and-errors.md`.
- **Case B — Host App Has NO Design System** (default Flutter template or minimal `MaterialApp` without a custom theme):
  - Apply the **Default Builder Rewards Design System** below verbatim.

---

## 2. Abstract Component-to-Host Mapping Table

| Abstract Spec Slot | Default Implementation | Host Design System Equivalent |
|---|---|---|
| `PageScaffold` | `WalletPage` / `AppMasterPage` (`Scaffold` + `SafeArea` + `ListView(padding: fromLTRB(20, 18, 20, 32))`) | Host scrollable page scaffold (no bottom nav, no drawer) |
| `PageHeader` | `FeatureHeader` (logo/wordmark row + trailing tonal icon + `20px` gap + `headlineMedium` title + `5px` + `bodyMedium` subtitle + `12px` + `32%` orange/violet accent bar + `24px` bottom gap) | Host page header preserving title, subtitle, and trailing slot |
| `SurfaceCard` | `WalletCard` (`Card` with `EdgeInsets.all(18)` inner padding) | Host standard card container |
| `StatusBadge` | `WalletStatusBadge` (pill `borderRadius: 999`, `padding: h12 v7`, `w700` label; default `#EEE8FF` bg / `#5B20E5` text; pending `#FFF0E8` bg / `#D94A08` text) | Host status pill / badge |
| `StepIndicator` | `WalletStepIndicator` (`Row`: `Expanded(LinearProgressIndicator(value: current/total, minHeight: 8, radius: 99))` + `12px` + `'$label • $current of $total'`) | Host linear step progress bar |
| `BoundaryNotice` | `WalletBoundaryNotice` (`WalletCard` -> `Row(start)`: `Icon(icon, color: #5B20E5)` + `12px` + `Expanded(Text(text))`) | Host info/security notice card |
| `PreviewNotice` | `WalletPreviewNotice` (`WalletCard` -> `Row(start)`: `Icon(Icons.science_outlined)` + `12px` + `Expanded(Text('Every send requires device authentication.'))`) | Host info card with exact text |
| `ActionCard` | `WalletActionCard` (`Card(clipBehavior: antiAlias)` -> `InkWell` -> `Padding(v24)` -> `Column`: `Icon(size: 34, color: #5B20E5)` + `10px` + `Text(label, titleMedium)`) | Host quick-action tile card |
| `ReviewRow` | `WalletReviewRow` (`Padding(only(bottom: 16))` -> `Column(start)`: `Text(label, labelLarge)` + `4px` + `Text(value, bodyLarge)`) | Host key-value detail row |
| `IdentityCard` | `BuilderIdentityCard.editable` / `.summary` | Host profile/identity card preserving all slots & fields |
| `PrimaryButton` | `FilledButton` / `FilledButton.icon` (stadium, `#F35A12` bg, `#FFFFFF` fg) | Host primary CTA button |
| `SecondaryButton` | `OutlinedButton` / `OutlinedButton.icon` (stadium, `#5B20E5` fg, `#DED9E8` border) | Host secondary CTA button |
| `TertiaryButton` | `TextButton` / `TextButton.icon` | Host text/link button |
| `HeaderActionButton` | `IconButton.filledTonal` | Host header icon button |
| `ModeSwitch` | `SegmentedButton<String>` | Host 3-way segmented control |

---

## 3. Default Builder Rewards Design System Tokens

### Colors (`AppColors`)
- `primary`: `Color(0xFFF35A12)` (Orange — primary filled actions)
- `primaryDark`: `Color(0xFFD94A08)` (Dark orange — error/pending emphasis)
- `primarySoft`: `Color(0xFFFFF0E8)` (Soft orange — pending badge/avatar fill)
- `secondary`: `Color(0xFF5B20E5)` (Violet)
- `accent`: `Color(0xFFF35A12)`
- `accentSoft`: `Color(0xFFFFF0E8)`
- `violet`: `Color(0xFF5B20E5)` (Violet — selection, focus, icons, outlined buttons)
- `violetSoft`: `Color(0xFFEEE8FF)` (Soft violet — badges, chips, avatar backgrounds)
- `background`: `Color(0xFFF4F2F1)` (Warm neutral light scaffold background)
- `surface`: `Color(0xFFFFFFFF)` (Pure white cards, inputs, dialogs)
- `textPrimary`: `Color(0xFF000000)`
- `textSecondary`: `Color(0xFF000000)`
- `border`: `Color(0xFFDED9E8)`
- `disabled`: `Color(0xFFB8B2C2)`

### Dimensions (`AppDimens`)
- `screenPadding = 20.0` (`ListView` padding: `EdgeInsets.fromLTRB(20, 18, 20, 32)`)
- `cardRadius = 24.0`
- `avatarSize = 108.0`
- `itemGap = 12.0`
- Card inner padding (`EdgeInsets.all(18)`) is applied directly in `WalletCard` and `BuilderIdentityCard`.

### Navigation & Global Interaction Rules
- **No bottom navigation bar** and **no navigation drawer**.
- Navigation uses flat named routes and explicit role-switch controls.
- **Keyboard dismissal**: Wrap `MaterialApp.builder` child in:
  ```dart
  GestureDetector(
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: child,
  )
  ```

### Default `FeatureHeader` Underline & Logo
- Left of top row: Host logo image (`height: 58, width: 100, fit: BoxFit.contain, alignment: Alignment.centerLeft`) or a clean bold text wordmark if the host has no logo asset.
- Right of top row: `trailing` widget, or if omitted, default `IconButton.filledTonal(onPressed: () {}, tooltip: 'Notifications preview', icon: const Icon(Icons.notifications_none_rounded))`.
- Accent underline bar below subtitle (`SizedBox(height: 12)` above):
  ```dart
  FractionallySizedBox(
    widthFactor: 0.32,
    child: Container(
      height: 3,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFF35A12), Color(0xFFF35A12), Color(0xFF5B20E5)],
          stops: <double>[0, 0.76, 0.76],
        ),
        borderRadius: BorderRadius.circular(99),
      ),
    ),
  )
  ```

---

## 4. Default Material 3 `ThemeData`

```dart
ThemeData buildDefaultRewardsTheme() {
  const primary = Color(0xFFF35A12);
  const violet = Color(0xFF5B20E5);
  const violetSoft = Color(0xFFEEE8FF);
  const background = Color(0xFFF4F2F1);
  const surface = Color(0xFFFFFFFF);
  const textPrimary = Color(0xFF000000);
  const border = Color(0xFFDED9E8);

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter', // Falls back to system sans if Inter asset is not bundled
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: violet,
      primary: violet,
      secondary: primary,
      surface: surface,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      backgroundColor: background,
      foregroundColor: textPrimary,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: surface,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: violet,
        side: const BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: surface,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: violetSoft,
      side: const BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: const TextStyle(color: violet, fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: violetSoft,
      elevation: 2,
      shadowColor: Color(0x1A231448),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: violet, width: 1.5),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: textPrimary),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textPrimary),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
      bodyLarge: TextStyle(fontSize: 16, color: textPrimary),
      bodyMedium: TextStyle(fontSize: 14, color: textPrimary),
    ),
  );
}
```

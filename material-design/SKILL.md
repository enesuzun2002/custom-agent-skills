---
name: material-design
description: Design system rules for Flutter Material 3 (material_ui package or flutter/material.dart): imports, components, theming, and Expressive APIs. Requires flutter-core-ui.
---

# Material 3 UI Skill

## Trigger Context
Load this skill when building or styling UI in a Flutter Material app (where `forui` is NOT the design system).

> **Prerequisite:** This skill extends `flutter-core-ui`. Its token, responsive layout, and rebuild rules apply.

> **Version note:** Verified against Flutter 3.47 and `material_ui` 1.8. If the project pins other versions (check `pubspec.lock`) or an API here fails to compile, read the installed source under `~/.pub-cache/hosted/pub.dev/material_ui-<version>/lib/` instead of guessing.

## 0. Imports (material_ui vs flutter/material.dart)
Material has been decoupled from the Flutter framework into the `material_ui` package. `package:flutter/material.dart` still works but no longer receives new APIs (Expressive, shapes, contrast levels).

- **Follow the project:** Use whichever import the project already uses. Never mix `package:material_ui/material_ui.dart` and `package:flutter/material.dart` in one file: they are separate class hierarchies, and their types don't match.
- **New projects** (and any project using forui 0.26+): `flutter pub add material_ui` (requires Flutter ≥3.47), import `package:material_ui/material_ui.dart` (it re-exports `widgets.dart`), and use `localizationsDelegates: GlobalMaterialLocalizations.delegates` from `material_ui` instead of `flutter_localizations`.
- **Migrating an existing app** (only when the user asks): `dart fix --apply --code=migrate_design_widgets`. If third-party packages still depend on `flutter/material.dart`, wrap them with `MaterialUiCompatibilityBridge` (deprecated, temporary). It only bridges `colorScheme`, `textTheme`, `platform`, and `visualDensity`, not component themes.

## 1. Components
Let `ThemeData` component themes drive styling: configure `filledButtonTheme`, `cardTheme`, `inputDecorationTheme`, etc. once, rather than styling each call site. `useMaterial3` defaults to `true`; don't set it.

| Widget | Usage |
| :--- | :--- |
| `FilledButton` / `FilledButton.tonal` (`.icon`, `.tonalIcon`) | Primary and high-emphasis actions. |
| `OutlinedButton` / `TextButton` / `ElevatedButton` | Secondary and low-emphasis actions. All are valid M3; reserve `ElevatedButton` for surfaces needing separation. |
| `IconButton` / `.filled` / `.filledTonal` / `.outlined` | Icon actions. |
| `Card` / `Card.filled` / `Card.outlined` | Containment surfaces. Prefer variants over custom shadows. |
| `TextField` | A field's `decoration` is merged with `InputDecorationTheme`. Set only what differs. |
| `SegmentedButton` | Small sets of mutually exclusive options or filters. |
| `RadioGroup<T>(groupValue:, onChanged:, child:)` + `Radio<T>(value:)` | Radio selection. `Radio.groupValue` / `Radio.onChanged` are deprecated; the group ancestor owns the state. Same for `RadioListTile`. |
| `NavigationBar` / `NavigationRail` / `NavigationDrawer` | M3 navigation. `BottomNavigationBar` is the legacy M2 equivalent; don't use it in new code. |
| `showModalBottomSheet(showDragHandle: true, useSafeArea: true, ...)` | Already capped at 640dp width under M3. |
| `Dialog` / `Dialog.fullscreen` / `showAdaptiveDialog` | Dialogs; full-screen variant for complex forms on mobile. |
| `Switch` / `Checkbox` (`.adaptive` variants) / `Divider` | Standard controls; style via theme. |

## 2. Theming
- **Color scheme:** `ColorScheme.fromSeed(seedColor: ..., brightness: ..., dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot, contrastLevel: 0.0)`. Variants include `tonalSpot` (default), `fidelity`, `vibrant`, `expressive`, `content`, `neutral`, `monochrome`. For accessibility, raise `contrastLevel` (`0.5` medium, `1.0` high).
- **Component themes take `*ThemeData` types:** `cardTheme: CardThemeData(...)`, `dialogTheme: DialogThemeData(...)`, `tabBarTheme: TabBarThemeData(...)`, `inputDecorationTheme: InputDecorationThemeData(...)`, `appBarTheme: AppBarThemeData(...)`.
- **Custom tokens:** Add app-specific tokens via `ThemeExtension` in `ThemeData(extensions: [...])`.
- **Deprecated, don't use:**

| Deprecated | Use |
| :--- | :--- |
| `colorScheme.background` / `onBackground` | `surface` / `onSurface` |
| `colorScheme.surfaceVariant` | `surfaceContainerHighest` (or another `surfaceContainer*` role) |
| `MaterialState`, `MaterialStateProperty`, ... | `WidgetState`, `WidgetStateProperty`, ... |
| `color.withOpacity(x)`, `color.opacity`, `color.value` | `color.withValues(alpha: x)`, `color.a`, `color.toARGB32()` |
| `ButtonBar`, `dialogBackgroundColor` | `OverflowBar`, `DialogThemeData(backgroundColor: ...)` |

## 3. Theme Accessors
- **Colors:** `ColorScheme.of(context).primary` (or `Theme.of(context).colorScheme`). Roles: `surface`, `surfaceContainerLowest`…`surfaceContainerHighest`, `onSurfaceVariant`, `outline`, `outlineVariant`, `primaryContainer`, ...
- **Typography:** `TextTheme.of(context).bodyLarge`. Use the 15 M3 names: `display`/`headline`/`title`/`body`/`label` × `Large`/`Medium`/`Small`.

## 4. Material 3 Expressive (material_ui only, partial)
Expressive support is opt-in and under development. Only the pieces below exist; do not invent other Expressive components.

- **IconButton:** `ThemeData(iconButtonTheme: IconButtonThemeData(variant: StyleVariant.material3Expressive))`. Then `IconButton.styleFrom(sizeVariant: ButtonSizeVariant.large, iconButtonWidth: IconButtonWidthVariant.wide, shapeVariant: ButtonShapeVariant.square)` take effect.
- **Shapes:** `MaterialShapes.cookie9Sided`, `.sunny`, `.pill`, ... (`RoundedPolygon` presets; also `RoundedPolygon.star/.pill/.rectangle`). Use them via `MaterialShapeBorder(shape: ...)` as any `OutlinedBorder`; lerping between two `MaterialShapeBorder`s morphs the shape (e.g., in `AnimatedContainer`/`ShapeDecoration`).
- **Not available yet:** button groups, split buttons, FAB menu, loading indicator, floating toolbars, expressive motion schemes. Build from existing widgets if needed and say so.

## 5. Adaptive Layout
Material has no built-in breakpoint constants, so define the M3 window size classes once in `lib/core/constants/` (e.g., `AppBreakpoints`) and compare `MediaQuery.widthOf(context)` against them:

| Class | Width (dp) | Navigation | Panes |
| :--- | :--- | :--- | :--- |
| Compact | < 600 | `NavigationBar` | 1 |
| Medium | 600–839 | `NavigationRail` | 1 (list-detail optional) |
| Expanded | 840–1199 | `NavigationRail` | 2 (list-detail) |
| Large / Extra-large | ≥ 1200 / ≥ 1600 | `NavigationRail(extended: true)` or a persistent `NavigationDrawer` | 2, content width capped |

- Build one adaptive shell that swaps `NavigationBar` (in `Scaffold.bottomNavigationBar`) for a `NavigationRail` in a `Row` with the body. Pass the same destinations and `selectedIndex` to both.
- The discontinued `flutter_adaptive_scaffold` package isn't needed for this. Don't add it.
- `ThemeData.visualDensity` defaults to `VisualDensity.adaptivePlatformDensity` (compact on desktop). Don't override it per widget.


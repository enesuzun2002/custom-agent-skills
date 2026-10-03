---
name: material-design
description: Design system rules for standard Flutter Material 3 components and theme accessors. Requires flutter-core-ui.
---

# Material 3 UI Skill

## Trigger Context
Load this skill when building or styling UI in a standard Flutter Material app (where `forui` is NOT used).

> **Prerequisite:** This skill extends `flutter-core-ui`. Its token, responsive layout, and rebuild rules apply.

## 1. Component Guidelines (Material 3)
Use Material 3 components (`useMaterial3: true` is the default). Let `ThemeData` component themes drive styling: configure `filledButtonTheme`, `cardTheme`, `inputDecorationTheme`, etc. once, rather than styling each widget call site.

| Widget | Usage |
| :--- | :--- |
| `FilledButton` / `FilledButton.tonal` | Primary and high-emphasis actions. |
| `OutlinedButton` / `TextButton` | Secondary and low-emphasis actions. `ElevatedButton` is also valid M3 but should be reserved for surfaces that need separation. |
| `IconButton` / `IconButton.filled` / `IconButton.filledTonal` / `IconButton.outlined` | Icon actions. |
| `Card` / `Card.filled` / `Card.outlined` | Containment surfaces. Prefer the filled/outlined variants over custom shadows. |
| `TextField` | Inherits `InputDecorationTheme`. Don't override the border per field unless the design requires it. |
| `SegmentedButton` | Small sets of mutually exclusive options or filters, instead of custom toggle rows. |
| `NavigationBar` / `NavigationRail` / `NavigationDrawer` | M3 navigation (not the legacy `BottomNavigationBar`). |
| `Switch` / `Checkbox` / `Radio` / `Divider` | Standard controls; style via theme. |

## 2. Material 3 Theme Accessors
- **Color Scheme:** `Theme.of(context).colorScheme.primary`, `.surface`, `.surfaceContainer`, `.outlineVariant`.
- **Typography:** `Theme.of(context).textTheme.headlineMedium`, `.bodyLarge`, `.labelSmall`.

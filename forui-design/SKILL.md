---
name: forui-design
description: Design system rules, setup, and component mapping table for forui widgets (verified against forui 0.27). Requires flutter-core-ui.
---

# ForUI UI & Design System Skill

## Trigger Context
Load this skill when building screens, creating widgets, or modifying UI in a project that uses `forui`.

> **Prerequisite:** This skill extends `flutter-core-ui`. Its token, responsive layout, and rebuild rules apply.

> **Version note:** Verified against forui 0.27 (requires Flutter ≥3.47, Dart ≥3.13). forui changed many APIs between 0.20 and 0.27. If the project pins a different version (check `pubspec.lock`) or something here fails to compile, read the installed source under `~/.pub-cache/hosted/pub.dev/forui-<version>/lib/` instead of guessing.

## 0. Imports & Setup
- forui 0.26+ is built on the `material_ui` package. App files import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`. Don't mix the two in one file.
- Icons come from `forui_lucide`: `FLucideIcons.search`. (`FIcons` is now the theme's semantic icon set, not Lucide.)
- Themes: `FTheme.neutral.light.touch` / `.light.desktop` / `.dark.touch` / `.dark.desktop`. `FThemes` and the zinc/slate/... presets were removed. For custom themes, run `dart run forui theme create`.

```dart
MaterialApp(
  supportedLocales: FLocalizations.supportedLocales,
  localizationsDelegates: FLocalizations.localizationsDelegates,
  theme: light.toApproximateMaterialTheme(),
  darkTheme: dark.toApproximateMaterialTheme(),
  builder: (context, child) => FTheme(
    data: Theme.brightnessOf(context) == .light ? light : dark,
    child: FToaster(child: FTooltipGroup(child: child!)),
  ),
  home: const HomeScreen(),
);
```

Screens use `FScaffold(header: FHeader(title: ..., suffixes: [FHeaderAction(...)]), sidebar: ..., child: ...)`.

## 1. Component Mapping
Use the `forui` equivalent instead of a Material/Cupertino widget whenever one exists, so the design system stays consistent. Fall back to Material only for widgets forui doesn't provide.

| Material / Cupertino | `forui` | Usage |
| :--- | :--- | :--- |
| `Scaffold` / `AppBar` | `FScaffold` / `FHeader`, `FHeader.nested` | `FHeaderAction` for header buttons. |
| `ElevatedButton`, `TextButton`, `OutlinedButton` | `FButton` | `FButton(onPress: ..., child: ...)`. `variant: .outline` / `.secondary` / `.destructive` / `.ghost`; `size: .xs` / `.sm` / `.md` / `.lg`; `prefix:`/`suffix:` for icons. `FButton.icon(child: ...)` for icon-only. |
| `TextField`, `TextFormField` | `FTextField`, `FTextFormField` | `FTextField(label: ..., hint: ..., control: .managed(controller: controller))`. Also `FTextField.email`, `.multiline`. |
| `Card` | `FCard` | `FCard(child: ...)`. There's no title/subtitle constructor: build the header with `context.theme.cardStyle` text styles, or scaffold one with `dart run forui snippet create card`. |
| `AlertDialog`, `showDialog` | `showFDialog` + `FDialog` | `showFDialog(context: context, builder: (context, style, animation) => FDialog.adaptive(animation: animation, horizontalBuilder: ..., verticalBuilder: ...))` or `FDialog(builder: (context, style) => ...)`. Generate layouts with `dart run forui snippet create adaptive-dialog`. |
| `showModalBottomSheet` | `showFSheet` | `showFSheet(context: context, side: .btt, builder: (context) => ...)`. `side` is required. `showFPersistentSheet` for non-modal sheets. |
| `SnackBar` | `showFToast` | `showFToast(context: context, title: Text(...), variant: .destructive)`. Needs an `FToaster` ancestor. |
| `Switch` / `Checkbox` / `Radio` | `FSwitch` / `FCheckbox` / `FRadio` | `value: ..., onChange: (v) => ...`; optional `label:`, `description:`, `error:`. |
| Radio / checkbox groups | `FSelectGroup<T>` / `FSelectTileGroup<T>` | `FSelectGroup(control: .managedRadio(initial: ...), children: [.radio(value: ..., label: ...)])`. Prefer the tile group on touch devices. |
| `DropdownButton`, `DropdownMenu` | `FSelect<T>`, `FMultiSelect<T>` | `FSelect(items: {'Label': value})`; `.search(...)` for searchable lists. |
| `Autocomplete` | `FAutocomplete<T>` | |
| `TabBar` / `TabBarView` | `FTabs` | `FTabs(children: [.entry(label: ..., child: ...)])`. |
| `NavigationBar` / `BottomNavigationBar` | `FBottomNavigationBar` | `FBottomNavigationBar(index: ..., onChange: ..., children: [FBottomNavigationBarItem(icon: ..., label: ...)])`. |
| `NavigationDrawer` / `NavigationRail` | `FSidebar`, `FSidebarGroup`, `FSidebarItem` | Place via `FScaffold(sidebar: ...)`. |
| `ListTile` / settings lists | `FTile`, `FTileGroup`, `FItem`, `FItemGroup` | `FTile(title: ..., subtitle: ..., suffix: ..., onPress: ...)`. `FSelectMenuTile` for a dropdown row. |
| `PopupMenuButton` / `MenuAnchor` | `FPopoverMenu` | Long-press / right-click menus: `FContextMenu`. |
| `Tooltip` | `FTooltip` | |
| `Slider` / `RangeSlider` | `FSlider` | |
| `CalendarDatePicker` / `showDatePicker` | `FCalendar`, `FDateField` | `FCalendar.grid(selectionControl: ...)` (also `.splitGrid`, `.wheel`); `FDateField(selectionControl: ...)`, `.calendar`, `.input`. |
| `showTimePicker` / `CupertinoDatePicker` | `FTimeField`, `FTimePicker`, `FDateTimePicker` | |
| `CupertinoPicker` | `FPicker` | |
| OTP / PIN input | `FOtpField` | |
| Progress indicators | `FProgress`, `FDeterminateProgress`, `FCircularProgress` | |
| `ExpansionTile` | `FAccordion` + `FAccordionItem` | |
| `CircleAvatar` / `Chip`, `Badge` / `MaterialBanner` | `FAvatar` / `FBadge` / `FAlert` | |
| `Divider` | `FDivider` | `FDivider()`; vertical via `axis: .vertical`. |
| `InkWell` / `GestureDetector` | `FTappable` | |
| Other | `FBreadcrumb`, `FPagination`, `FLineCalendar`, `FResizable` | |

## 2. Theme Accessors
- **Colors:** `context.theme.colors.primary`, `.primaryForeground`, `.background`, `.foreground`, `.muted`, `.mutedForeground`, `.border`, `.destructive`, `.card`.
- **Typography:** two typefaces, `body` for content and `display` for headings, each on a size scale `xs3` … `xl8`: `context.theme.typography.body.md`, `context.theme.typography.display.xl2`. (`typography.sm` was removed in 0.23.)
- **Border radius:** `context.theme.style.borderRadius.md` (also `.xs2` … `.xl3`, `.pill`).
- **Breakpoints:** `context.theme.breakpoints.sm` (640), `.md` (768), `.lg` (1024), `.xl` (1280), `.xl2` (1536). Use these for responsive switches instead of literal widths.
- **Platform:** `context.platformVariant` (`.touch` / `.desktop`) to adapt density and interaction.
- **Adaptive navigation:** Below `context.theme.breakpoints.md`, use `FBottomNavigationBar` as the shell's footer. At or above it, use `FScaffold(sidebar: FSidebar(...))` with the same destinations and selected index. Use breakpoints for layout and `platformVariant` only for density and interaction.

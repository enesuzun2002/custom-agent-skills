---
name: forui-design
description: Design system rules and component mapping table for forui widgets (verified against forui 0.20). Requires flutter-core-ui.
---

# ForUI UI & Design System Skill

## Trigger Context
Load this skill when building screens, creating widgets, or modifying UI in a project that uses `forui`.

> **Prerequisite:** This skill extends `flutter-core-ui`. Its token, responsive layout, and rebuild rules apply.

> **Version note:** The APIs below match forui 0.20. If the project pins a different version (check `pubspec.lock`) or something here fails to compile, read the installed package source under `~/.pub-cache/hosted/pub.dev/forui-<version>/lib/` instead of guessing.

## 1. Component Mapping
Use the `forui` equivalent instead of a Material/Cupertino widget whenever one exists, so the design system stays consistent. Fall back to Material only for widgets forui doesn't provide.

| Material Widget | `forui` Replacement | Usage |
| :--- | :--- | :--- |
| `ElevatedButton`, `TextButton`, `OutlinedButton` | `FButton` | `FButton(onPress: ..., child: ...)`. Variants: `FButton(variant: .outline, ...)`; also `.secondary`, `.destructive`, `.ghost`. |
| `TextField`, `TextFormField` | `FTextField` | `FTextField(label: ..., hint: ..., control: .managed(controller: controller))`. |
| `Card` | `FCard` | `FCard(title: ..., subtitle: ..., child: ...)`, or `FCard.raw(child: ...)` for fully custom content. |
| `AlertDialog`, `showDialog` | `FDialog` + `showFDialog` | `showFDialog(context: context, builder: (context, style, animation) => FDialog(title: ..., body: ..., actions: [...]))`. |
| `showModalBottomSheet` | `showFSheet` | Modal sheets. Constrain width on tablet/desktop per `flutter-core-ui`. |
| `Switch` / `Checkbox` / `Radio` | `FSwitch` / `FCheckbox` / `FRadio` | `value: ..., onChange: (v) => ...`; optional `label:`. |
| `CalendarDatePicker` | `FCalendar` / `FDateField` | Date selection. |
| `Divider` | `FDivider` | `FDivider()`; vertical via `axis: .vertical`. |
| `ListTile` | `FTile` | List rows and settings items. |

## 2. ForUI Theme Accessors
- **Colors:** `context.theme.colors.primary`, `.background`, `.foreground`, `.mutedForeground`, `.border`.
- **Typography:** `context.theme.typography.sm`, `.md`, `.lg`, `.xl2` (size scale, not h1/body names).
- **Border Radius:** `context.theme.style.borderRadius.md` (also `.sm`, `.lg`, ...).

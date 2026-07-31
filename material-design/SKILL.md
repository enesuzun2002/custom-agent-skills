---
name: material-design
description: Design system rules for standard Flutter Material 3 components and color scheme accessors. Requires flutter-core-ui.
---

# Material 3 UI Skill

## Trigger Context
Load this skill when the user asks to build screens, create widgets, modify the user interface, handle layouts, or style elements in a standard Flutter Material Design application (where `forui` is NOT used).

> **Prerequisite:** This skill requires and extends `flutter-core-ui`. All baseline rules regarding zero hardcoded tokens, responsive constraints, responsive sheets/dialogs, and view layer performance apply strictly.

## 1. Cohesive Component Guidelines (Material 3)
Ensure all UI components strictly utilize modern **Material 3** elements and APIs. Never use legacy Material components.

| Preferred Material 3 Widget | Notes & Usage |
| :--- | :--- |
| **`FilledButton`** / **`OutlinedButton`** | Use instead of old `ElevatedButton` or legacy `TextButton` for primary/secondary actions. |
| **`IconButton`** / **`FilledTonalIconButton`** | Use for icon action triggers with cohesive tonal backgrounds. |
| **`Card`** | Use `Card(elevation: 0, color: Theme.of(context).colorScheme.surfaceContainer, ...)` for containment surfaces. Avoid deep drop shadows. |
| **`TextField`** | Always style with an `InputDecoration` using `border: OutlineInputBorder()` for standard input borders. |
| **`Switch`** / **`Checkbox`** / **`Radio`** | Standard Material state toggles, bound cleanly to reactive model states. |
| **`SegmentedButton`** | Use for tabbed toggles or multiple-choice filters instead of custom row layouts. |
| **`Divider`** | Use `Divider(height: 1, thickness: 1)` exclusively to separate list items or panels. |

## 2. Material 3 Theme Accessors
- **Color Scheme:** `Theme.of(context).colorScheme.primary`, `Theme.of(context).colorScheme.surface`, `Theme.of(context).colorScheme.outlineVariant`.
- **Typography:** `Theme.of(context).textTheme.headlineMedium`, `Theme.of(context).textTheme.bodyLarge`, `Theme.of(context).textTheme.labelSmall`.

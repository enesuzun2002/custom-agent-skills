---
name: forui-design
description: Strict design system rules and component mapping table for forui widgets. Requires flutter-core-ui.
---

# ForUI UI & Design System Skill

## Trigger Context
Load this skill when the user asks to build screens, create widgets, modify the user interface, or handle layouts using ForUI.

> **Prerequisite:** This skill requires and extends `flutter-core-ui`. All baseline rules regarding zero hardcoded tokens, responsive constraints, responsive sheets/dialogs, and view layer performance apply strictly.

## 1. Strict Component Mapping (forui)
**CRITICAL RULE:** Never use standard Material or Cupertino widgets if a `forui` equivalent exists. This is a strict design system.

| Material Widget | Required `forui` Replacement | Notes & Usage |
| :--- | :--- | :--- |
| `ElevatedButton`, `TextButton` | **`FButton`** | Use `FButton(onPress: , child: )`. For variants, use `FButton.style(style: FButtonStyle.outline)`. Never use `ElevatedButton`. |
| `TextField`, `TextFormField` | **`FTextField`** | Use `FTextField(controller: , hint: )` for all text inputs. |
| `Card` | **`FCard`** | Use `FCard(child: )`. Use for all elevated/container surfaces. |
| `Dialog`, `AlertDialog` | **`FDialog`** | Use `FDialog` for all popups. |
| `Switch` | **`FSwitch`** | Use `FSwitch(value: , onChange: )`. |
| `Checkbox` | **`FCheckbox`** | Use `FCheckbox(value: , onChange: )`. |
| `Radio` | **`FRadio`** | Use `FRadio(value: , groupValue: , onChange: )`. |
| `CalendarDatePicker` | **`FCalendar`** | Use `FCalendar` for any date selection. |
| `Divider` | **`FDivider`** | Use `FDivider()` to separate list items or sections. |

## 2. ForUI Theme Accessors
- **Color Scheme:** `context.theme.colorScheme.primary`, `context.theme.colorScheme.background`.
- **Typography:** `context.theme.typography.h1`, `context.theme.typography.body`.
- **Border Radius:** `context.theme.style.borderRadius`.
- **Modals:** Exclusively use `showResponsiveSheet` utility function.
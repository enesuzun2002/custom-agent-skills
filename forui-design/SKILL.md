---
name: forui-design
description: Strict design system rules for forui components, styling, and responsive layout.
---

# ForUI UI & Design System Skill

## Trigger Context
Load this skill when the user asks to build screens, create widgets, modify the user interface, or handle layouts.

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

## 2. Theming & Styling Constraints
1. **No Hardcoded Colors:** You are forbidden from using `Colors.red`, `Colors.blue`, or Hex codes directly in widgets. ALWAYS use `context.theme.colorScheme` (e.g., `context.theme.colorScheme.primary`).
2. **Typography:** Never hardcode `TextStyle` properties like font sizes or weights. Always rely on `context.theme.typography` (e.g., `context.theme.typography.h1`, `context.theme.typography.body`).
3. **Border Radius:** Do not hardcode `BorderRadius.circular(8)`. Use the design system tokens: `context.theme.style.borderRadius`.

## 3. Layout & Spacing Rules
1. **Constants Only:** You must use `lib/core/constants.dart` for all padding and margins (e.g., `EdgeInsets.all(paddingL)` or `SizedBox(height: spacingM)`). Never use raw numbers for spacing.
2. **Responsiveness:** Screens must intelligently fill the available screen real estate.
   - Wrap main content in a `LayoutBuilder`.
   - Use `ConstrainedBox` with a `maxWidth` to prevent UI from stretching infinitely on tablets/web.
   - Center the `ConstrainedBox` so the UI remains centered on large screens.
3. **Modals & Bottom Sheets:** Exclusively use the custom `showResponsiveSheet` utility function. Never use the raw `showModalBottomSheet`.

## 4. Widget Performance & Architecture
1. **Dumb UI:** The `view` layer must be purely reactive. Widgets only display state and trigger events. 
2. **Riverpod Consumers:** Use `ConsumerWidget` for stateless reactive widgets and `ConsumerStatefulWidget` only when local UI lifecycle management (like an `AnimationController` or `TextEditingController`) is strictly required.
3. **Immutability & Const:** Aggressively use `const` constructors for all widgets and padding that do not depend on dynamic state.
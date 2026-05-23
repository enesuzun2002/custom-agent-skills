---
name: material-design
description: Design system rules for standard Flutter Material components, responsive layouts, and cohesive theming.
---

# Material UI & Responsive Design Skill

## Trigger Context
Load this skill when the user asks to build screens, create widgets, modify the user interface, handle layouts, or style elements in a standard Flutter Material Design application (where `forui` is NOT used).

## 1. Cohesive Component Guidelines (Material 3)
Ensure all UI components strictly utilize modern **Material 3** elements and APIs. Never use legacy Material components.

| Preferred Material 3 Widget | Notes & Usage |
| :--- | :--- |
| **`FilledButton`** / **`OutlinedButton`** | Use instead of old `ElevatedButton` or legacy `TextButton` for primary/secondary actions. |
| **`IconButton`** / **`FilledTonalIconButton`** | Use for icon action triggers with cohesive backgrounds. |
| **`Card`** | Use `Card(elevation: 0, color: Theme.of(context).colorScheme.surfaceContainer, ...)` for containment surfaces. Avoid deep drop shadows. |
| **`TextField`** | Always style with an `InputDecoration` using `border: OutlineInputBorder()` for standard input borders. |
| **`Switch`** / **`Checkbox`** / **`Radio`** | Standard Material state toggles, bound cleanly to reactive model states. |
| **`SegmentedButton`** | Use for tabbed toggles or multiple-choice filters instead of custom row layouts. |
| **`Divider`** | Use `Divider(height: 1, thickness: 1)` exclusively to separate list items or panels. |

## 2. Theming & Styling Constraints
1. **No Hardcoded Colors:** You are strictly forbidden from using literal color constants (e.g. `Colors.red`, `Colors.blue`, or direct Hex strings `#FF1234`) inside widgets. ALWAYS reference the active theme's ColorScheme:
   - Primary Color: `Theme.of(context).colorScheme.primary`
   - Background Color: `Theme.of(context).colorScheme.surface`
   - Secondary text or container borders: `Theme.of(context).colorScheme.outlineVariant`
2. **Typography Constraints:** Never hardcode custom `TextStyle` properties like `fontSize` or `fontWeight` inline. Always consume standard Material typography tokens:
   - Headers: `Theme.of(context).textTheme.headlineMedium`
   - body paragraphs: `Theme.of(context).textTheme.bodyLarge`
   - Captions: `Theme.of(context).textTheme.labelSmall`
3. **Corner Radii & Borders:** Do not write ad-hoc double numbers for border radii (e.g. `BorderRadius.circular(12)`). Refer to standard Material shapes or central design constants.

## 3. Spacing & Layout Constraints
1. **Constant-Driven Spacing:** Never use raw numeric values for padding or margins. You must consume tokens defined in `lib/core/constants.dart` (e.g., `EdgeInsets.all(paddingMedium)` or `SizedBox(height: spacingLarge)`).
2. **Responsive Constraints:**
   - **CRITICAL:** Do NOT wrap the root application or your root `MaterialApp` in a `LayoutBuilder` or third-party adaptive libraries.
   - To prevent layouts from stretching awkwardly on wider screens (tablets, desktop, web), wrap individual screen bodies in a `Center` and then a `ConstrainedBox` with a fixed maximum width (e.g., `maxWidth: 600`).
   - Only use `LayoutBuilder` locally inside specific widgets when their internal layout must change based on exact local dimensions (e.g., rendering a grid or switching between a `Row` and a `Column`).
3. **Responsive Sheets & Dialogs:**
   - Utilize standard dialogs (`showDialog`) only on larger screens or for quick confirmations.
   - Use `showModalBottomSheet` for forms and configurations on mobile viewports. On wider viewports, adapt the bottom sheet with a max width configuration to prevent fullscreen stretching.

## 4. UI Performance & Architecture
1. **Reactive UI (Dumb Views):** The view layer must be purely reactive and logic-free. Widgets only read state and trigger event callbacks on a Riverpod notifier.
2. **State Consumption:** Use `ConsumerWidget` for stateless widgets and `ConsumerStatefulWidget` only when explicit local state lifecycle management is necessary (such as `AnimationController`, `TextEditingController`, or `ScrollController`).
3. **Aggressive Const Usage:** Always mark widgets and paddings that do not depend on dynamic runtime state as `const` to minimize rebuild tree complexity.

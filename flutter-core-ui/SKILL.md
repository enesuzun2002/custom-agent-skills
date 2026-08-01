---
name: flutter-core-ui
description: Core baseline rules for Flutter UI development: strict token enforcement, responsive constraints, responsive sheets/dialogs, and performance-first reactive architecture.
---

# Flutter Core UI Baseline Skill

## Trigger Context
Load this skill whenever creating or modifying Flutter UI screens, components, widgets, or layouts. This skill serves as the universal baseline requirement for all Flutter UI work (including `material-design` and `forui-design`).

## 1. Zero Hardcoded UI Tokens
Strictly enforce tokenized styling across the codebase. Never hardcode visual constants directly inside widgets.

- **No Hardcoded Colors:** Explicitly forbidden from using literal color constants (`Colors.red`, `Colors.blue`) or Hex strings (`#FF1234`). Always consume the active theme color palette (`Theme.of(context).colorScheme` or `context.theme.colorScheme` or custom theme extensions).
- **No Hardcoded Spacing/Padding/Dimensions:** Never write literal numbers for padding, margins, heights, or widths (e.g., `EdgeInsets.all(16)`, `SizedBox(height: 12)`, `Container(width: 200, height: 50)`). All paddings, margins, height, and width values must reference centralized constants defined under `lib/core/constants/` (e.g., `AppSpacing.medium`, `AppSizes.buttonHeight`, `AppSizes.avatarWidth`) so visual dimensions can be updated from a single location across the entire codebase.
- **No Inline Typography Overrides:** Never hardcode `TextStyle` properties like `fontSize` or `fontWeight` inline inside widgets. Always consume standardized typography tokens (`textTheme` / `typography`).
- **No Ad-Hoc Border Radii:** Never write literal numeric values for border radius (e.g., `BorderRadius.circular(12)`). Always consume standard theme shape tokens or central radius constants defined under `lib/core/constants/` (e.g., `AppRadius.card`, `AppRadius.circularLarge`).

## 2. Responsive Layout Engine & Constraints
Ensure all screens scale gracefully across mobile, tablet, and web viewports without layout breaking or awkward stretching.

1. **Root LayoutBuilder Prohibition:**
   - **CRITICAL:** Do NOT wrap the root application, `MaterialApp`, or global navigator in a `LayoutBuilder`.
2. **Screen Boundary Constraints:**
   - Wrap individual screen bodies in a `Center` and a `ConstrainedBox` with a fixed maximum width (e.g., `maxWidth: 600`) to guarantee high-end centered presentation on wide viewports (tablets, desktop, web).
3. **Local Layout Adaptations:**
   - Reserve `LayoutBuilder` strictly for local, widget-level dynamic adjustments (e.g., switching internal row items into a column based on exact local parent constraints).
4. **Responsive Sheets & Dialogs:**
   - Use bottom sheets for forms and contextual actions on mobile viewports.
   - On tablet and desktop viewports, automatically constrain modal bottom sheets with a max width (or switch to centered dialog overlays) to prevent edge-to-edge stretching.

## 3. High-Performance View Layer Architecture
Maintain a lightweight, high-density widget tree to maximize frame rates and minimize unnecessary rebuilds.

1. **Dumb, Reactive Views:** The UI layer must be purely reactive. Views display state and trigger callbacks; business logic, network calls, and data mapping belong strictly in services/controllers.
2. **Efficient State Consumption:** Extend `ConsumerWidget` (or `HookConsumerWidget` when using Flutter Hooks) to listen only to necessary state slices. Use `Consumer` wrappers locally around fine-grained sub-trees that change frequently.
3. **Aggressive Const Usage:** Always mark widgets, decorations, and paddings that do not depend on runtime variables as `const` to minimize widget allocation and rebuild overhead.

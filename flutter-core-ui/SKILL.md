---
name: flutter-core-ui
description: Core baseline rules for Flutter UI development: strict token enforcement, responsive constraints, responsive sheets/dialogs, and performance-first reactive architecture.
---

# Flutter Core UI Baseline Skill

## Trigger Context
Load this skill whenever creating or modifying Flutter UI screens, components, widgets, or layouts. This skill serves as the universal baseline requirement for all Flutter UI work (including `material-design` and `forui-design`).

## 1. Zero Hardcoded UI Tokens
Strictly enforce tokenized styling across the codebase. Never hardcode visual constants directly inside widgets. All visual values must reference centralized constants under `lib/core/constants/` or active theme tokens so they can be updated globally from one location.

- **No Hardcoded Colors & Opacities/Alphas:** Explicitly forbidden from using literal color constants (`Colors.red`, `Colors.white`) or Hex strings (`#FF1234`). Never hardcode numeric opacity or alpha values in `.withValues(alpha: 0.1)` or `.withOpacity(0.05)`. Always consume theme palettes (`Theme.of(context).colorScheme` / `context.theme`) or central opacity tokens (`AppOpacity.subtle`, `AppOpacity.medium`).
- **No Hardcoded Spacing/Padding/Dimensions:** Never write literal numbers for padding, margins, heights, widths, or sizes (e.g., `EdgeInsets.all(16)`, `SizedBox(height: 12)`, `Container(width: 40, height: 4)`, `size: 24`). All spacing, padding, height, width, and icon size values must reference centralized constants defined under `lib/core/constants/` (e.g., `AppSpacing.medium`, `AppSizes.buttonHeight`, `AppSizes.dragHandleWidth`, `AppDimensions.iconSizeMedium`).
- **No Ad-Hoc Border Radii & Border Widths:** Never write literal numeric values for border radius (e.g., `BorderRadius.circular(12)`, `BorderRadius.circular(2)`) or border stroke width (e.g., `Border.all(width: 1)`, `width: 1.5`, `width: 2`). Always consume standard theme shape tokens or central constants defined under `lib/core/constants/` (e.g., `AppRadius.card`, `AppDimensions.borderWidthThin`, `AppDimensions.borderWidthMedium`).
- **No Hardcoded Animation Durations:** Never write literal `Duration` parameters inline (e.g., `Duration(milliseconds: 200)` or `Duration(seconds: 1)`). All animation durations must reference centralized duration constants under `lib/core/constants/` (e.g., `AppDurations.quick`, `AppDurations.medium`, `AppDurations.slow`).
- **No Hardcoded Blur & Shadow Parameters:** Never write literal numbers for backdrop filter blur sigmas (e.g., `ImageFilter.blur(sigmaX: 40, sigmaY: 40)`) or box shadow parameters (`blurRadius: 20`, `spreadRadius: 0`, `offset: Offset(0, 4)`). Always consume theme shadow tokens or central blur/shadow constants defined under `lib/core/constants/` (e.g., `AppDimensions.blurHeavy`, `AppShadows.cardGlow`).
- **No Inline Typography Overrides:** Never hardcode `TextStyle` properties like `fontSize` or `fontWeight` inline inside widgets. Always consume standardized typography tokens (`textTheme` / `typography`).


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

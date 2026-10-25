---
name: flutter-core-ui
description: Core baseline rules for Flutter UI development: design tokens, responsive constraints, responsive sheets/dialogs, rebuild-efficient widgets, and widget reuse.
---

# Flutter Core UI Baseline Skill

## Trigger Context
Load this skill whenever creating or modifying Flutter UI screens, components, widgets, or layouts. It is the shared baseline for `material-design` and `forui-design`.

## 1. Design Tokens
Visual values that define the app's look must come from the theme or centralized constants under `lib/core/constants/`, so they can be changed in one place.

- **Colors:** Use the theme palette (`ColorScheme.of(context)` for Material, `context.theme.colors` for forui), never `Colors.red` or hex literals. Apply opacity with `color.withValues(alpha: ...)` (`withOpacity` is deprecated); recurring opacity values belong in a constant such as `AppOpacity.subtle`.
- **Spacing & sizes:** Padding, margins, gaps, and recurring component sizes use spacing/size constants (e.g., `AppSpacing.medium`, `AppSizes.buttonHeight`).
- **Radii:** Use theme shape tokens or `AppRadius.*` constants.
- **Typography:** Use `textTheme` / `typography` styles. Adjust them with `copyWith` instead of building `TextStyle(fontSize: ...)` from scratch.
- **Durations & shadows:** If a duration, blur, or shadow repeats across widgets, use a shared constant (`AppDurations.*`, `AppShadows.*`).

**Before adding a constant**, search `lib/core/constants/` and the theme for an existing one and reuse it. Create a new constant only when the value is part of the design system or used in 2+ places. Neutral literals (`0`, `1`, `double.infinity`, a hairline `width: 1`) and one-off values local to a single widget may stay inline. Follow the codebase's existing convention if it differs.

## 2. Responsive Layout
Screens must scale across mobile, tablet, and web without breaking or stretching awkwardly.

1. Don't wrap `MaterialApp` or the root navigator in a `LayoutBuilder`. It rebuilds the whole app on every resize.
2. For reading/form-style screens, center the body in a `ConstrainedBox` with a max width constant (e.g., `AppSizes.maxContentWidth`) so content doesn't stretch edge-to-edge on wide viewports. Dashboards, tables, maps, and other layouts that should use the full width are exempt.
3. Use `LayoutBuilder` locally for widget-level adaptations (e.g., switching a row to a column based on parent constraints).
4. Read screen metrics with `MediaQuery.sizeOf(context)`, `MediaQuery.widthOf(context)`, `MediaQuery.paddingOf(context)`, etc., not `MediaQuery.of(context).size`. The specific accessors rebuild only when that value changes. Compare widths against breakpoint constants (forui: `context.theme.breakpoints`).
5. **Sheets & dialogs:** Use bottom sheets for forms and contextual actions on mobile, and centered dialogs on tablet/desktop. Rely on built-in constraints before hand-rolling them: M3 modal sheets are already capped at 640dp, `Dialog`/`FDialog` have default max widths, and theme-level `BottomSheetThemeData`/`DialogThemeData` `constraints` apply app-wide. Adaptive helpers: `FDialog.adaptive` (forui), `Dialog.fullscreen` / `showAdaptiveDialog` (Material).

## 3. Rebuild-Efficient Widgets
1. Scope state listening narrowly: watch only the slice of state a widget needs, and wrap frequently changing sub-trees in a local listener (`Consumer`, `GetBuilder`, `ValueListenableBuilder`, etc., per the project's state management) instead of rebuilding the whole screen.
2. Mark widgets and values that don't depend on runtime data as `const`.
3. Extract large `build` methods into smaller widget classes rather than helper methods returning widgets, so Flutter can skip rebuilding unchanged parts.
4. **One widget per file:** Every extracted widget class goes into its own file named after it (`OrderSummaryCard` → `order_summary_card.dart`), never into the screen's file next to the screen. A file holds one widget plus its `State` class. Placement:
   - Used by one feature: that feature's widgets folder (`view/widgets/` with Riverpod, `widgets/` with GetX), even if it's used on a single screen.
   - Used by 2+ features: the shared widgets folder (e.g., `lib/core/widgets/`).
   Make the extracted class public so the screen can import it. Don't keep it as a private `_Widget` in the screen file.

## 4. Reuse Before Building
1. Before creating a widget, search the shared widgets folder (e.g., `lib/core/widgets/`) and the other features' `widgets/` for one that already covers it (empty, error, and loading states, cards, list tiles, form fields). Reuse it, or extend it with a parameter.
2. When a second feature needs a feature-local widget, move it to the shared folder instead of copying it.
3. Prefer the design system's component (forui or Material) over a custom widget.

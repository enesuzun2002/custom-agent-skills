---
name: flutter-core-ui
description: Core baseline rules for Flutter UI development: design tokens, responsive and adaptive layout (navigation, grids, text scaling, input), rebuild-efficient widgets, widget reuse, localization, and widget previews.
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

## 2. Responsive & Adaptive Layout
Screens must scale across mobile, tablet, foldable, desktop, and web without breaking or stretching awkwardly.

**Measuring space**
1. Base layout decisions on the available window or parent space only. Never base them on the device type (`Platform.isIOS`, "is tablet" checks) or on orientation (`OrientationBuilder`, `MediaQuery.orientationOf`) near the top of the tree. Apps run in resizable windows, split-screen, and foldables, where neither tells you the space you actually have. Use the platform only for platform conventions (e.g., back gestures, haptics), never for layout.
2. Read screen metrics with `MediaQuery.sizeOf(context)`, `MediaQuery.widthOf(context)`, `MediaQuery.paddingOf(context)`, etc., not `MediaQuery.of(context).size`. The specific accessors rebuild only when that value changes. Compare widths against breakpoint constants (Material: window size classes in `AppBreakpoints`; forui: `context.theme.breakpoints`), never literal numbers.
3. Use `LayoutBuilder` locally for widget-level adaptations (e.g., switching a row to a column based on parent constraints). Don't wrap `MaterialApp` or the root navigator in a `LayoutBuilder`, because it rebuilds the whole app on every resize.
4. Don't lock orientation (`SystemChrome.setPreferredOrientations`) unless the user explicitly asks. Locking causes letterboxing on foldables and tablets, and Android large-screen guidelines require both orientations.

**Adapting the layout**
5. **Content width:** For reading/form-style screens, center the body in a `ConstrainedBox` with a max width constant (e.g., `AppSizes.maxContentWidth`) so content doesn't stretch edge-to-edge on wide viewports. Dashboards, tables, maps, and other layouts that should use the full width are exempt.
6. **Navigation:** Switch the navigation pattern by width in one app shell. Use a bottom bar on compact widths and a rail or sidebar on wider ones (the design system skill names the widgets). The destinations and the selected index stay the same in every layout.
7. **Collections:** Long or unbounded lists use `ListView.builder` / `GridView.builder` (or slivers). When items should reflow on wide screens, use `SliverGridDelegateWithMaxCrossAxisExtent` (column count follows the width) instead of picking `crossAxisCount` per breakpoint.
8. **List-detail:** On expanded widths, show list and detail side by side in one screen instead of pushing the detail route. On compact widths, push it.
9. **Keep state across switches:** A breakpoint change must not reset forms, scroll position, or selection. Keep controllers and state above the layout switch (in the state holder or the parent `State`), and reuse the same child widgets in both layouts instead of rebuilding them from scratch.
10. **Sheets & dialogs:** Use bottom sheets for forms and contextual actions on mobile, and centered dialogs on tablet/desktop. Rely on built-in constraints before hand-rolling them: M3 modal sheets are already capped at 640dp, `Dialog`/`FDialog` have default max widths, and theme-level `BottomSheetThemeData`/`DialogThemeData` `constraints` apply app-wide. Adaptive helpers: `FDialog.adaptive` (forui), `Dialog.fullscreen` / `showAdaptiveDialog` (Material).

**Robustness**
11. **Text scaling:** Layouts must survive a large system font (`textScaler` up to 2.0). Don't put text in fixed-height boxes. Let rows wrap or grow, and use `maxLines` + `overflow: TextOverflow.ellipsis` where truncation is acceptable. Never clamp or disable the user's text scale.
12. **Insets:** Respect `SafeArea` / `MediaQuery.paddingOf` for notches and system bars. Forms scroll so the keyboard (`MediaQuery.viewInsetsOf`) never covers the focused field.
13. **Pointer & keyboard (wide/desktop/web):** Interactive widgets show hover and focus states (the design system's components already do, so prefer them over raw `GestureDetector`). Keep focus traversal in a logical order, bind frequent actions with `Shortcuts`/`Actions` where useful, and wrap read-only content in `SelectionArea` on web/desktop. On touch, tap targets are at least 48×48dp.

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

## 5. Strings & Localization
1. If the project has localization set up (`l10n.yaml`, `lib/l10n/*.arb`, a generated `AppLocalizations`), every user-facing string goes through it. Add the key to the template ARB (e.g., `app_en.arb`) with an `@key` description, add it to the other locale files (or tell the user which still need translating), and read it with `AppLocalizations.of(context)` (or the project's `context.l10n` extension).
2. Use ICU placeholders, `plural` (with the required `other` case), and `select` instead of string concatenation or `count == 1 ? ... : ...`. Format dates, numbers, and currency with `intl` using the current locale.
3. Without localization, keep copy in the widget but never build sentences by concatenation. Don't set up localization unless the user asks.
4. Layouts must survive longer translations and right-to-left locales: use `EdgeInsetsDirectional`, `AlignmentDirectional`, and `start`/`end` instead of `left`/`right`.

## 6. Widget Previews
If the project already uses the Flutter Widget Previewer (`@Preview` from `package:flutter/widget_previews.dart`), add a preview when creating a shared or design-system widget. Cover light and dark (`brightness`), a large `textScaleFactor`, and a compact `size`. Reuse the project's custom `Preview` / `MultiPreview` subclasses for theme wrapping. Previews run on the web, so a previewed widget can't depend on `dart:io` or native plugins. Inject those dependencies instead.


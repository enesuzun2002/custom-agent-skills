---
name: premium-design
description: Visual direction for a modern, premium Flutter UI that doesn't look AI-generated: restrained color, typography, spacing, surfaces, motion, states, and copy. Layers on forui-design or material-design.
---

# Premium Design Skill

## Trigger Context
Load this skill when designing or polishing screens, building new UI, or when the user asks for a modern, premium, or more polished look.

> **Prerequisite:** This skill extends `flutter-core-ui` and the project's design system skill (`forui-design` or `material-design`). Their component, token, and API rules still apply; this skill decides how to use them.

**Principle:** Premium comes from restraint and consistency, not decoration. Every color, border, icon, and animation must earn its place. When in doubt, remove it.

## 1. Direction First
Before building screens, define the direction once in `lib/core/theme/` and `lib/core/constants/`, then reuse it everywhere:
- **Accent:** one brand color.
- **Neutrals:** a single neutral ramp for backgrounds, surfaces, borders, and text.
- **Radius scale:** pick one character and keep it: *sharp* (4–8) or *soft* (12–16). Don't mix sharp cards with pill buttons unless the scale says so.
- **Type:** one family (two at most: display + body), with a fixed set of sizes.
- **Density:** compact (data-heavy, desktop) or comfortable (consumer, touch).

Material: `ColorScheme.fromSeed(seedColor: accent, dynamicSchemeVariant: DynamicSchemeVariant.fidelity)` keeps the brand color recognizable; `.neutral` or `.tonalSpot` for calmer UIs. forui: start from `FTheme.neutral` and add the accent through a theme generated with `dart run forui theme create`.

## 2. Color
1. **Neutral-first:** Most of the screen is neutral surfaces and text. The accent appears only on the primary action, selection, focus, and key data (roughly 5–10% of the screen).
2. **One primary action per view:** Other actions use secondary/outline/ghost styles (Material: `OutlinedButton` / `TextButton`; forui: `FButton(variant: .outline / .ghost)`).
3. **No decorative gradients:** No gradient backgrounds, gradient buttons, gradient text, colored glows, or colored shadows. A single subtle gradient is allowed only if it's part of the defined direction (e.g., one hero surface).
4. **Status colors mean status:** Red, green, and amber are only for error, success, and warning, never as decoration or category colors.
5. **Dark mode is designed, not inverted:** Use the theme's surface roles (Material: `surface`, `surfaceContainer*`; forui: `colors.background`, `colors.card`, `colors.muted`) so elevation reads through lightness, not shadows. Check both modes.
6. **Contrast:** Body text meets WCAG AA (4.5:1). Muted text (`onSurfaceVariant` / `colors.mutedForeground`) is for secondary info only, never for primary content or placeholder-only labels.

## 3. Typography
1. **Hierarchy through size and weight, not color or caps:** Use 3–4 text styles per screen. Weights stay in 400–600; reserve 700 for rare emphasis and never use 800–900 or all-caps headings.
2. **Tighten large text:** Display and headline sizes get slightly negative letter spacing (`style.copyWith(letterSpacing: -0.5)` at ~32+); body text keeps the default.
3. **Numbers:** Prices, counters, timers, and table columns use `fontFeatures: [FontFeature.tabularFigures()]` so digits don't jitter. Format with `intl` (`NumberFormat`, `DateFormat`) from `lib/core/utils/`.
4. **Readable lines:** Keep paragraphs within ~60–80 characters per line (the max-width rule from `flutter-core-ui`), and respect the user's text scale. Test at 1.3× and 2.0×.

## 4. Layout & Spacing
1. **4-point scale:** All spacing comes from the spacing constants (4, 8, 12, 16, 24, 32, 48...). Use larger gaps between groups than within them; proximity does the grouping, not boxes.
2. **Don't box everything:** Not every section needs a card. Never nest cards inside cards. Prefer whitespace and a single divider or section header over borders around each group.
3. **Alignment:** Left-align text and content to a shared edge. Center only short, standalone content (empty states, onboarding, confirmation screens).
4. **Lists for data, grids for media:** Use list rows (`ListTile` / `FTile`) for records and settings. Use grids of cards only for visual content (photos, products).
5. **Touch targets:** At least 48×48 dp (Material `kMinInteractiveDimension`; forui `.touch` theme variants), even when the visible element is smaller.

## 5. Surfaces & Depth
1. **Flat with hairlines:** Separate surfaces with a 1px border (Material `outlineVariant`; forui `colors.border`) or a one-step surface color change. At most one subtle elevation level (for floating elements like sheets, menus, and FABs). Material: `CardThemeData(elevation: 0)` with `Card.outlined` / `Card.filled`.
2. **No glassmorphism or blur** unless it's in the defined direction; then use it on one layer only (e.g., a navigation bar).
3. **Concentric radii:** An inner element's radius is the outer radius minus the padding between them, so nested corners look parallel.

## 6. Icons & Imagery
1. **One icon set, one style:** forui: `FLucideIcons`; Material: `Icons.*_outlined` or the `material_symbols_icons` package (pick one style and keep it). Use consistent sizes (e.g., 16/20/24) from constants.
2. **Icons aid scanning:** Use them for navigation, actions, and status, not in front of every label or heading.
3. **No emoji as UI:** Emoji never replace icons, bullets, or status indicators.
4. **Imagery:** Use real content or simple, consistent illustrations. Avoid generic 3D blobs, stock people, and decorative abstract shapes.

## 7. Motion & Feedback
1. **Purposeful and quick:** 150–250 ms for most transitions (up to ~350 ms for large surfaces), `Curves.easeOutCubic` for entering and `Curves.easeInCubic` for exiting. Durations and curves live in `AppDurations` / `AppCurves`.
2. **Animate changes, not arrivals:** Use `AnimatedSwitcher`, `AnimatedSize`, and implicit animations to smooth state changes. Don't bounce, scale, or fade in every element on screen load, and don't stagger-animate whole lists on each refresh.
3. **Respect reduced motion:** When `MediaQuery.disableAnimationsOf(context)` is true, use `Duration.zero` or a plain cross-fade.
4. **Feedback:** Every tappable element has a pressed/hover state (the design system's components already do; keep it on custom widgets via `FTappable` / `InkWell`). Use `HapticFeedback.selectionClick()` for toggles and selection and `HapticFeedback.lightImpact()` for confirmations, sparingly.

## 8. States
Design every state, not just the happy path:
1. **Loading:** Skeletons that match the final layout (neutral `surfaceContainer` / `colors.muted` blocks) for content. Reserve spinners for short actions inside buttons. Keep previous data visible while refreshing.
2. **Empty:** One line on what goes here, one line on why it's useful, and one primary action. A single muted icon at most.
3. **Error:** What happened in plain words, plus a retry or next step. Never show raw exception text.
4. **Optimistic updates:** For quick, reversible actions (like, toggle, reorder), update the UI immediately and roll back on failure.

## 9. Copy
1. **Sentence case** for titles, buttons, and labels ("Save changes", not "Save Changes" or "SAVE").
2. **Specific verbs:** "Create invoice", "Delete 3 files", not "Submit", "OK", or "Continue" when a specific word exists.
3. **Calm tone:** No exclamation marks, "Oops!", "Awesome!", emoji, or filler greetings ("Welcome back! 👋", "Let's get started"). Say what the screen is for.
4. **Concise:** Remove words that don't change meaning. Helper text explains constraints ("At least 8 characters"), not the obvious.

## 10. Anti-Slop Checklist
Before calling a screen done, remove any of these:
- Purple/blue gradients, gradient text, glows, or colored drop shadows.
- Every section wrapped in a rounded card with a shadow; cards inside cards.
- Emoji used as icons or decoration; an icon in front of every heading.
- Centered body text and centered forms on wide screens.
- Several accent colors competing, or rainbow category badges.
- Mixed radii, mixed icon sets, or more than 4 text styles on one screen.
- Bouncy entrance animations on every element.
- Generic copy: "Welcome back!", "Oops! Something went wrong", "Unlock your potential".
- A centered spinner as the only loading state; blank screens for empty data.

## 11. Verify
Run the app and look at each changed screen in light and dark mode, at the smallest phone width and a tablet/desktop width, and at 2.0× text scale. Compare it against the checklist above and fix what fails before reporting the work as done.

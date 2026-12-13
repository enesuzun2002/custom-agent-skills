---
name: flutter-codebase-audit
description: On-demand Flutter codebase audit: duplication, rule violations from the installed skills, dead code, and dependency health, reported by severity before any fix.
---

# Flutter Codebase Audit Skill

## Trigger Context
Load this skill only when the user asks to audit, review, or clean up the codebase (or a feature/folder), find duplicated code, or check it against the project rules. Don't run it while writing features.

## 1. Ground Rules
1. **Report first, fix later:** Don't edit anything during the audit. Present findings, then fix only what the user approves.
2. **Scope:** Audit what the user named (a feature, a folder, a diff). If nothing is named, audit `lib/` and say so. Skip generated files (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `*.gr.dart`) and `build/`.
3. **Evidence only:** Every finding cites `file:line` and is confirmed by reading the code. Drop anything you can't verify, and label uncertain findings as such.

## 2. Tooling Pass
Run these first and fold their output into the findings instead of re-discovering the same issues by hand:
- `flutter analyze` (or `dart analyze`) for errors, warnings, and lints.
- `dart fix --dry-run` for automated migrations (deprecated APIs).
- `flutter pub outdated` for dependencies that are behind or discontinued.

## 3. Duplication
1. **Search by purpose, not only by name:** Look for repeated logic under different names: date/number/currency formatting (`DateFormat(`, `NumberFormat(` outside `lib/core/utils/`), validation and parsing, error-mapping `try/catch` blocks, and near-identical widgets across features (`*Card`, `*Tile`, `*Button`, empty/error/loading states).
2. **Repeated values:** Colors, spacing, durations, and strings repeated as literals instead of tokens/constants.
3. **Copied across features:** The same helper, widget, or model in two `features/*/` folders should move to `lib/core/` (`lib/core/models/` for models, the shared widgets folder for widgets).
4. **Don't force it:** Code that looks alike but changes for different reasons (e.g., two forms that will diverge) is not duplication. Flag it only when one change would have to be made in both places.

## 4. Rule Compliance
Check the rules of the skills installed alongside this one (look in `.claude/skills/`, `.agents/skills/`, or the bundled rules file). Common checks:
- **Architecture:** UI imports (`material.dart`, `material_ui.dart`, `forui.dart`) in `business_logic/`; API/database calls in views; state mutated in place; legacy Riverpod providers (`StateProvider`, `StateNotifierProvider`).
- **Models:** Several models defined in one file (e.g., a `models.dart` holding every shared model); one feature importing another feature's `model/` folder instead of a model in `lib/core/models/`.
- **Widget files:** More than one widget class in a file (besides a widget's own `State`), e.g., a screen file that also defines its extracted sub-widgets or private `_Widget` classes. Each should move to its own file in the feature's widgets folder or the shared widgets folder.
- **UI:** Hardcoded `Colors.*` / hex colors and magic spacing; `MediaQuery.of(context).size`; layout switched on `Platform.is*`, device type, or orientation instead of width; locked orientation; literal breakpoint widths; fixed-height boxes around text (breaks at large text scale); non-builder lists for unbounded data; hardcoded user-facing strings or concatenated sentences when localization is set up; `EdgeInsets.only(left:)`-style values in a localized app that should be directional; Material widgets where the design system (forui) has an equivalent; mixed `material.dart` and `material_ui.dart` imports.
- **Data & routing:** `Navigator.push` for screens; hardcoded route strings; no `errorBuilder` for unknown routes; missing `INTERNET` permission in the main Android manifest; `Dio()` created inside datasources; Hive boxes opened in business logic; more than one `@GenerateAdapters` annotation, or `hive_adapters.g.yaml` not committed.
- **Supabase:** `Supabase.instance` outside `lib/core/`; secret key or credentials in the app; `select()` without explicit columns; public URLs stored instead of object paths.

## 5. Dead Code & Dependencies
1. **Unused code:** Files, classes, providers, and public functions with no references outside their own file (search for the symbol before reporting it). Commented-out code blocks.
2. **Unused packages:** Dependencies in `pubspec.yaml` that no file imports. Dev tools and plugins registered only natively (fonts, launcher icons) are exempt.

## 6. Report Format
Group the findings by severity, most severe first:
- **High:** bugs, security issues (exposed keys, missing auth checks), crashes.
- **Medium:** rule violations and duplication that will cause drift.
- **Low:** style, minor cleanup, outdated-but-working dependencies.

For each finding, give `file:line`, one sentence on what's wrong, and the suggested fix (e.g., "move to `lib/core/utils/date_format.dart` and reuse in both features"). End with a short summary and ask which findings to fix.

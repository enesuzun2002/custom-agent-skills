---
name: flutter-debugging
description: Diagnose and fix Flutter analyzer, runtime, and layout errors, using the Dart MCP server (runtime errors, widget tree, hot reload) when it is configured.
---

# Flutter Debugging Skill

## Trigger Context
Load this skill when fixing analyzer errors or warnings, an exception or stack trace, a red/grey error screen, overflow stripes, or a "works on phone, breaks on tablet" layout bug. Also load it after editing `lib/` while an app is running.

## 1. Tools
1. **Dart MCP server** (`dart mcp-server`, set up by `install.sh`): if its tools are available, use them before shell commands. Use them to analyze files, apply `dart fix` and `dart format`, run tests, list or launch running apps, read runtime errors, inspect the widget tree, and hot reload or hot restart. Exact tool names vary by SDK version, so pick them from the tool list.
2. **No MCP:** Use `flutter analyze`, `dart fix --dry-run` / `--apply`, `flutter test`, and the console output of `flutter run`.

## 2. Static Analysis Loop
1. Run the analyzer on the files you changed (or the whole project before finishing). Fix errors first, then warnings, then infos.
2. Preview `dart fix --dry-run`, then `--apply` for deprecations and lint fixes. Review the diff. Don't apply fixes blindly to generated files.
3. Fix the remaining issues by hand:
   - **Nullable receiver:** Decide whether the value can really be null. If it can, handle it with `?.`, `??`, or an early return. Use `!` or `late` only when initialization is guaranteed, and never just to silence the analyzer.
   - **`List<dynamic>` / type mismatches:** Add the type at the source (`<Item>[]`, typed `fromJson`) instead of casting at the use site.
   - **Non-exhaustive `switch` on a `sealed` type:** Handle the new case. Don't add `default`/`_`.
   - **Errors in generated files:** Fix the annotated source and rerun `dart run build_runner build --delete-conflicting-outputs`.
4. Don't add `// ignore:` comments or relax `analysis_options.yaml` to get a clean run unless the user asks for it. When a suppression is justified, scope it to one diagnostic code on one line (`// ignore: code`) and add a short reason.
5. **Baseline config** (when setting up a project or when asked): `include: package:flutter_lints/flutter.yaml` (or a stricter set such as `very_good_analysis` if the project already uses one); `analyzer: language:` with `strict-casts`, `strict-inference`, `strict-raw-types: true`; `analyzer: exclude:` for `**/*.g.dart`, `**/*.freezed.dart`, `**/*.mocks.dart`; and `formatter: trailing_commas: preserve` if the team relies on trailing commas for layout. Turning on strict modes in an existing project can produce many errors. Propose it and report the error count before applying it.

## 3. Runtime Errors
1. Get the real error: runtime errors from the MCP server, or the first exception in the console. Ignore follow-on noise ("RenderBox was not laid out", repeated rebuild errors) and find the first `══╡ EXCEPTION` block.
2. Find the first stack frame in `package:<this_app>/`. That is the line to fix, not the framework frame above it.
3. Fix the cause, not the symptom. Don't wrap failing code in `try/catch` to hide it. Catch `Exception` subtypes at the layer the architecture skill says (the datasource catches raw errors, the service maps them, the state holder exposes them). Never catch `Error` (`TypeError`, `StateError`, `RangeError`), because it signals a bug.
4. Common causes:
   - **`setState()` / `ref` used after dispose:** Check `mounted` (or `ref.mounted` on Riverpod 3) after each `await`, or move the async work out of the widget.
   - **`BuildContext` across async gaps:** Read what you need from `context` before the `await`, or check `context.mounted` after it.
   - **`ProviderNotFound` / `Get.find` failed:** The dependency isn't registered for that scope. Fix the registration (`ProviderScope`, bindings) rather than creating the instance inline.
   - **Hive `HiveError` / box not open:** The box must be opened during startup, before the first read.
5. Verify: hot reload (or hot restart, see Section 5), reproduce the steps, and confirm the error is gone and no new one appears.

## 4. Layout Errors
Constraints go down, sizes go up, and the parent sets the position. Match the first error:

| Error | Cause | Fix |
|---|---|---|
| `Vertical viewport was given unbounded height` | `ListView`/`GridView` inside a `Column` or another scroll view | Wrap it in `Expanded`, give it a bounded height, or use slivers (`CustomScrollView`). Use `shrinkWrap` only for short lists. |
| `InputDecorator ... unbounded width` | `TextField` directly in a `Row` | Wrap it in `Expanded` / `Flexible` |
| `RenderFlex overflowed by N pixels` | Row/Column children are wider or taller than the space | Use `Expanded`/`Flexible` for flexible children, `overflow: TextOverflow.ellipsis` for text, `Wrap` for chips, and a scroll view for forms (it also covers the keyboard) |
| `Incorrect use of ParentDataWidget` | `Expanded`/`Flexible` not a direct child of a `Flex`, or `Positioned` not a direct child of a `Stack` | Move it to be the direct child |
| `BoxConstraints forces an infinite width/height` | `double.infinity` size inside an unbounded parent | Constrain the parent, or use `Expanded` instead of the infinite size |

Rules:
1. Fix layouts with constraints, not magic numbers. Don't hardcode a height so the overflow disappears on one device. Use the design tokens and breakpoints from `flutter-core-ui`.
2. Check the result at a phone width and a wide width, and with the keyboard open on form screens. With MCP, inspect the widget tree to confirm the constraints you expect.

## 5. Hot Reload After Edits
When an app is running (check with the MCP server's running-apps/DTD tool) and you edit `.dart` files under `lib/`:
1. **Hot reload** after changes to `build` methods, widget trees, or ordinary methods.
2. **Hot restart** after changes to `main()`, `initState`, global/static state, provider or binding registration, enums, generic type signatures, or a class's superclass or fields. Hot reload doesn't apply these.
3. **Skip** for comment- or whitespace-only edits and for files outside `lib/` (`test/`, `integration_test/`, `tool/`).
4. Read the runtime errors after the reload. A successful reload doesn't mean the screen works.

## 6. Dependency Resolution Errors
When `flutter pub get` fails with "version solving failed" or a package is retracted:
1. Read the solver output. It names the two constraints that conflict. Run `flutter pub deps` / `flutter pub outdated` to see who depends on what (columns: Current = lockfile, Upgradable = allowed by `pubspec.yaml`, Resolvable = newest that fits with everything else, Latest = newest published).
2. Fix the constraint, not the lockfile: bump the direct dependency to its Resolvable version (keep caret syntax, `^x.y.z`), or upgrade the package that pins the shared transitive dependency. Use `dependency_overrides` only as a temporary, commented workaround, and tell the user.
3. Never delete the whole `pubspec.lock`, because that upgrades every package at once. To unlock one package, run `flutter pub upgrade <package>` or remove only its block from the lockfile, then run `flutter pub get`.
4. After any upgrade: run `dart fix --dry-run`, the analyzer, and the tests, and fix breaking API changes before finishing. `flutter pub upgrade --tighten` raises lower bounds to the resolved versions. Use it after an intentional upgrade.


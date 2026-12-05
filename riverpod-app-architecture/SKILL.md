---
name: riverpod-app-architecture
description: Riverpod 3 + freezed 3. Enforces the 3-tier Riverpod architecture, strict layer separation, SRP, and dedicated State models.
---

# Riverpod Architecture & State Skill

## Trigger Context

Load this skill when the user asks to create a new feature, scaffold folders, write business logic, implement state management, or structure data flow.

## 1. Directory Structure (Feature-First)

Follow this directory structure. Group files by feature, not by type.

    lib/
    ├── core/                   # App-wide shared resources
    │   ├── api/                # Dio client setup, base endpoints, global interceptors
    │   ├── routing/            # GoRouter configuration and route definitions
    │   ├── theme/              # Colors, typography, global ThemeData
    │   ├── constants/          # Design tokens and app-wide constants
    │   ├── models/             # Models shared by 2+ features (freezed)
    │   ├── storage/            # Hive CE setup, box providers, hive_adapters.dart
    │   └── utils/              # Helper functions and extensions
    │
    └── features/               # All distinct areas of the app
        └── feature_name/
            ├── business_logic/ # 3-Tier logic: Datasources, Services, and Notifiers
            │   ├── feature_datasource.dart
            │   ├── feature_service.dart
            │   └── feature_notifier.dart
            ├── model/          # Data models, DTOs, and State Models (freezed / json_serializable)
            │   ├── feature_model.dart
            │   └── feature_state.dart  # Dedicated state model for the notifier
            └── view/           # UI components, screens, and widgets
                ├── feature_screen.dart
                └── widgets/
                    └── feature_specific_widget.dart

## 2. Architectural Rules

1. **Feature-First Structure:** All new domains must be created in `lib/features/<feature_name>/`.
2. **Directory Enforcement:** Inside the feature, use `business_logic/`, `model/`, and `view/`. Screens go directly in `view/`; every widget extracted from a screen gets its own file in `view/widgets/` (see `flutter-core-ui`).
3. **Model Placement:** Models and State models live in the feature's `model/` folder. When a second feature needs a model (e.g., `User`), move it to `lib/core/models/` instead of copying it or importing across features. State models always stay with their feature.
4. **One model per file:** Each model gets its own file named after it (`User` → `user.dart`, with its `part` files). Never collect models into a single `models.dart` / `shared_models.dart` file. Only a sealed union's variants, or a small enum used by that model alone, may share its file. A barrel file that only `export`s model files is fine if the project already uses barrels.
5. **Layer Separation:**
   - The `view` layer must not make direct API calls or contain business logic.
   - The `business_logic` layer must not import Flutter UI libraries (`material.dart`, `material_ui.dart`, `forui.dart`). It should be purely Dart logic.

## 3. State Management (Riverpod) Data Flow

Data and logic flow through a 3-tier provider architecture inside `business_logic/`. For features with no external I/O (e.g., a local UI toggle), skip the Datasource and Service tiers and use a Notifier alone.

1. **Datasource (Provider):** Responsible ONLY for raw external data operations (e.g., making Dio HTTP calls). Returns raw data or basic DTOs.
2. **Service (Provider):** The middleman. Responsible for orchestrating data. It calls the Datasource, handles local caching (via Hive CE), maps raw data into strict domain models (`@freezed`), and handles backend updates.
3. **Notifier (Provider) & State Models:** The UI state manager.
   - The Notifier watches/reads the Service provider.
   - Expose Notifier data through a dedicated **State model** (e.g., `FeatureState`) defined in `model/feature_state.dart`.
   - Prefer a State model over loose primitives once a notifier holds more than one value; a single `bool`/`int` notifier is fine. Use `AsyncValue<FeatureState>` (via `AsyncNotifier`) for asynchronous state.

### Riverpod 3 Rules
Verified against riverpod 3.4 and freezed 3.2. If the project pins older versions, check `pubspec.lock` and read the installed source.

- **Notifiers only:** Use `Notifier`/`AsyncNotifier` (or `@riverpod` codegen; follow whichever style the project already uses). `StateProvider`, `StateNotifierProvider`, and `ChangeNotifierProvider` are legacy (only importable from `legacy.dart`); don't use them in new code. `FamilyNotifier` was removed: pass family arguments through the notifier's constructor (or codegen parameters).
- **Check `ref.mounted` after `await`:** Notifiers can be disposed or rebuilt mid-call. After every `await` in a notifier method, `if (!ref.mounted) return;` before touching `state`.
- **Reading `AsyncValue`:** Prefer `switch` pattern matching (`AsyncData(:final value)`, `AsyncError(:final error)`, `AsyncLoading()`); `.when` still works. `.value` returns `null` while in error, and `valueOrNull` no longer exists.
- **Errors:** Errors rethrown through `ref.watch`/`ref.read` arrive wrapped in `ProviderException`. Unwrap it before matching on domain exceptions.
- **Retry:** Failed providers retry automatically. Configure via `ProviderScope(retry: ...)` or per provider; disable it for errors that won't recover (e.g., validation).
- **Experimental:** Mutations (`riverpod/experimental/mutation.dart`) and offline persistence (`experimental/persist.dart`) are opt-in and unstable. Use them only if the project already does.

## 4. Core Coding Principles

1. **Single Responsibility Principle (SRP):**
   - A `Notifier` manages exactly one piece of UI state through its State model.
   - A `Service` manages business rules, caching, and model parsing for a domain.
   - A `Datasource` handles network/database I/O for a domain.
2. **Dependency Injection:**
   - Don't create singletons or instantiate services, datasources, or clients directly. Expose them as Riverpod providers. (Models and state objects are constructed normally.)
   - **Chain them:** `Notifier` depends on `Service`. `Service` depends on `Datasource`. `Datasource` depends on core clients (like a `dioProvider`).
3. **Immutability First:**
   - Never mutate state in place.
   - All state classes (`FeatureState`) and data models use `@freezed`. In freezed 3, declare them as `abstract class FeatureState with _$FeatureState` (or `sealed class` for unions).
   - Always use `.copyWith()` to emit new state instances from the Notifier.
4. **Error Handling & Propagation:**
   - Catch raw exceptions (e.g., Dio exceptions) in the **Datasource** layer.
   - The **Service** layer maps these to custom domain-specific exceptions.
   - The **Notifier** layer catches domain exceptions and safely updates the `AsyncValue.error` state. Do not leave raw `try/catch` blocks that just `print()` to the console.
5. **Reuse before writing (DRY):** Before adding a helper, extension, model, or provider, search `lib/core/utils/`, `lib/core/api/`, and the other features' `business_logic/` and `model/` folders for one that already does the job, and reuse or extend it. If the same parsing or validation logic would appear twice, extract it into a pure function in `lib/core/utils/`. If a second feature needs a feature-local helper, move it to `lib/core/` instead of copying it.
6. **Class Modifiers & `package:meta`:** Let the compiler catch mistakes.
   - **`sealed` for closed sets:** Use a `sealed class` (freezed union or hand-written) for any fixed set of cases: domain exceptions (`sealed class AuthException implements Exception`), service results, and multi-variant states. Consume them with an exhaustive `switch` and no `default`/`_` case, so adding a variant breaks the build everywhere it is unhandled.
   - **Hand-written value classes** (anything not generated by freezed): mark them `@immutable` with only `final` fields, declare them `final class`, and put `@useResult` on `copyWith` so a discarded copy is flagged.
   - **freezed classes:** Keep only `abstract` / `sealed`. Don't add `final`, `base`, or `interface`.
   - **Keep mockable classes open:** Don't mark Datasources, Services, or Notifiers `final`/`base`. Tests mock them with `implements` and override notifiers by subclassing.
   - **Annotate result-bearing APIs:** Put `@useResult` on Service methods whose return value must be handled (e.g., a result or validation object).
   - **Shared base classes only:** Use `interface class` (implement, never extend) for contracts and `base class` (must inherit the implementation) in reusable base classes under `lib/core/`. Mark lifecycle overrides that subclasses must chain `@mustCallSuper`, and members meant only for subclasses `@protected`. In ordinary feature code prefer `_private` members over `@protected`. Don't use `mixin class`.

## 5. Business Logic Placement

Keep business logic and calculations out of UI widgets (`view/`) and Notifier classes. Choose the location by data dependencies:

1. **Pure Domain Logic (Level 1):** If the calculation _only_ requires data that already exists inside a specific model (e.g., checking if a `TimeOfDay` falls within a worker's `shiftStart` and `shiftEnd`), write it as a custom method or getter directly inside the `@freezed` model class in the `model/` directory. Adding members requires a private constructor: `const FeatureModel._();`.
2. **Reusable Pure Functions (Level 2):** If the logic is a complex mathematical, formatting, or date-time calculation that does not rely on application state, write it as a pure function or extension method inside `lib/core/utils/` so it can be independently tested and reused.
3. **Stateful Business Rules (Level 3):** If the logic requires external context, database reads, or comparing multiple pieces of state (e.g., checking the database for a worker's active assignments to determine real-time availability), place it in the **Service** provider layer. The Service must inject the required Datasources, perform the calculation, and return the resolved data to the Notifier.

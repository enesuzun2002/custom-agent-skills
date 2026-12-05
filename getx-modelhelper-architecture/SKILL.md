---
name: getx-modelhelper-architecture
description: Enforces the 3-tier GetX/ModelHelper architecture, strict layer separation, SRP, and focus_core reuse.
---

# GetX & ModelHelper Architecture Skill

## Trigger Context

Load this skill when the user asks to create a new feature, scaffold folders, write business logic, implement state management (using GetX and ModelHelper), or structure data flow in the WorkAppy codebase.

> **Version note:** Written for `get` 4.7.x. `get` 5 changes APIs and has not been verified; check `pubspec.lock` and read the installed source if the project uses it.

---

## 1. Directory Structure (Feature-First)

Follow this directory structure. Group files by feature under the `features/` directory rather than by type.

    lib/
    ├── core/                   # App-wide shared resources (routing, themes, global utils)
    │   └── models/             # Models shared by 2+ features
    └── product/
        ├── controller/         # AppController (holds global ModelHelper instances)
        └── features/           # All distinct areas of the app
            └── feature_name/
                ├── business_logic/ # Controllers, Models, and DB Services
                │   ├── feature_controller.dart
                │   ├── feature_model.dart
                │   └── feature_helper.dart
                ├── screens/        # UI Screen views
                │   └── feature_screen.dart
                ├── widgets/        # Feature-specific UI components
                │   └── feature_specific_widget.dart
                └── utils/          # Local utilities and helpers

---

## 2. Architectural Rules

1. **Feature-First Structure:** All new domains must be created in `lib/product/features/<feature_name>/`.
2. **Directory Enforcement:** Inside the feature, separate directories into `business_logic/`, `screens/`, `widgets/`, and `utils/`. Every widget extracted from a screen gets its own file in the feature's `widgets/` folder, never inside the screen file (see `flutter-core-ui`).
3. **Strict Layer Separation:**
   - **View Layer (`screens/`, `widgets/`):** Must NEVER make direct database/Firebase calls or contain core business logic. It reads state from the GetX Controller and registers callbacks.
   - **Business Logic Layer (`business_logic/`):** Must NEVER import heavy UI libraries (`material.dart`, `material_ui.dart`, `forui.dart`). It should rely on pure Dart logic and GetX controllers/state management.

---

## 3. State Management (GetX & ModelHelper) Data Flow

Data and logic flow through a strict 3-tier architecture:

1. **Database Layer (Firestore/Hive via `DbService` & `ModelHelper`):**
   - All collection caching and real-time syncing are managed by `ModelHelper<T extends DatabaseModel>`.
   - `ModelHelper` instances are declared and managed centrally inside `AppController` to listen to Firestore changes and cache them locally using `Hive`.
2. **Controller Layer (`GetxController`):**
   - The feature controller (e.g., `FeatureController`) manages the state of a specific screen/feature.
   - It retrieves/references the `ModelHelper` collections from `AppController`.
   - **CRITICAL:** When initializing data in `onInit()`, the controller must wait for database synchronization using `awaitDataInitialization()` on the `ModelHelper` instance:
     ```dart
     await appController.myFeatureCollection.awaitDataInitialization();
     ```
   - It exposes state variables (observables or normal variables) and calls `update()` to notify views of changes.
3. **Model Layer (`DatabaseModel`):**
   - All data entities must implement `DatabaseModel` from `package:focus_core/utils/services/db/db_service.dart`.
   - Models must contain standard `toMap()`, `fromMap()`, and `copyWith()` methods for serialization.
   - **Shared models:** Models live in their feature's `business_logic/`. When a second feature needs a model, move it to `lib/core/models/` instead of copying it or importing across features.
   - **One model per file:** Each model gets its own file named after it (`User` → `user.dart`). Never collect models into a single `models.dart` / `shared_models.dart` file. Only a sealed union's variants, or a small enum used by that model alone, may share its file. A barrel file that only `export`s model files is fine if the project already uses barrels.

---

## 4. Focus Core Integration (Do Not Re-invent)

Always check and reuse components, utilities, and widgets defined in `focus_core`. Do not write custom implementations for things that are already present in `focus_core`:

- **State & Syncing:**
  - `ModelHelper<T extends DatabaseModel>` (`package:focus_core/utils/helpers/model_helper.dart`) - For collections syncing and cached watchers.
  - `DbService<T>` (`package:focus_core/utils/services/db/db_service.dart`) - For raw DB services and queries.
- **Feedback & Logging:**
  - `MySnackBar` (`package:focus_core/widgets/snackbar/my_snackbar_get.dart`) - Use for showing success, warning, or error snackbars.
  - `MyLogger` (`package:focus_core/utils/logger.dart`) - Use for structured log logging (`MyLogger.log(...)`).
- **UI Form Elements & Layouts:**
  - `ModernFormLayout` (`package:focus_core/widgets/layout/modern_form_layout.dart`) - Core form wrapper with title, icon, and onSave callback.
  - `MyDropDownField<T>` (`package:focus_core/widgets/form/dropdown.dart`) - Custom dropdown selector.
  - `MyDropdownSearchMultiSelection<T>` (`package:focus_core/widgets/form/dropdown_search_multi_selection.dart`) - Multi-select search dropdown.
- **Collection Helpers:**
  - `ListHelper` (`package:focus_core/utils/helpers/list_helper.dart`) - For safely converting dynamic lists to typed lists.

---

## 5. Core Coding Principles

1. **Single Responsibility Principle (SRP):**
   - A `GetxController` manages exactly one screen or logical feature state.
   - A Model defines the schema and parsing logic.
   - `ModelHelper` handles local/remote sync.
2. **Dependency Injection:**
   - Use `Get.find<AppController>()` to access global data collections and the current active user.
   - Avoid creating global Singletons; rely on GetX registration or service providers.
3. **Error Handling & Propagation:**
   - Wrap Firestore/caching operations in `try-catch` blocks.
   - Log errors via `MyLogger.log(...)`.
   - Inform the user of issues using `MySnackBar.showErrorMessage(message: ...)`.
4. **Reuse before writing (DRY):** Before adding a helper, widget, or model, search `focus_core` (section 4), `lib/core/`, and the other features' `business_logic/`, `widgets/`, and `utils/` folders, and reuse or extend what exists. If a second feature needs a feature-local helper, move it to `lib/core/utils/` instead of copying it.
5. **Class Modifiers & `package:meta`:** Let the compiler catch mistakes.
   - **`DatabaseModel` classes:** Mark them `@immutable` with only `final` fields, declare them `final class`, and put `@useResult` on `copyWith` so `model.copyWith(...)` without using the result is flagged.
   - **`sealed` for closed sets:** Use a `sealed class` for any fixed set of cases: domain errors, operation results, multi-variant screen states. Consume them with an exhaustive `switch` and no `default`/`_` case, so adding a variant breaks the build everywhere it is unhandled.
   - **Keep mockable classes open:** Don't mark controllers, `DbService` wrappers, or other classes tests replace `final`/`base`.
   - **Annotate result-bearing APIs:** Put `@useResult` on methods whose return value must be handled (e.g., a result or validation object).
   - **Shared base classes only** (`lib/core/`, `focus_core`): Use `interface class` for contracts and `base class` when subclasses must inherit the implementation. Mark lifecycle overrides that subclasses must chain `@mustCallSuper`, and members meant only for subclasses `@protected`. In ordinary feature code prefer `_private` members over `@protected`. Don't use `mixin class`.

---

## 6. Business Logic Placement

Choose the location by data dependencies:

1. **Pure Domain Logic (Level 1):** Write domain-specific functions (e.g. calculation getters, validation rules, state evaluation helper getters) inside a class extension in `business_logic/<feature>_model.dart` (e.g., `extension FeatureExt on FeatureModel`).
2. **Reusable Pure Functions (Level 2):** Write date-time converters, numeric formatting, and independent algorithms as static methods in a feature-level utility class in `utils/` or app-level `core/utils/`.
3. **Stateful Business Rules (Level 3):** Put calculations requiring external databases, GetX controller lifecycle management, context lookup, or multiple controllers' states directly inside the GetX Controller class.

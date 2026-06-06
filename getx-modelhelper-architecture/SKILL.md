---
name: getx-modelhelper-architecture
description: Enforces the 3-tier GetX/ModelHelper architecture, strict layer separation, SRP, and focus_core reuse.
---

# GetX & ModelHelper Architecture Skill

## Trigger Context

Load this skill when the user asks to create a new feature, scaffold folders, write business logic, implement state management (using GetX and ModelHelper), or structure data flow in the WorkAppy codebase.

---

## 1. Directory Structure (Feature-First)

Strictly follow this directory structure. Group files by feature under the `features/` directory rather than by type.

    lib/
    ├── core/                   # App-wide shared resources (routing, themes, global utils)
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
2. **Directory Enforcement:** Inside the feature, strictly separate directories into `business_logic/`, `screens/`, `widgets/`, and `utils/`.
3. **Strict Layer Separation:**
   - **View Layer (`screens/`, `widgets/`):** Must NEVER make direct database/Firebase calls or contain core business logic. It reads state from the GetX Controller and registers callbacks.
   - **Business Logic Layer (`business_logic/`):** Must NEVER import heavy UI libraries (`material.dart`, `forui.dart`). It should rely on pure Dart logic and GetX controllers/state management.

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
4. **DRY (Don't Repeat Yourself):** Re-use global list processing extensions and `focus_core` libraries.

---

## 6. Business Logic Placement (Strict)

Logic placement is determined strictly by its data dependencies:

1. **Pure Domain Logic (Level 1):** Write domain-specific functions (e.g. calculation getters, validation rules, state evaluation helper getters) inside a class extension in `business_logic/<feature>_model.dart` (e.g., `extension FeatureExt on FeatureModel`).
2. **Reusable Pure Functions (Level 2):** Write date-time converters, numeric formatting, and independent algorithms as static methods in a feature-level utility class in `utils/` or app-level `core/utils/`.
3. **Stateful Business Rules (Level 3):** Put calculations requiring external databases, GetX controller lifecycle management, context lookup, or multiple controllers' states directly inside the GetX Controller class.

---

## 7. Naming & Syntax Conventions

1. **Files & Folders:** Always use `snake_case` (e.g., `feature_controller.dart`, `feature_screen.dart`).
2. **Classes & Enums:** Always use `PascalCase` (e.g., `FeatureController`, `FeatureModel`).
3. **Variables & Functions:** Always use `camelCase` (e.g., `loadFeatureData`).
4. **Early Returns:** Keep nested statements shallow by returning early upon invalid condition checks.

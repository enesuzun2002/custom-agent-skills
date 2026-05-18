---
name: riverpod-app-architecture
description: Enforces the 3-tier Riverpod architecture, strict layer separation, SRP, and dedicated State models.
---

# Riverpod Architecture & State Skill

## Trigger Context

Load this skill when the user asks to create a new feature, scaffold folders, write business logic, implement state management, or structure data flow.

## 1. Directory Structure (Feature-First)

Strictly follow this directory structure. Group files by feature, not by type.

    lib/
    ├── core/                   # App-wide shared resources
    │   ├── api/                # Dio client setup, base endpoints, global interceptors
    │   ├── routing/            # GoRouter configuration and route definitions
    │   ├── theme/              # Colors, typography, global ThemeData
    │   └── utils/              # Helper functions, extensions, constants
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
2. **Directory Enforcement:** Inside the feature, strictly use `business_logic/`, `model/`, and `view/` (with an optional `view/widgets/`).
3. **Strict Layer Separation:**
   - The `view` layer must NEVER make direct API calls or contain business logic.
   - The `business_logic` layer must NEVER import Flutter UI libraries (`material.dart`, `forui.dart`). It should be purely Dart logic.

## 3. State Management (Riverpod) Data Flow

Data and logic must flow through a strict 3-tier provider architecture inside `business_logic/`:

1. **Datasource (Provider):** Responsible ONLY for raw external data operations (e.g., making Dio HTTP calls). Returns raw data or basic DTOs.
2. **Service (Provider):** The middleman. Responsible for orchestrating data. It calls the Datasource, handles local caching (via Hive CE), maps raw data into strict domain models (`@freezed`), and handles backend updates.
3. **Notifier (Provider) & State Models:** The UI state manager.
   - The Notifier watches/reads the Service provider.
   - **CRITICAL:** Data from the Notifier MUST be saved and exposed via a dedicated **State model** (e.g., `FeatureState`) defined in `model/feature_state.dart`.
   - Do not expose raw primitives. Use `AsyncValue<FeatureState>` for asynchronous operations to handle loading/error/data states natively.

## 4. Core Coding Principles

1. **Single Responsibility Principle (SRP):**
   - A `Notifier` manages exactly one piece of UI state through its State model.
   - A `Service` manages business rules, caching, and model parsing for a domain.
   - A `Datasource` handles network/database I/O for a domain.
2. **Dependency Injection:**
   - Never use Singletons or instantiate classes directly.
   - All layers MUST be implemented as Riverpod providers.
   - **Chain them:** `Notifier` depends on `Service`. `Service` depends on `Datasource`. `Datasource` depends on core clients (like a `dioProvider`).
3. **Immutability First:**
   - State must NEVER be mutated directly.
   - All state classes (`FeatureState`) and data models must use the `@freezed` package.
   - Always use `.copyWith()` to emit new state instances from the Notifier.
4. **Error Handling & Propagation:**
   - Catch raw exceptions (e.g., Dio exceptions) in the **Datasource** layer.
   - The **Service** layer maps these to custom domain-specific exceptions.
   - The **Notifier** layer catches domain exceptions and safely updates the `AsyncValue.error` state. Do not leave raw `try/catch` blocks that just `print()` to the console.
5. **DRY (Don't Repeat Yourself):** If you are writing the same data-parsing logic or validation logic twice, extract it into a pure function in `lib/core/utils/`.

## 5. Naming & Syntax Conventions

1. **Files & Folders:** Always use `snake_case` (e.g., `user_profile_screen.dart`, `auth_state.dart`).
2. **Classes & Enums:** Always use `PascalCase` (e.g., `UserProfileScreen`, `AuthState`).
3. **Variables & Functions:** Always use `camelCase` (e.g., `fetchUserData`).
4. **Prefer Early Returns:** Avoid deep nesting (arrowhead anti-pattern). Check for invalid conditions and `return` early.

## 6. Business Logic Placement (Strict)

**CRITICAL RULE:** You must never place business logic or calculations directly inside UI widgets (`view/`) or Notifier classes. Logic placement is strictly determined by its data dependencies:

1. **Pure Domain Logic (Level 1):** If the calculation _only_ requires data that already exists inside a specific model (e.g., checking if a `TimeOfDay` falls within a worker's `shiftStart` and `shiftEnd`), write it as a custom method or getter directly inside the `@freezed` model class in the `model/` directory.
2. **Reusable Pure Functions (Level 2):** If the logic is a complex mathematical, formatting, or date-time calculation that does not rely on application state, write it as a pure function or extension method inside `lib/core/utils/` so it can be independently tested and reused.
3. **Stateful Business Rules (Level 3):** If the logic requires external context, database reads, or comparing multiple pieces of state (e.g., checking the database for a worker's active assignments to determine real-time availability), it MUST be placed in the **Service** provider layer. The Service must inject the required Datasources, perform the calculation, and return the resolved data to the Notifier.

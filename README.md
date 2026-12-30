# Custom Flutter AI Coding Skills 🚀

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-02569B?style=for-the-badge)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/Routing-GoRouter-005C9E?style=for-the-badge)](https://pub.dev/packages/go_router)
[![ForUI](https://img.shields.io/badge/UI_System-ForUI-FF5A5F?style=for-the-badge)](https://pub.dev/packages/forui)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

A high-performance, production-grade library of **Custom AI Coding Skills** tailored specifically for Flutter development. These skills enforce modularity, absolute separation of concerns, modern declarative routing, rigorous networking standards, beautiful UI design tokens, and clean git commit conventions when using AI coding assistants like **Claude Code, Codex, OpenCode, Antigravity, Cursor, Windsurf, Cline, Roo Code, or GitHub Copilot**.

---

## 📖 Table of Contents

- [🧠 What is What? (The Skills Explained)](#-what-is-what-the-skills-explained)
  - [1. Riverpod App Architecture](#1-riverpod-app-architecture)
  - [2. GetX & ModelHelper Architecture](#2-getx--modelhelper-architecture)
  - [3. Flutter Core UI Baseline](#3-flutter-core-ui-baseline)
  - [4. ForUI UI & Design System](#4-forui-ui--design-system)
  - [5. Material UI & Responsive Design (Material 3)](#5-material-ui--responsive-design-material-3)
  - [6. Data, Routing & Networking (GoRouter, Dio, Hive)](#6-data-routing--networking-gorouter-dio-hive)
  - [7. Git Commit Standards](#7-git-commit-standards)
  - [8. Token Efficiency & Command Wrapping](#8-token-efficiency--command-wrapping)
  - [9. Flutter Hooks & Hooks Riverpod](#9-flutter-hooks--hooks-riverpod)
  - [10. Supabase Backend](#10-supabase-backend)
  - [11. Codebase Audit](#11-codebase-audit)
  - [12. Premium Design Direction](#12-premium-design-direction)
  - [13. Claude Orchestration](#13-claude-orchestration)
  - [14. Testing](#14-testing)
  - [15. Debugging](#15-debugging)
  - [16. External CLI Subagents](#16-external-cli-subagents)
- [📦 Installation & Usage](#-installation--usage)
  - [Method A: Automatic Installation (Recommended)](#method-a-automatic-installation-recommended)
  - [Method B: Manual Installation](#method-b-manual-installation)
    - [Antigravity IDE, Codex & Agentic Workspace (`.agents/skills/`)](#antigravity-ide-codex--agentic-workspace-agentsskills)
    - [Cursor IDE (`.cursorrules`)](#cursor-ide-cursorrules)
    - [Windsurf IDE (`.windsurfrules`)](#windsurf-ide-windsurfrules)
    - [Cline & Roo Code (`.clinerules`)](#cline--roo-code-clinerules)
    - [GitHub Copilot Custom Instructions](#github-copilot-custom-instructions)
- [🚫 Generated Code Exclusions](#-generated-code-exclusions)
- [🛠️ Dart MCP Server & Format Hook](#️-dart-mcp-server--format-hook)
- [🤝 Contributing & Customization](#-contributing--customization)

---

## 🧠 What is What? (The Skills Explained)

Each directory in this repository represents a discrete, specialized skill designed to govern a particular aspect of Flutter development. Below is a detailed breakdown of each skill's rules, triggers, and architectural influence.

### 1. Riverpod App Architecture
* **Directory**: [`riverpod-app-architecture`](riverpod-app-architecture)
* **Trigger Context**: Automatically loaded when creating new features, scaffolding folder structures, writing business logic, implementing state management, or designing data flows.
* **Core Philosophy**: Enforces a strict, feature-first **3-Tier Architecture** (View ➡️ Service ➡️ Datasource) driven entirely by Riverpod dependency injection and immutable models.
* **Key Guidelines**:
  - **Feature-First Structure**: Group files by feature (e.g., `features/authentication/...`), never by type (e.g., placing all models in a global folder). Only models shared by 2+ features move to `lib/core/models/`, one model per file (never a single `models.dart` holding them all).
  - **Strict Layer Separation**:
    - **View Layer**: Purely reactive UI (`ConsumerWidget` or `ConsumerStatefulWidget`). Never contains business logic, calculations, or direct API calls.
    - **Business Logic Layer**: Pure Dart logic. Strictly forbidden from importing Flutter UI libraries (`material.dart`, `material_ui.dart`, `forui.dart`).
    - **Model Layer**: Immutable data models, DTOs, and state definitions (using `@freezed` and `json_serializable`).
  - **Data Flow (The 3 Tiers)**:
    1. *Datasource*: Fetches raw data from external APIs (Dio) or local stores (Hive).
    2. *Service*: The orchestrator. Handles local caching, maps raw DTOs into domain models, and manages mutations.
    3. *Notifier & State Models*: Governs active UI state using dedicated `@freezed` state models exposed via `AsyncValue<FeatureState>`.
  - **No Direct Singletons**: Every dependency must be chained using Riverpod providers (e.g., `Notifier` watches `Service`, which watches `Datasource`).
  - **Riverpod 3 / freezed 3**: `Notifier`/`AsyncNotifier` only (no legacy `StateProvider`/`StateNotifierProvider`), `ref.mounted` checks after `await`, `switch` on `AsyncValue`, and `abstract`/`sealed` freezed classes with `const X._()` when adding methods.
  - **Class Modifiers & `package:meta`**: `sealed` for closed sets (exceptions, results, states) with exhaustive `switch`; hand-written value classes are `@immutable` `final class` with `@useResult` on `copyWith`; mockable Datasources/Services/Notifiers stay open; `interface`/`base`/`@protected`/`@mustCallSuper` only in shared base classes.

---

### 2. GetX & ModelHelper Architecture
* **Directory**: [`getx-modelhelper-architecture`](getx-modelhelper-architecture)
* **Trigger Context**: Activated when creating a new feature, scaffolding folders, writing business logic, implementing state management, or structuring data flow inside a GetX and ModelHelper project.
* **Core Philosophy**: Enforces a strict 3-tier architecture separating the View, Controller (GetX), and Model/Database layers, with structured syncing managed by ModelHelper collections.
* **Key Guidelines**:
  - **Feature-First Structure**: All files grouped by feature in `lib/product/features/<feature_name>/` containing strictly separated `business_logic/`, `screens/`, `widgets/`, and `utils/` directories.
  - **Strict Layer Separation**:
    - **View Layer**: `screens/` and `widgets/` must never contain core business logic or direct database/Firebase calls.
    - **Business Logic Layer**: Pure Dart/GetX controller logic. Imports of heavy UI libraries (`material.dart`, `material_ui.dart`, `forui.dart`) are strictly forbidden.
  - **Data Flow (The 3 Tiers)**:
    1. *Database Layer*: Caching and Firestore syncing via `DbService` & `ModelHelper<T extends DatabaseModel>` managed globally by `AppController`.
    2. *Controller Layer*: Feature-specific GetX Controllers that reference ModelHelper collections and call `awaitDataInitialization()` on init.
    3. *Model Layer*: Serializable entities implementing `DatabaseModel` with standard `toMap()`, `fromMap()`, and `copyWith()` methods.
  - **Reuse Focus Core**: Avoid reinventing utilities already provided by `focus_core` (e.g. `ModelHelper`, `DbService`, `MySnackBar`, `MyLogger`, `ModernFormLayout`).
  - **Class Modifiers & `package:meta`**: `DatabaseModel` classes are `@immutable` `final class` with `@useResult` on `copyWith`; `sealed` for closed sets with exhaustive `switch`; mockable controllers stay open; `interface`/`base`/`@protected`/`@mustCallSuper` only in shared base classes.

---

### 3. Flutter Core UI Baseline
* **Directory**: [`flutter-core-ui`](flutter-core-ui)
* **Trigger Context**: Activated whenever creating or modifying Flutter UI screens, components, widgets, or layouts. Mandatory baseline requirement for all UI work (automatically bundled with `forui-design` and `material-design`).
* **Core Philosophy**: Establishes a framework-agnostic UI baseline: design tokens, responsive layout bounds, responsive modal/dialog adaptations, and high-performance reactive views.
* **Key Guidelines**:
  - **Design Tokens**: Colors, spacing, radii, and typography come from the theme or centralized constants under `lib/core/constants/`. Existing constants are reused before new ones are created; neutral literals (`0`, `1`) and one-off local values may stay inline.
  - **Responsive & Adaptive Layout**:
    - Layout follows the available window width against breakpoint constants, never device type or orientation; no orientation locks.
    - Don't wrap `MaterialApp` in a `LayoutBuilder`; use `LayoutBuilder` locally for widget-level switches.
    - Reading/form screens are centered in a max-width `ConstrainedBox`; dashboards, tables, and maps may use the full width.
    - Navigation switches from a bottom bar to a rail or sidebar on wider screens, list-detail goes side by side, and grids use `SliverGridDelegateWithMaxCrossAxisExtent`; state survives layout switches.
    - Responsive sheet & dialog behavior for mobile vs wide viewports.
    - Robustness: large text scale, safe areas and the keyboard, hover/focus/shortcuts on desktop, and 48dp touch targets.
  - **Rebuild Efficiency**: Narrow state listening (per the project's state management), `const` widgets, and extracted widget classes.
  - **One Widget per File**: Extracted widgets never stay in the screen's file. Each gets its own file in the feature's `widgets/` folder (or the shared folder when 2+ features use it).
  - **Reuse Before Building**: Search the shared widgets folder and other features before creating a widget; move a widget to the shared folder instead of copying it.
  - **Strings & Localization**: When l10n is set up, all copy goes through ARB files with ICU plurals/selects, and directional insets support right-to-left layouts.
  - **Widget Previews**: If the project uses `@Preview`, shared widgets get light/dark, large-text, and compact-size previews.

---

### 4. ForUI UI & Design System
* **Directory**: [`forui-design`](forui-design)
* **Trigger Context**: Activated when building UI screens, creating widgets, modifying page themes, or defining layouts using the ForUI library.
* **Prerequisite**: Requires and extends `flutter-core-ui`.
* **Core Philosophy**: Implements strict mapping rules to align the application's look-and-feel with the **ForUI** design system tokens.
* **Key Guidelines**:
  - **Setup**: Requires Flutter ≥3.47; forui 0.26+ is built on `package:material_ui`. Themes via `FTheme.neutral.light.touch` (`FThemes` was removed), wired with `toApproximateMaterialTheme()`, `FToaster`, and `FScaffold`.
  - **Component Replacement**: Use the `forui` equivalent whenever one exists (APIs verified against forui 0.27). The skill maps ~30 widgets; highlights:

    | Standard Widget | ForUI Widget |
    | :--- | :--- |
    | `ElevatedButton` / `TextButton` | **`FButton`** (`variant:`, `size:`) |
    | `TextField` / `TextFormField` | **`FTextField`** / **`FTextFormField`** |
    | `Card` | **`FCard(child:)`** |
    | `AlertDialog` | **`showFDialog`** + **`FDialog.adaptive`** |
    | `showModalBottomSheet` | **`showFSheet(side: .btt)`** |
    | `SnackBar` | **`showFToast`** |
    | `Radio` groups | **`FSelectGroup`** |
    | `DropdownButton` / `TabBar` / `NavigationBar` | **`FSelect`** / **`FTabs`** / **`FBottomNavigationBar`** |
  - **Theme Accessors**: `context.theme.colors`, `context.theme.typography.body.md` / `.display.xl2`, `context.theme.style.borderRadius`, `context.theme.breakpoints`.

---

### 5. Material UI & Responsive Design (Material 3)
* **Directory**: [`material-design`](material-design)
* **Trigger Context**: Activated when building UI screens, creating widgets, styling components, or organizing layouts in standard Flutter projects utilizing standard Material Design 3 instead of ForUI.
* **Prerequisite**: Requires and extends `flutter-core-ui`.
* **Core Philosophy**: Governs layout visual aesthetics and screen structures to enforce Material 3 tokens, dynamic theme behaviors, and precise multi-screen responsiveness.
* **Key Guidelines**:
  - **Imports**: Follows the project's import; new projects use the decoupled `package:material_ui` (Flutter ≥3.47) instead of `flutter/material.dart`. Never mix both in one file.
  - **Component Standards (Material 3)**: Uses M3 components (`FilledButton`, `IconButton.filledTonal`, `Card.filled`, `RadioGroup`, `SegmentedButton`, `NavigationBar`) styled through `*ThemeData` component themes rather than per-widget overrides.
  - **Theming**: `ColorScheme.fromSeed` with `dynamicSchemeVariant` and `contrastLevel`; replaces deprecated `withOpacity`, `MaterialState*`, `surfaceVariant`, `background`.
  - **Theme Accessors**: `ColorScheme.of(context)` and `TextTheme.of(context)`.
  - **Adaptive Layout**: M3 window size classes (compact < 600, medium, expanded ≥ 840, large ≥ 1200) as `AppBreakpoints`, mapped to `NavigationBar` → `NavigationRail` → extended rail/drawer.
  - **Material 3 Expressive**: Covers the parts that exist so far (Expressive `IconButton` variant, `MaterialShapes` / `MaterialShapeBorder` morphing) and lists what doesn't, so agents don't invent APIs.

---

### 6. Data, Routing & Networking (GoRouter, Dio, Hive)
* **Directory**: [`data-gorouter`](data-gorouter)
* **Trigger Context**: Activated when handling routing/navigation, configuring HTTP requests, setting up networking interceptors, or handling local storage caching.
* **Key Guidelines**:
  - **Declarative Navigation**: Native Flutter routing (e.g. `Navigator.push`) is strictly forbidden. All routing must be driven by `go_router` methods (`context.push`, `context.go`).
  - **Centralization**:
    - All routes and the global `GoRouter` instance must be defined in `lib/core/routing/app_router.dart`.
    - Route paths must never be hardcoded strings in screens. They must use predefined constants (e.g., `context.go(AppRoutes.login)`).
  - **Deep Links & Web URLs**: Not-found screen for unknown routes, `usePathUrlStrategy()` on web, Android App Links and iOS Universal Links setup (including handing off to `app_links` when it owns the links), verified with `adb` / `xcrun simctl openurl`.
  - **Networking (Dio)**: Direct instantiation of the `Dio` client inside datasources is banned. Pre-configured Dio instances must be injected via Riverpod (`ref.watch(dioProvider)`), and global rules (authorization headers, error handling, logs) must be managed inside centralized Interceptors. Large responses are mapped to models with `Isolate.run`, and the release-only `INTERNET` permission and the macOS network entitlement are checked.
  - **Caching (Hive CE)**: Lightweight caching must utilize `hive_ce` and `hive_ce_flutter`, with box initializations wrapped dynamically in Riverpod providers for absolute clean testing capabilities. A single `@GenerateAdapters` annotation lives in `lib/core/storage/hive_adapters.dart`, and the generated `hive_adapters.g.yaml` schema is committed.

---

### 7. Git Commit Standards
* **Directory**: [`git-commit-standards`](git-commit-standards)
* **Trigger Context**: Evaluated automatically when generating git commits, review changes, staging modifications, or asking the AI to draft commit messages.
* **Core Philosophy**: Standardizes your version control timeline by mandating feature-scoped, lowercase, imperative commit messages.
* **Key Guidelines**:
  - **Strict Format**:
    ```text
    <feature-name>: <short-descriptive-imperative-action>
    ```
  - **Casing**: Both the feature scope and descriptions **MUST be entirely lowercase**. No uppercase letters are allowed.
  - **Feature Names**: The scope must match the precise directory name inside `lib/features/` (e.g., `authentication`, `worker-profile`, `booking-history`). For app-wide or base modifications, `core` is used.
  - **Verbs**: Messages must start with a lowercase, imperative verb (e.g., `add`, `fix`, `update`, `remove`). Past-tense descriptions (e.g. `fixed`, `added`) are forbidden.
  - **Forbidden Formats**: Conventional commit prefixes (like `feat(auth): Add biometric login` or `chore: upgrade packages`) are strictly banned.
  
  *Examples*:
  - ✅ `authentication: add biometric login support`
  - ✅ `worker-profile: fix availability calculation overlap`
  - ✅ `core: upgrade dio client interceptors`
  - ❌ `feat(auth): Add biometric login` (Uses conventional tag, uppercase, and parentheses)
  - ❌ `worker-profile: fixed bug` (Uses past tense)

---

### 8. Token Efficiency & Command Wrapping
* **Directory**: [`token-efficiency`](token-efficiency)
* **Trigger Context**: Shell commands, file reads, and response style.
* **Key Guidelines**:
  - **rtk Wrapper**: Prefix shell commands with `rtk` when it is installed; run them normally otherwise.
  - **Skip Generated Files**: Don't read `*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `*.gr.dart` unless debugging codegen (enforced at harness level by the installer, see [Generated Code Exclusions](#-generated-code-exclusions)).
  - **Concise Responses**: No preamble or explanations of standard concepts.

---

### 9. Flutter Hooks & Hooks Riverpod
* **Directory**: [`flutter-hooks`](flutter-hooks)
* **Trigger Context**: Activated when writing/modifying local widget states, implementing controllers, using hooks, or integrating hooks with global state management.
* **Core Philosophy**: Promotes the use of Flutter Hooks to eliminate standard `StatefulWidget` lifecycle boilerplate, and leverages `hooks_riverpod` (specifically `HookConsumerWidget`) if Riverpod state management is present in the workspace.
* **Key Guidelines**:
  - **Rules of Hooks**: Only call hooks directly at the top level of the `build` method (never inside loops, conditions, or helper callbacks).
  - **Widget Controllers**: Replace manual lifecycle-managed objects with standard hook implementations like `useTextEditingController`, `useAnimationController`, and `useFocusNode`.
  - **Riverpod Integration**: If Riverpod is installed, extend `HookConsumerWidget` (instead of `ConsumerWidget` or `HookWidget`) to seamlessly use both hooks and providers.
  - **Built-in Hooks over Hand-Rolled Logic**: `useDebounced`, `useValueListenable`, `useOnListenableChange`; deprecated hooks (`useIsMounted`, `useExpansionTileController`) are flagged.

---

### 10. Supabase Backend
* **Directory**: [`supabase-flutter`](supabase-flutter)
* **Trigger Context**: Activated when setting up Supabase, implementing auth/sessions, querying tables, handling file storage, or calling edge functions.
* **Core Philosophy**: Treats Supabase as a datasource behind the project's architecture, with Row Level Security as the real security boundary and every secret kept server-side.
* **Key Guidelines**:
  - **Setup**: `Supabase.initialize(url:, publishableKey:)` in `main()` (`anonKey` is deprecated), credentials from `--dart-define`, and never the secret key in the app. The `SupabaseClient` is injected via DI and used only in datasources.
  - **Auth**: `onAuthStateChange` + `currentSession` as the single source of truth, router-level guards, PKCE deep links, native `signInWithIdToken` for Google/Apple, and `AuthException` mapping.
  - **Database & RLS**: RLS on every table, explicit column selects mapped to typed models, `.single()`/`.maybeSingle()`/`.range()`, `rpc()` for transactional logic, `PostgrestException` handling, and schema in CLI migrations.
  - **Storage**: Store object paths, not URLs; signed URLs for private buckets; `storage.objects` policies keyed on `auth.uid()`.
  - **Edge Functions**: `functions.invoke` with automatic JWT; third-party keys and privileged logic live in functions.

---

### 11. Codebase Audit
* **Directory**: [`flutter-codebase-audit`](flutter-codebase-audit)
* **Trigger Context**: Loaded only on request: auditing or cleaning up the codebase (or one feature/folder), finding duplicated code, or checking it against the project rules.
* **Core Philosophy**: Agents rarely repeat code on purpose; they repeat it because they never saw the existing version. The audit is a separate review pass that looks across the codebase, and the other skills carry "reuse before writing" rules that say where to search.
* **Key Guidelines**:
  - **Report First**: No edits during the audit; findings are ranked High / Medium / Low with `file:line` and a suggested fix, and only approved ones get fixed.
  - **Tooling Pass**: `flutter analyze`, `dart fix --dry-run`, and `flutter pub outdated` run first.
  - **Duplication**: Searches by purpose (formatting, validation, error mapping, near-identical widgets), not just by name, and doesn't merge code that only looks alike.
  - **Rule Compliance**: Checks the rules of the other installed skills (layer imports, design tokens, routing, Dio, Supabase).
  - **Dead Code & Dependencies**: Unreferenced files, symbols, and packages.

---

### 12. Premium Design Direction
* **Directory**: [`premium-design`](premium-design)
* **Trigger Context**: Activated when designing or polishing screens, or when a modern, premium, or more polished look is requested.
* **Prerequisite**: Layers on `flutter-core-ui` and either `forui-design` or `material-design`; each rule maps to both systems.
* **Core Philosophy**: Premium comes from restraint and consistency, not decoration. The skill also carries an explicit checklist of the patterns that make UI look AI-generated.
* **Key Guidelines**:
  - **Direction First**: One accent, one neutral ramp, one radius character (sharp or soft), one type family, and a chosen density, defined once in the theme.
  - **Color & Type**: Neutral-first with the accent on ~5–10% of the screen, no decorative gradients or glows, 3–4 text styles per screen, weights 400–600, tabular figures for numbers.
  - **Layout & Surfaces**: 4-point spacing, grouping by proximity instead of a card around everything, no cards in cards, hairline borders over shadows, concentric radii.
  - **Motion & States**: 150–250 ms ease-out transitions that animate changes, not arrivals; reduced-motion support; designed loading (skeletons), empty, and error states.
  - **Copy**: Sentence case, specific verbs, no exclamation marks, emoji, or filler greetings.

---

### 13. Claude Orchestration
* **Directory**: [`claude-orchestration`](claude-orchestration)
* **Trigger Context**: Any research or implementation task in Claude Code. Only installed for Claude Code outputs (options 7, 8, 10); the installer skips it for other harnesses.
* **Core Philosophy**: The main model (typically Opus) orchestrates and reviews; token-heavy research and implementation go to cheaper subagents when that costs less than doing it directly.
* **Key Guidelines**:
  - **Delegate When It Pays**: Delegate when the agent's reading, searching, and iterating clearly outweigh the brief plus report; small edits in files already in context stay in the main session.
  - **Model Choice**: `haiku` for well-documented, mechanical, or pattern-following work; `sonnet` for complex or judgment-heavy work; escalate a failed `haiku` unit to `sonnet` instead of retrying.
  - **Lean Handoffs**: Briefs point to file paths instead of pasting contents; reports stay under ~200 words with no code or full logs.
  - **Safe Parallelism**: Independent units launch together (for speed, not tokens); parallel implementers own disjoint files or use worktrees.
  - **Risk-Scaled Review**: Checks run once per batch; full diffs are read for logic changes, samples and greps for mechanical ones; only real problems get fixed.

---

### 14. Testing
* **Directory**: [`flutter-testing`](flutter-testing)
* **Trigger Context**: Writing, fixing, or running tests, or covering a finished feature.
* **Core Philosophy**: Test behavior at the boundaries the architecture skills already define: mock datasources, check services and state holders, and keep widget tests about each state's rendering and the key interactions. Adapted from the Flutter team's [agent-plugins](https://github.com/flutter/agent-plugins) testing skills and fitted to Riverpod, GetX, and the design systems.
* **Key Guidelines**:
  - **Layout**: `test/` mirrors `lib/`; shared fakes and a `pumpApp` helper live in `test/helpers/`; critical flows only in `integration_test/`.
  - **Mocking**: Use the project's library, or `mocktail` if it has none; mock at the boundary only; `thenAnswer` for async stubs; never hand-edit `*.mocks.dart`.
  - **State Setup**: `ProviderContainer.test` with overrides and `retry` disabled for error paths (Riverpod); `Get.testMode` with `Get.reset()` in tearDown (GetX).
  - **Pumping**: `pump()` after taps, `pumpAndSettle()` for transitions, but never with infinite animations such as skeletons; tests at both a phone and a wide viewport size.
  - **Run & Fix Loop**: Run the narrowest scope first, then the whole suite; never weaken or skip a test to make it pass.

---

### 15. Debugging
* **Directory**: [`flutter-debugging`](flutter-debugging)
* **Trigger Context**: Analyzer errors, exceptions and stack traces, error screens, overflow stripes, or edits to `lib/` while an app is running.
* **Core Philosophy**: Fix the first real error at its cause, then verify it in the running app. Uses the official Dart MCP server when it is configured (see [Dart MCP Server & Format Hook](#️-dart-mcp-server--format-hook)) and falls back to the CLI. Adapted from the Flutter team's layout, runtime-error, and hot-reload rules.
* **Key Guidelines**:
  - **Static Analysis**: Errors before warnings before infos; `dart fix` previewed first; no `!`, `late`, or `// ignore:` just to silence the analyzer.
  - **Runtime Errors**: Find the first `package:<app>/` frame; no `try/catch` to hide bugs; never catch `Error`; covers `mounted` checks and missing registrations.
  - **Layout**: An error → cause → fix table for unbounded viewports, overflows, and misplaced `Expanded`/`Positioned`; constraints instead of magic numbers.
  - **Hot Reload vs Restart**: Reload for `build` and method changes, restart for `main`, `initState`, globals, and provider/binding registration; check runtime errors afterwards.
  - **Analyzer Baseline**: Strict casts, inference, and raw types, with generated files excluded; proposed with an error count, never applied silently.
  - **Dependency Conflicts**: Fix the constraint, not the lockfile; never delete the whole `pubspec.lock`; `dependency_overrides` only as a temporary workaround.

---

### 16. External CLI Subagents
* **Directory**: [`external-cli-subagents`](external-cli-subagents)
* **Trigger Context**: Large, read-heavy, or mechanical tasks when `codex` or `opencode` is installed. Works from any harness that can run shell commands.
* **Core Philosophy**: Run the installed CLI headlessly as a subagent so the main session only pays for the brief and a short report.
* **Key Guidelines**:
  - **Detect First**: `command -v codex opencode`; never install or log in for the user.
  - **Headless Calls**: `codex exec -s read-only --ephemeral -o <file>` or `opencode run -m <model>`; only the final report is read.
  - **Safe Defaults**: Read-only unless the edit is scoped; no sandbox bypass, commits, or pushes.
  - **Verify**: The report is a claim; check the diff and re-run verification once.

---

## 📦 Installation & Usage

### Method A: Automatic Installation (Recommended)
This repository includes an interactive terminal installer [`install.sh`](install.sh) that allows you to easily bundle or copy selected skills directly into your targeted Flutter project workspace.

1. Open your terminal in this repository folder.
2. Run the installer script:
   ```bash
   ./install.sh
   ```
3. **Follow the Prompts**:
   - Pick an **install mode**: `1` Quick local (Claude Code, one project: Flutter skills with Riverpod + Material 3, no git standards, token efficiency or orchestration), `2` Quick global (sets up every tool it detects among Claude Code, Codex, OpenCode and Antigravity: git standards, token efficiency, external CLI subagents and the token rules; Claude Code also gets orchestration and `workflow-worker`; no Flutter skills, exclusions or Dart tooling), `3` Custom, or `4` Remove (multi-select: uninstall the Dart MCP server globally, per project or in OpenCode, the rules block in `CLAUDE.md`, `AGENTS.md` or `GEMINI.md`, or the installer's agents). Quick modes ask nothing further; quick global also installs the `codebase-memory*` agents for Claude Code when `codebase-memory-mcp` is installed.
   - Pick the **install location**: the current directory, a Flutter project detected nearby (any folder with a `pubspec.yaml` in or next to where you run the script), or another path. Global installs need no location.
   - **Custom only:** pick the tool and every skill:
     - **Architecture**: Riverpod, GetX, or none.
     - **Design System**: ForUI, Material 3, or none (`flutter-core-ui` is bundled automatically), then optionally the Premium Design direction.
     - **Optional Skills**: routing/data, Supabase, Flutter Hooks, codebase audit, testing, debugging, Claude orchestration (Claude Code only, default on), git commit standards, token efficiency.
     - Output format:
       - `1` Cursor (`.cursorrules`), `2` Windsurf (`.windsurfrules`), `3` Cline / Roo Code (`.clinerules`), `4` GitHub Copilot (`.github/copilot-instructions.md`)
       - `5` Antigravity, Codex & Agentic Workspaces (local `.agents/skills/`), `6` Antigravity CLI & IDE (global `~/.gemini/config/skills/`)
       - `7` **Claude Code** local (`.claude/skills/` + agents), `8` **Claude Code** global (`~/.claude/skills/` + agents), `10` Claude Code compiled `CLAUDE.md`
       - `9` OpenCode & Codex (compiled `AGENTS.md`), `11` Codex global (`~/.agents/skills/`)
       - `12` **OpenCode** local (`.claude/skills/`), `13` **OpenCode** global (`~/.claude/skills/`)
   - For Claude Code options `7` and `8`, optionally install the **Claude Code-only subagents** in `agents/`: `workflow-worker` (Haiku, pass it as `agentType` in Workflow scripts so agents don't inherit the expensive session model) and the `codebase-memory*` agents (need `codebase-memory-mcp`). Quick modes install `workflow-worker` only.
   - For Codex (option `11`), optionally install the **Codex agents** in `codex-agents/` to `~/.codex/agents/`: `workflow-worker` (cheap worker on `gpt-6-luna`) and the `codebase-memory*` agents (also `gpt-6-luna`, need `codebase-memory-mcp`; the installer fills in the binary path). Existing files are saved as `.bak`. The installer can also set the orchestrator `model` in `~/.codex/config.toml` to `gpt-6.2-sol` (default), `gpt-6.3-astra`, or keep the current model. The Codex rules gain a **Subagents** section when a Codex agent is installed.
   - For options `7` and `8`, optionally add the **recommended Claude Code rules** (from `claude-md/`: workflow agents, no polling, session handoff) to `CLAUDE.md` (project, or `~/.claude/CLAUDE.md` for global). They go in a marked block that is replaced on each run and never touches the rest of the file; the old file is saved as `CLAUDE.md.bak`. The workflow rules are added only when `workflow-worker` is installed. Default on in quick global, off in quick local.
   - For Codex, OpenCode and Antigravity (options `5`, `6`, `9`, `11`, `12`, `13`), optionally add the **tool-neutral rules** (from `agents-md/`: concise output, no polling, session handoff) in the same kind of marked block: `~/.gemini/GEMINI.md` for `6`, `~/.codex/AGENTS.md` for `11`, `~/.config/opencode/AGENTS.md` for `13`, and the project's `AGENTS.md` otherwise. For `12` and `13`, if only a `CLAUDE.md` exists, the block goes there, because OpenCode stops reading `CLAUDE.md` once an `AGENTS.md` exists. This also adds the handoff file `current-task.md` to your global gitignore (`core.excludesFile`, or `~/.config/git/ignore`); Remove mode leaves that line in place.
   - Single-file formats (`1`-`4`, `9`, `10`) replace the whole output file; an existing one is first saved as `<file>.bak-<number>`.
   - For option `13` (and quick global, which runs it), the installer asks whether to install the **OpenCode plugins and their settings**: `oh-my-opencode-slim` (`oh-my-opencode-slim.json`), `dcp` (`dcp.jsonc`), the local `rtk` and `cbm-augment` plugins (`plugins/`), and the npm plugins `cc-safety-net` and `@dietrichgebert/ponytail`, all registered in `opencode.json`. Only these files are written; the rest of `~/.config/opencode/` is not copied or touched. Changed files are saved as `.bak`, the other plugin entries and settings are kept, and `cbm-augment` is installed only when `codebase-memory-mcp` is found (its binary path is filled in). Credentials are never part of this bundle.
   - Choose whether to write **generated code exclusions** for the selected harness (see below).
   - Choose whether to configure the **Dart MCP server** and, for Claude Code, a **format-on-edit hook** (see below).

---

### Method B: Manual Installation

Based on your development stack, you can set up these custom instructions manually:

#### Antigravity IDE, Codex & Agentic Workspace (`.agents/skills/`)
Antigravity, Codex, and standard agentic environments recognize skills stored inside the `.agents/skills/` folder of your project root. Codex also loads skills from `~/.agents/skills/` for all projects.
To install manually:
1. Create the `.agents/skills/` directory inside your target project root:
   ```bash
   mkdir -p YOUR_FLUTTER_PROJECT/.agents/skills
   ```
2. Copy the individual skill directories directly into the `.agents/skills/` directory:
   ```bash
   cp -r riverpod-app-architecture YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r getx-modelhelper-architecture YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r forui-design YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r material-design YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r data-gorouter YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r git-commit-standards YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r flutter-hooks YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r supabase-flutter YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r flutter-codebase-audit YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r premium-design YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r flutter-testing YOUR_FLUTTER_PROJECT/.agents/skills/
   cp -r flutter-debugging YOUR_FLUTTER_PROJECT/.agents/skills/
   ```
#### Claude Code & OpenCode Local Skill Directories (`.claude/skills/`)
Claude Code and OpenCode recognize individual skill folders stored inside the `.claude/skills/` directory of your project root.
To install manually:
1. Create the `.claude/skills/` directory inside your target project root:
   ```bash
   mkdir -p YOUR_FLUTTER_PROJECT/.claude/skills
   ```
2. Copy the individual skill directories directly into the `.claude/skills/` directory:
   ```bash
   cp -r riverpod-app-architecture YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r getx-modelhelper-architecture YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r forui-design YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r material-design YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r data-gorouter YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r git-commit-standards YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r token-efficiency YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r flutter-hooks YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r supabase-flutter YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r flutter-codebase-audit YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r premium-design YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r flutter-testing YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r flutter-debugging YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r claude-orchestration YOUR_FLUTTER_PROJECT/.claude/skills/
   cp -r external-cli-subagents YOUR_FLUTTER_PROJECT/.claude/skills/
   ```
3. The agents will automatically discover these skills and load them on demand.

#### Cursor IDE (`.cursorrules`)
To load rules globally in your workspace for **Cursor**:
1. Copy the contents of the desired `SKILL.md` files.
2. Paste them into a file named `.cursorrules` located in the **root** directory of your target Flutter project.
3. Cursor will automatically read this file and apply the guidelines to all AI responses inside the workspace.

#### Windsurf IDE (`.windsurfrules`)
To instruct the **Windsurf** IDE:
1. Concatenate the contents of the desired `SKILL.md` files.
2. Paste them into a file named `.windsurfrules` in the **root** of your Flutter project.
3. Windsurf will execute queries and code edits respecting these boundaries.

#### Cline & Roo Code (`.clinerules`)
To guide **Cline** or **Roo Code**:
1. Concatenate the desired `SKILL.md` files.
2. Write them to a `.clinerules` file in your root workspace directory.
3. Alternatively, you can add them to a `.instructions.md` or `.instruct.md` file based on your plugin configuration.

#### GitHub Copilot Custom Instructions
To customize **GitHub Copilot** behavior:
1. Create a directory named `.github` in your root project folder.
2. Create a file named `copilot-instructions.md` inside it:
   ```bash
   mkdir -p .github && touch .github/copilot-instructions.md
   ```
3. Concatenate and save your custom skills into `.github/copilot-instructions.md`.

#### OpenCode & Codex (`AGENTS.md`)
To guide **OpenCode** or **Codex**:
1. Concatenate the desired `SKILL.md` files.
2. Save them to an `AGENTS.md` file in the root of your project directory:
   ```bash
   touch AGENTS.md
   ```
3. OpenCode and Codex will automatically load the rules from this file.

> Codex reads only the first 32 KiB of `AGENTS.md` by default (`project_doc_max_bytes`). For more than a few skills, prefer the `.agents/skills/` folders, which Codex loads on demand.

#### Claude Code (`CLAUDE.md`)
To guide **Claude Code**:
1. Concatenate the desired `SKILL.md` files.
2. Save them to a `CLAUDE.md` file in the root of your project directory:
   ```bash
   touch CLAUDE.md
   ```
3. Claude Code will load the rules from this file.


---

## 🚫 Generated Code Exclusions

Generated files (`*.g.dart`, `*.freezed.dart`, `build/`, ...) waste context and mislead the model. Patterns live in a single file, [`ignore-patterns.txt`](ignore-patterns.txt), and the installer writes them in each harness's native format. Existing files are merged, never overwritten, and re-running doesn't duplicate entries.

| Harness | File written |
| :--- | :--- |
| All (ripgrep-based search) | `.ignore` |
| Claude Code | `.claude/settings.json` → `permissions.deny: ["Read(**/*.g.dart)", ...]` |
| OpenCode | `opencode.json` → `permission.read: {"*.g.dart": "deny", ...}` |
| Cursor / Windsurf / Cline | `.cursorignore` / `.codeiumignore` / `.clineignore` |
| Antigravity | `.geminiignore` + `ignorePatterns` in `~/.gemini/antigravity-cli/settings.json` (skipped for option 5 when `~/.gemini` doesn't exist) |
| Codex | `.ignore` only (Codex searches with ripgrep) |

JSON merges require `jq`.

---

## 🤝 Contributing & Customization

We encourage modifying these rules to match your organization's specific tech stacks, styling guidelines, and engineering philosophies:

1. **Add Custom Skills**: Create a new directory `<skill-name>` containing a `SKILL.md` defining trigger criteria, guidelines, and formats.
2. **Update the Installer**: Register your new skill in the `SKILLS` array in `install.sh` to make it selectable.
3. **Keep Rules Focused**: Focus each skill on a single, clear architectural objective to prevent AI model context pollution.

---

*Crafted with ❤️ for modular, maintainable, and high-performance Flutter development.*

---

## 🛠️ Dart MCP Server & Format Hook

The installer's last step sets up tooling from the Flutter team's [agent-plugins](https://github.com/flutter/agent-plugins):

- **Dart MCP server** (`dart mcp-server`, ships with the Dart SDK 3.9+): gives the agent tools to analyze and fix code, run tests, read runtime errors, inspect the widget tree, and hot reload a running app. The `flutter-debugging` and `flutter-testing` skills use it when it is present. The installer writes `.mcp.json` (Claude Code, options 7/10), `.cursor/mcp.json` (Cursor), runs `claude mcp add --scope user` (option 8), and adds an `mcp` entry to OpenCode's `opencode.json` or `opencode.jsonc` (option 9; options 7 and 8 too when the project or global OpenCode config already exists), and registers the server in Antigravity's global `~/.gemini/config/mcp_config.json` (options 5 and 6; Antigravity has no per-project MCP file, and option 5 only touches it when `~/.gemini` exists). It prints the config snippet for Codex and the others.
- **Safe config edits**: Existing config files are edited in place, never regenerated. JSON and JSONC (`opencode.jsonc` included) keep their comments, formatting, and key order (via [`scripts/jsonc_merge.py`](scripts/jsonc_merge.py), which needs `python3`). Every edit is checked before it's written. Settings you already have are never overwritten, the original is saved as `<file>.bak` once per run, and symlinked configs stay symlinks. A file that can't be parsed is left untouched with a note to add the setting by hand. Without `python3`, plain JSON is rewritten by `jq` and JSONC files are skipped.
- **Format-on-edit hook** (Claude Code only): a `PostToolUse` hook in `.claude/settings.json` that runs `dart format` on every `.dart` file the agent edits, skipping generated files. Running the installer again doesn't add a duplicate.


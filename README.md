# Custom Flutter AI Coding Skills 🚀

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-02569B?style=for-the-badge)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/Routing-GoRouter-005C9E?style=for-the-badge)](https://pub.dev/packages/go_router)
[![ForUI](https://img.shields.io/badge/UI_System-ForUI-FF5A5F?style=for-the-badge)](https://pub.dev/packages/forui)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

A high-performance, production-grade library of **Custom AI Coding Skills** tailored specifically for Flutter development. These skills enforce modularity, absolute separation of concerns, modern declarative routing, rigorous networking standards, beautiful UI design tokens, and clean git commit conventions when using AI coding assistants like **Antigravity, Cursor, Windsurf, Cline, Roo Code, or GitHub Copilot**.

---

## 📖 Table of Contents

- [🧠 What is What? (The Skills Explained)](#-what-is-what-the-skills-explained)
  - [1. Riverpod App Architecture](#1-riverpod-app-architecture)
  - [2. GetX & ModelHelper Architecture](#2-getx--modelhelper-architecture)
  - [3. ForUI UI & Design System](#3-forui-ui--design-system)
  - [4. Material UI & Responsive Design (standard Material)](#4-material-ui--responsive-design-standard-material)
  - [5. Data, Routing & Networking (GoRouter, Dio, Hive)](#5-data-routing--networking-gorouter-dio-hive)
  - [6. Git Commit Standards](#6-git-commit-standards)
  - [7. Token Efficiency & Command Wrapping](#7-token-efficiency--command-wrapping)
  - [8. Andrej Karpathy's AI Coding Guidelines](#8-andrej-karpathy-s-ai-coding-guidelines)
- [📦 Installation & Usage](#-installation--usage)
  - [Method A: Automatic Installation (Recommended)](#method-a-automatic-installation-recommended)
  - [Method B: Manual Installation](#method-b-manual-installation)
    - [Antigravity IDE & Agentic Workspace (`.agents/skills/`)](#antigravity-ide--agentic-workspace-agentsskills)
    - [Cursor IDE (`.cursorrules`)](#cursor-ide-cursorrules)
    - [Windsurf IDE (`.windsurfrules`)](#windsurf-ide-windsurfrules)
    - [Cline & Roo Code (`.clinerules`)](#cline--roo-code-clinerules)
    - [GitHub Copilot Custom Instructions](#github-copilot-custom-instructions)
- [🛡️ Git Commit Hook Validation](#%EF%B8%8F-git-commit-hook-validation)
- [🤝 Contributing & Customization](#-contributing--customization)

---

## 🧠 What is What? (The Skills Explained)

Each directory in this repository represents a discrete, specialized skill designed to govern a particular aspect of Flutter development. Below is a detailed breakdown of each skill's rules, triggers, and architectural influence.

### 1. Riverpod App Architecture
* **Directory**: [`riverpod-app-architecture`](file:///home/emurat/Projects/flutter/custom-flutter-skills/riverpod-app-architecture)
* **Trigger Context**: Automatically loaded when creating new features, scaffolding folder structures, writing business logic, implementing state management, or designing data flows.
* **Core Philosophy**: Enforces a strict, feature-first **3-Tier Architecture** (View ➡️ Service ➡️ Datasource) driven entirely by Riverpod dependency injection and immutable models.
* **Key Guidelines**:
  - **Feature-First Structure**: Group files by feature (e.g., `features/authentication/...`), never by type (e.g., placing all models in a global folder).
  - **Strict Layer Separation**:
    - **View Layer**: Purely reactive UI (`ConsumerWidget` or `ConsumerStatefulWidget`). Never contains business logic, calculations, or direct API calls.
    - **Business Logic Layer**: Pure Dart logic. Strictly forbidden from importing Flutter UI libraries (`material.dart`, `forui.dart`).
    - **Model Layer**: Immutable data models, DTOs, and state definitions (using `@freezed` and `json_serializable`).
  - **Data Flow (The 3 Tiers)**:
    1. *Datasource*: Fetches raw data from external APIs (Dio) or local stores (Hive).
    2. *Service*: The orchestrator. Handles local caching, maps raw DTOs into domain models, and manages mutations.
    3. *Notifier & State Models*: Governs active UI state using dedicated `@freezed` state models exposed via `AsyncValue<FeatureState>`.
  - **No Direct Singletons**: Every dependency must be chained using Riverpod providers (e.g., `Notifier` watches `Service`, which watches `Datasource`).

---

### 2. GetX & ModelHelper Architecture
* **Directory**: [`getx-modelhelper-architecture`](file:///home/emurat/Projects/flutter/custom-flutter-skills/getx-modelhelper-architecture)
* **Trigger Context**: Activated when creating a new feature, scaffolding folders, writing business logic, implementing state management, or structuring data flow inside a GetX and ModelHelper project.
* **Core Philosophy**: Enforces a strict 3-tier architecture separating the View, Controller (GetX), and Model/Database layers, with structured syncing managed by ModelHelper collections.
* **Key Guidelines**:
  - **Feature-First Structure**: All files grouped by feature in `lib/product/features/<feature_name>/` containing strictly separated `business_logic/`, `screens/`, `widgets/`, and `utils/` directories.
  - **Strict Layer Separation**:
    - **View Layer**: `screens/` and `widgets/` must never contain core business logic or direct database/Firebase calls.
    - **Business Logic Layer**: Pure Dart/GetX controller logic. Imports of heavy UI libraries (`material.dart`, `forui.dart`) are strictly forbidden.
  - **Data Flow (The 3 Tiers)**:
    1. *Database Layer*: Caching and Firestore syncing via `DbService` & `ModelHelper<T extends DatabaseModel>` managed globally by `AppController`.
    2. *Controller Layer*: Feature-specific GetX Controllers that reference ModelHelper collections and call `awaitDataInitialization()` on init.
    3. *Model Layer*: Serializable entities implementing `DatabaseModel` with standard `toMap()`, `fromMap()`, and `copyWith()` methods.
  - **Reuse Focus Core**: Avoid reinventing utilities already provided by `focus_core` (e.g. `ModelHelper`, `DbService`, `MySnackBar`, `MyLogger`, `ModernFormLayout`).

---

### 3. ForUI UI & Design System
* **Directory**: [`forui-design`](file:///home/emurat/Projects/flutter/custom-flutter-skills/forui-design)
* **Trigger Context**: Activated when building UI screens, creating widgets, modifying page themes, or defining layouts.
* **Core Philosophy**: Implements strict constraints and mapping rules to align the application's look-and-feel with the **ForUI** design system tokens.
* **Key Guidelines**:
  - **Component Replacement**: Standard Flutter Material/Cupertino widgets are forbidden if a `forui` equivalent exists:
    
    | Standard Widget | Required ForUI Widget |
    | :--- | :--- |
    | `ElevatedButton` / `TextButton` | **`FButton`** |
    | `TextField` / `TextFormField` | **`FTextField`** |
    | `Card` | **`FCard`** |
    | `Dialog` / `AlertDialog` | **`FDialog`** |
    | `Switch` / `Checkbox` / `Radio` | **`FSwitch`** / **`FCheckbox`** / **`FRadio`** |
    | `Divider` | **`FDivider`** |
    
  - **No Hardcoded Styles**: Standard color palettes (e.g., `Colors.blue`) and inline typography sizes are forbidden. Widgets must consume active theme values exclusively through tokens like `context.theme.colorScheme` and `context.theme.typography`.
  - **Responsive Constraints**: To prevent layout stretching on tablets or web apps without root clutter, individual screens must wrap their bodies in a `Center` and a `ConstrainedBox` with a custom maximum width (e.g., `maxWidth: 600`). Raw `LayoutBuilder` usage is limited to local layout switches (like turning a `Row` into a `Column`).
  - **Modals**: Raw `showModalBottomSheet` is forbidden; the custom utility `showResponsiveSheet` must be used.

---

### 4. Material UI & Responsive Design (standard Material)
* **Directory**: [`material-design`](file:///home/emurat/Projects/flutter/custom-flutter-skills/material-design)
* **Trigger Context**: Activated when building UI screens, creating widgets, styling components, or organizing layouts in standard Flutter projects utilizing standard Material Design 3 instead of ForUI.
* **Core Philosophy**: Governs layout visual aesthetics and screen structures to enforce Material 3 tokens, dynamic theme behaviors, and precise multi-screen responsiveness.
* **Key Guidelines**:
  - **Component Standards (Material 3)**: Requires cohesive usage of modern M3 elements over old widgets (e.g., preferring `FilledButton`/`OutlinedButton` instead of legacy raised/flat buttons, unified standard cards, structured input fields, and `SegmentedButton` filters).
  - **No Hardcoded Styles**: Absolute prohibition of direct hex codes or colors (e.g., `Colors.red`). Colors and text styles must dynamically read theme parameters via `Theme.of(context).colorScheme` and `Theme.of(context).textTheme`.
  - **Responsive Constraints**:
    - **CRITICAL**: The application must **NOT** wrap the root or the global `MaterialApp` in a `LayoutBuilder`.
    - Screen boundaries must be configured by wrapping individual screen bodies in a `Center` and a `ConstrainedBox` with a strict `maxWidth` (e.g., `600`) to guarantee high-end aesthetics on desktop and tablet viewports.
    - `LayoutBuilder` is reserved exclusively for local widget adaptations (e.g., switching columns to rows dynamically).
  - **Modals**: Standardized use of `showModalBottomSheet` on mobile, but constrained with fixed max widths on desktop/tablet views to ensure elegant display dimensions.

---

### 5. Data, Routing & Networking (GoRouter, Dio, Hive)
* **Directory**: [`data-gorouter`](file:///home/emurat/Projects/flutter/custom-flutter-skills/data-gorouter)
* **Trigger Context**: Activated when handling routing/navigation, configuring HTTP requests, setting up networking interceptors, or handling local storage caching.
* **Key Guidelines**:
  - **Declarative Navigation**: Native Flutter routing (e.g. `Navigator.push`) is strictly forbidden. All routing must be driven by `go_router` methods (`context.push`, `context.go`).
  - **Centralization**:
    - All routes and the global `GoRouter` instance must be defined in `lib/core/routing/app_router.dart`.
    - Route paths must never be hardcoded strings in screens. They must use predefined constants (e.g., `context.go(AppRoutes.login)`).
  - **Networking (Dio)**: Direct instantiation of the `Dio` client inside datasources is banned. Pre-configured Dio instances must be injected via Riverpod (`ref.watch(dioProvider)`), and global rules (authorization headers, error handling, logs) must be managed inside centralized Interceptors.
  - **Caching (Hive CE)**: Lightweight caching must utilize `hive_ce` and `hive_ce_flutter`, with box initializations wrapped dynamically in Riverpod providers for absolute clean testing capabilities.

---

### 6. Git Commit Standards
* **Directory**: [`git-commit-standards`](file:///home/emurat/Projects/flutter/custom-flutter-skills/git-commit-standards)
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

### 7. Token Efficiency & Command Wrapping
* **Directory**: [`token-efficiency`](file:///home/emurat/Projects/flutter/custom-flutter-skills/token-efficiency)
* **Trigger Context**: Activated globally to minimize conversational bloat and optimize the token footprint of interactions.
* **Core Philosophy**: Enforces direct, high-density code generation, prohibits recursive/wasteful scanning, and mandates wrapping terminal commands using the locally available `rtk` binary proxy.
* **Key Guidelines**:
  - **Terminal Wrapper**: All workspace commands must be executed via `rtk` (e.g., `rtk flutter pub get`, `rtk git status`). Naked commands are forbidden.
  - **Conversational Minimization**: Keep responses clean and compact. Skip general boilerplate and generic programming/lifecycle explanations.
  - **Avoid Code-Gen Scans**: Do not read or scan generated code files (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`) to prevent token window saturation.
  - **Aggressive Localization**: Keep edits extremely localized, modifying only the specific lines or blocks that require changes.

---

### 8. Andrej Karpathy's AI Coding Guidelines
* **Source**: [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) (Downloaded dynamically)
* **Trigger Context**: Evaluated globally to reduce common LLM coding mistakes and enforce strict software development rigor.
* **Core Philosophy**: Introduces behavioral constraints (Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution) to ensure caution, minimal changes, and testing rigor.
* **Key Guidelines**:
  - **Think Before Coding**: State assumptions explicitly before implementing. Pause and ask for clarification if instructions are ambiguous.
  - **Simplicity First**: Write the minimum amount of code to solve the problem; avoid speculative features or unnecessary abstractions.
  - **Surgical Changes**: Touch only the files and lines that you must. Match the surrounding file's style exactly and avoid unrelated cleanups.
  - **Goal-Driven Execution**: Define verifiable success criteria first (e.g. writing a test that reproduces the bug, then making it pass) and verify outputs iteratively.

---

## 📦 Installation & Usage

### Method A: Automatic Installation (Recommended)
This repository includes an interactive terminal installer [`install.sh`](file:///home/emurat/Projects/flutter/custom-flutter-skills/install.sh) that allows you to easily bundle or copy selected skills directly into your targeted Flutter project workspace.

1. Open your terminal in this repository folder.
2. Run the installer script:
   ```bash
   ./install.sh
   ```
3. **Follow the Prompts**:
   - Provide the path to your target Flutter project.
   - **One-by-One Selection**: Select which of the skills you want to include (press `y`/`n` for each individually). This allows you to easily install `forui-design` in one project, and skip it in another in favor of standard `material-design`.
   - Select your preferred IDE output configuration:
     - `1` ➡️ **Cursor** (`.cursorrules` file)
     - `2` ➡️ **Windsurf** (`.windsurfrules` file)
     - `3` ➡️ **Cline / Roo Code** (`.clinerules` file)
     - `4` ➡️ **GitHub Copilot** (`.github/copilot-instructions.md` file)
     - `5` ➡️ **Antigravity & Agentic Workspaces** (local `.agents/skills/` folder)
     - `6` ➡️ **Antigravity CLI & IDE** (global `~/.gemini/config/skills/` directory)
     - `7` ➡️ **Claude Code & OpenCode** (local `.claude/skills/` folder)
     - `8` ➡️ **Claude Code & OpenCode** (global `~/.claude/skills/` directory)
     - `9` ➡️ **OpenCode** (compiled `AGENTS.md` file)
     - `10` ➡️ **Claude Code** (compiled `CLAUDE.md` file)
   - Choose whether to automatically install a **local Git commit validator hook** to enforce the git-commit-standards rules on your system.

---

### Method B: Manual Installation

Based on your development stack, you can set up these custom instructions manually:

#### Antigravity IDE & Agentic Workspace (`.agents/skills/`)
Antigravity and standard agentic environments recognize skills stored inside the `.agents/skills/` folder of your project root. 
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

#### OpenCode (`AGENTS.md`)
To guide **OpenCode**:
1. Concatenate the desired `SKILL.md` files.
2. Save them to an `AGENTS.md` file in the root of your project directory:
   ```bash
   touch AGENTS.md
   ```
3. OpenCode will automatically load the rules from this file.

#### Claude Code (`CLAUDE.md`)
To guide **Claude Code**:
1. Concatenate the desired `SKILL.md` files.
2. Save them to a `CLAUDE.md` file in the root of your project directory:
   ```bash
   touch CLAUDE.md
   ```
3. Claude Code will load the rules from this file.

> [!TIP]
> You can download the public Karpathy guidelines file directly to your workspace using:
> `curl -o CLAUDE.md https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md`

---

## 🛡️ Git Commit Hook Validation

If you bundle the **Git Commit Standards** skill, we recommend adding our local Git client-side validation hook to ensure your entire team (and all automated agents) strictly adhere to lowercase, feature-scoped commit messages.

### Quick Setup

If you didn't use the automatic installer to configure this, you can activate the git validation hook manually:

1. Create a new hook file in your target project:
   ```bash
   touch YOUR_FLUTTER_PROJECT/.git/hooks/commit-msg
   ```
2. Paste the following bash validator code into it:
   ```bash
   #!/usr/bin/env bash

   COMMIT_MSG_FILE="$1"
   COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

   # Skip merge/revert/empty messages
   if [[ "$COMMIT_MSG" =~ ^Merge.* ]] || [[ "$COMMIT_MSG" =~ ^Revert.* ]] || [ -z "$COMMIT_MSG" ]; then
     exit 0
   fi

   # Validate format: <feature-name>: <short-descriptive-imperative-action> in lowercase
   PATTERN="^[a-z0-9_-]+: [a-z0-9_ -]+$"

   if [[ ! "$COMMIT_MSG" =~ $PATTERN ]]; then
     echo -e "\033[0;31m[Error] Commit message does not meet the Git Commit Standards!\033[0m"
     echo -e "Your message: \033[1m$COMMIT_MSG\033[0m"
     echo -e "Expected format: \033[0;32m<feature-name>: <short-descriptive-imperative-action>\033[0m"
     echo -e "Casing rule: \033[0;33mEverything must be completely LOWERCASE.\033[0m"
     echo -e "Verb rule: \033[0;33mUse lowercase imperative verbs (e.g. 'add support', not 'added support').\033[0m"
     echo -e "Conventional commit prefixes (feat:, fix:, chore:, docs:) are \033[0;31mstrictly forbidden\033[0m."
     echo ""
     exit 1
   fi
   ```
3. Make the hook file executable:
   ```bash
   chmod +x YOUR_FLUTTER_PROJECT/.git/hooks/commit-msg
   ```

Now, any time a commit is generated via CLI, IDE, or AI Agent, the git hook will inspect the message and abort the operation with an error code if the message fails to meet standard guidelines.

---

## 🤝 Contributing & Customization

We encourage modifying these rules to match your organization's specific tech stacks, styling guidelines, and engineering philosophies:

1. **Add Custom Skills**: Create a new directory `<skill-name>` containing a `SKILL.md` defining trigger criteria, guidelines, and formats.
2. **Update the Installer**: Register your new skill in the `SKILLS` array in `install.sh` to make it selectable.
3. **Keep Rules Focused**: Focus each skill on a single, clear architectural objective to prevent AI model context pollution.

---

*Crafted with ❤️ for modular, maintainable, and high-performance Flutter development.*

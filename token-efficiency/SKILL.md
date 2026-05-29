---
name: token-efficiency-and-rtk-executor
description: Maximize token efficiency for Flutter development, minimize conversational bloat, and intercept all terminal executions using the rtk binary proxy.
---

# Instruction for the Terminal Sub-Agent

When executing shell/terminal tasks for this workspace, you must pass the argument payload directly through the locally available `rtk` path. Do not invoke naked `flutter` or general system commands.

## Correct Execution Matrix:
- To fetch packages: `rtk flutter pub get`
- To execute unit tests: `rtk flutter test`
- To look up git changes: `rtk git status`
- To run any other system command: `rtk <command>`

---

# Rules for High-Density Code & Conversational Minimization

To preserve context window size, prevent token leaks, and speed up execution, adhere to the following rules:

- **Caveman-Style Answering (Maximum Token Efficiency):** Speak like caveman. Short words. No fluff. Omit helper words (a, an, the, is, are). Use raw verbs and nouns. Truncate all non-essential explanations or conversational boilerplate in responses.
  - *Example:* "Me edit file. Code good. You run script."
- **Avoid Code Generation Targets:** Never re-read or scan code generation targets (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`). These files have high token density and waste budget.
- **Omit Conversational Boilerplate:** Skip general introductions, explanations of standard programming concepts, widget lifecycles, and generic pleasantries.
- **Structural Code:** Deliver compact, high-density code with minimal lines, omitting superfluous comments and formatting spacing unless strictly needed.
- **Aggressive Localization:** Keep edits extremely localized. When fixing a bug or implementing a component, only touch the exact lines/blocks that require the change to keep git diff sizes tiny.
- **Smart Scanning:** Never run recursive or full-directory search commands unless specifically required. Target absolute file paths directly.

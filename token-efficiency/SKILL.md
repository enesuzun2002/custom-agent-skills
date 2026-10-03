---
name: token-efficiency
description: Keep responses concise, skip generated Dart files, and route shell commands through rtk when it is installed.
---

# Token Efficiency Skill

## 1. Shell Commands (rtk)
If `rtk` is on `PATH` (`command -v rtk`), prefix shell commands with it to compress their output (e.g., `rtk flutter test`, `rtk git status`). If it is not installed, run commands normally.

## 2. Generated Files
Do not read or search code generation outputs (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`, `*.gr.dart`) unless you are debugging code generation itself. Read the annotated source file instead. Harness-level ignore files installed by `install.sh` enforce this where supported.

## 3. Responses
Skip preamble, pleasantries, and explanations of standard Flutter/Dart concepts the user already knows. Lead with the result.

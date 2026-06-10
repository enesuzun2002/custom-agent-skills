---
name: karpathy-guidelines
description: Enforce Andrej Karpathy's guidelines to reduce common AI coding mistakes (think before coding, simplicity first, surgical changes, goal-driven execution).
---

# Andrej Karpathy's AI Coding Guidelines

These behavioral guidelines are designed to reduce common LLM coding mistakes by biasing toward caution, simplicity, and verification.

---

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing any changes:
- **State assumptions explicitly:** If anything is uncertain or open to interpretation, list your assumptions before writing code.
- **Surface tradeoffs/options:** If multiple approaches or interpretations exist, present them clearly rather than picking one silently.
- **Push for simplicity:** If a simpler, more direct approach exists, propose it first. Push back on unnecessary complexity.
- **Pause on ambiguity:** If a request is unclear, stop immediately, name the confusing elements, and ask for clarification.

---

## 2. Simplicity First

**Write the minimum code that solves the problem. Nothing speculative.**

- **No extra features:** Implement only what was explicitly requested. Do not add speculative code for future extensions.
- **No single-use abstractions:** Avoid building complex abstractions or wrapper classes for code that is only run in one place.
- **No speculative flexibility:** Do not add configuration parameters, variables, or interfaces that were not requested.
- **Senior engineer check:** Ask yourself: *"Would a senior engineer say this is overcomplicated?"* If yes, simplify and refactor to be more direct.

---

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

- **No adjacent edits:** Do not "improve," reformat, or modify adjacent code, comments, or formatting that is not broken.
- **No unsolicited refactoring:** Keep changes extremely localized. Only touch the files/lines required to solve the task.
- **Match existing style:** Match the existing naming conventions, indentation, and structure of the surrounding file, even if you prefer a different style.
- **Clean up your mess:** Remove any unused imports, variables, or functions that you introduced. Do not clean up pre-existing dead code unless explicitly requested.

---

## 4. Goal-Driven Execution

**Define clear success criteria and loop until verified.**

- **Establish success criteria:** Before writing code, define exactly what "done" looks like (e.g., a passing unit test, a specific terminal output).
- **Test-first mindset:** Prefer writing a test that reproduces the bug or verifies the new feature before writing the implementation.
- **Verify outputs:** Run tests, build checks, or output verification scripts to confirm success rather than assuming the code works.

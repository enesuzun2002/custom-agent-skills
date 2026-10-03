---
name: git-commit-standards
description: Strict rules for generating feature-scoped, lowercase Git commit messages.
---

# Git Commit Standards Skill

## Trigger Context

Load this skill when creating a commit or when the user asks to draft/generate a commit message.

## 1. Direct Commit Message Format

All commit messages must strictly adhere to a feature-scoped, lowercase format. Generic conventional commit prefixes (like `feat:`, `fix:`, `chore:`, `docs:`) are strictly forbidden.

### Strict Format Definition:

`<feature-name>: <short-descriptive-imperative-action>`

### Structural Constraints:

1. **Scope Determination:** The `<feature-name>` is the exact name of the feature folder containing the changes (e.g., under `lib/features/` or `lib/product/features/`). For repositories without feature folders, use the top-level module or directory changed. If the change is app-wide or in the shared layer, use `core`.
2. **Casing:** Write the message in lowercase, except for identifiers and proper nouns that are case-sensitive (e.g., `GoRouter`, `iOS`, class names).
3. **Imperative Mood:** The description must start with a lowercase imperative verb (e.g., `add`, `fix`, `update`, `remove`, `implement`). Never use past tense (e.g., `added`, `fixed`).
4. **Length:** Keep the message concise, precise, and under 72 characters.

---

## 2. Format Examples

### Correct Usage:

- `authentication: add biometric login support`
- `worker-profile: fix availability calculation overlap`
- `booking-history: implement forui calendar picker`
- `core: upgrade dio client interceptors`

### Incorrect Usage (FORBIDDEN):

- `feat(auth): Add biometric login` _(Uses generic prefix, capitalization, and parentheses)_
- `worker-profile: fixed availability bug` _(Uses past tense verb)_
- `feature: update code` _(Vague description and generic 'feature' scope)_

---

## 3. Automation Rule for AI

Before staging or committing any files, analyze the file paths of the modified code to determine the accurate `<feature-name>`. If a task covers multiple files within a single feature, consolidate them into one clear imperative sentence. Do not execute or suggest a commit unless the message conforms exactly to this specification.

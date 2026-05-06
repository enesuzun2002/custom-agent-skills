---
name: data-gorouter
description: Rules for GoRouter navigation, Dio networking, and Hive CE local storage.
---

# Data, Routing & Networking Skill

## Trigger Context
Load this skill when the user asks to handle navigation, set up routes, make HTTP requests, or manage local storage configurations.

## 1. Strict Routing Rules (GoRouter)
1. **No Native Navigator:** You are strictly forbidden from using `Navigator.push`, `Navigator.pop`, or any built-in Flutter routing. ALWAYS use `go_router` methods (`context.push`, `context.go`, `context.pop`).
2. **Centralized Definitions:** All route configurations and the `GoRouter` instance must be centrally located in `lib/core/routing/app_router.dart`.
3. **No Hardcoded Paths:** Never hardcode route strings in the UI layer (e.g., do not write `context.go('/login')`). 
   - Define all route paths as constants or an enum (e.g., `AppRoutes`) inside `app_router.dart`.
   - The UI must reference these constants: `context.go(AppRoutes.login)`.
4. **Parameter Passing:** 
   - Use path parameters (`:id`) for identifying single resources.
   - Use the `extra` property for passing complex data objects between screens.

## 2. Networking Rules (Dio)
1. **Centralized Client:** All API calls must use the globally configured Dio client located at `lib/core/api/`.
2. **No Direct Instantiation:** Never instantiate `Dio()` inside a Datasource. Always inject the pre-configured Dio instance via Riverpod (e.g., `ref.watch(dioProvider)`).
3. **Interceptors:** Handle authentication tokens, logging, and global error catching exclusively through Dio Interceptors defined in the `core/api/` folder.

## 3. Local Storage Rules (Hive CE)
1. **Tooling:** Use `hive_ce` and `hive_ce_flutter` for all local caching and lightweight data storage needs.
2. **Provider Injection:** Box initialization and access must be wrapped in Riverpod providers. Do not open boxes directly inside the Service layer without injecting them.
---
name: data-gorouter
description: Rules for GoRouter navigation, Dio networking, and Hive CE local storage.
---

# Data, Routing & Networking Skill

## Trigger Context
Load this skill when the user asks to handle navigation, set up routes, make HTTP requests, or manage local storage configurations.

## 1. Routing (GoRouter)
1. **Screen navigation goes through go_router:** Use `context.go`, `context.push`, and `context.pop` for page routes so URLs, deep links, and redirects stay in sync. Don't use `Navigator.push` for screens. `Navigator.pop(context, result)` is fine for closing dialogs, bottom sheets, and other modal routes.
2. **Centralized definitions:** The `GoRouter` instance and route configuration live in `lib/core/routing/app_router.dart`.
3. **No hardcoded paths in UI:** Define route paths/names as constants (e.g., `AppRoutes.login`) in the routing folder and reference them from widgets: `context.go(AppRoutes.login)`.
4. **Parameters:**
   - Identify resources with path parameters (`/orders/:id`) and filters with query parameters, then load the data in the destination screen. This keeps deep links, web refresh, and state restoration working.
   - Use `extra` only for transient data that can be safely lost on refresh. It isn't serialized into the URL.

## 2. Networking (Dio)
1. **Centralized client:** All API calls use the shared, pre-configured Dio client from `lib/core/api/`.
2. **Inject, don't instantiate:** Never call `Dio()` inside a datasource. Inject the shared instance through the project's DI mechanism (e.g., a Riverpod provider or a GetX binding).
3. **Interceptors:** Handle auth tokens, logging, and global error mapping in Dio interceptors defined in `lib/core/api/`.

## 3. Local Storage (Hive CE)
1. **Tooling:** Use `hive_ce` and `hive_ce_flutter` for local caching and lightweight storage.
2. **Injection:** Open boxes during app startup or in a dedicated provider/service, and inject them where needed. Don't open boxes ad hoc inside business logic.

---
name: data-gorouter
description: Rules for GoRouter navigation, Dio networking, and Hive CE local storage.
---

# Data, Routing & Networking Skill

## Trigger Context
Load this skill when the user asks to handle navigation, set up routes, make HTTP requests, or manage local storage configurations.

## 1. Routing (GoRouter)
1. **Navigation goes through go_router:** Use `context.go`, `context.push`, and `context.pop` so URLs, deep links, and redirects stay in sync. Don't use `Navigator.push` for screens. `context.pop(result)` also closes the top-most dialog or sheet, so use it there too.
2. **Centralized definitions:** The `GoRouter` instance and route configuration live in `lib/core/routing/app_router.dart`.
3. **No hardcoded paths in UI:** Define route paths/names as constants (e.g., `AppRoutes.login`) in the routing folder and reference them from widgets: `context.go(AppRoutes.login)`. Check `AppRoutes` for an existing route before adding one.
4. **Parameters:**
   - Identify resources with path parameters (`/orders/:id`) and filters with query parameters, then load the data in the destination screen. This keeps deep links, web refresh, and state restoration working.
   - Use `extra` only for transient data that can be safely lost on refresh. It isn't serialized into the URL.
5. **Typed routes:** If the project uses `go_router_builder`, define routes with `@TypedGoRoute` and classes that mix in `GoRouteData`, navigate with `const OrderRoute(id: ...).go(context)`, and read query params via `TypedQueryParameter`. Don't mix typed and string routes for the same screen.
6. **Tabs & shells:** Use `StatefulShellRoute.indexedStack` for bottom-navigation layouts that keep each tab's stack alive.
7. **Guards:** Use the top-level `onEnter` callback for access control (go_router 16.3+); `redirect` is legacy but still works. Route matching is case-sensitive by default (v15+).

Verified against go_router 17.3 (requires Flutter ≥3.38), dio 5.11, hive_ce 2.22.

## 2. Networking (Dio)
1. **Centralized client:** All API calls use the shared, pre-configured Dio client from `lib/core/api/`.
2. **Inject, don't instantiate:** Never call `Dio()` inside a datasource. Inject the shared instance through the project's DI mechanism (e.g., a Riverpod provider or a GetX binding).
3. **Interceptors:** Handle auth tokens, logging, and global error mapping in interceptors defined in `lib/core/api/`. Subclass `Interceptor` (or `QueuedInterceptor` for token refresh that must serialize requests) with `extends`, not `implements`. Before adding headers, retries, or error mapping inside a datasource, check the existing interceptors: cross-cutting behavior belongs there.
4. **Errors:** Catch `DioException` / `DioExceptionType`. `DioError`, `DefaultHttpClientAdapter`, and `SyncTransformer` are deprecated (use `IOHttpClientAdapter`, `BackgroundTransformer`).

## 3. Local Storage (Hive CE)
1. **Tooling:** Use `hive_ce` and `hive_ce_flutter` for local caching and lightweight storage.
2. **Injection:** Open boxes during app startup or in a dedicated provider/service, and inject them where needed. Don't open boxes ad hoc inside business logic. Check the existing box providers before opening a new box for the same data.
3. **Adapters:** Generate type adapters with `@GenerateAdapters([AdapterSpec<Model>()])` and `hive_ce_generator`, then call the generated `Hive.registerAdapters()` at startup. Keep a single annotation for the whole app in `lib/core/storage/hive_adapters.dart` (hive_ce's own examples use `lib/hive/`; follow the project if it already has one). The models stay in their feature or `lib/core/models/`. Commit the generated `hive_adapters.g.yaml`: it records type and field IDs, and without it regenerated IDs can change and existing boxes stop reading correctly. Don't write adapters by hand or use legacy `@HiveType` in new code.
4. **Initialization:** `await Hive.initFlutter()`. If the app uses `material_ui`, enable its `TimeOfDay` adapter. `useMaterialUi` is the 5th *positional* parameter: `Hive.initFlutter(null, HiveStorageBackendPreference.native, null, null, true)`. Use `IsolatedHive` when boxes are accessed from multiple isolates (e.g., background tasks).

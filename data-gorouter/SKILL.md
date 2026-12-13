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
6. **Tabs & shells:** Use `StatefulShellRoute.indexedStack` for bottom-navigation layouts that keep each tab's stack alive. Its `builder` renders one adaptive shell widget (bottom bar on compact widths, rail/sidebar on wider ones) around the `navigationShell`, switching with `navigationShell.goBranch(index)`. Branch state survives resizes because the shell, not the layout, owns it.
7. **Guards:** Use the top-level `onEnter` callback for access control (go_router 16.3+); `redirect` is legacy but still works. Route matching is case-sensitive by default (v15+).
8. **Unknown routes:** Set `errorBuilder` (or `onException`) to a not-found screen with a way back home, so a bad deep link never shows a blank or crashed screen.
9. **Web URLs:** For web targets, call `usePathUrlStrategy()` (from `package:flutter_web_plugins/url_strategy.dart`) before `runApp` so URLs have no `#`. The hosting must then rewrite every path to `index.html`.
10. **Deep links (https App Links / Universal Links):** Only when the user asks for them:
    - Android: an `<intent-filter android:autoVerify="true">` (VIEW, DEFAULT, BROWSABLE, `https` + host) on `MainActivity`, plus `https://<host>/.well-known/assetlinks.json` with the package name and the release signing SHA-256 (Play App Signing's key, not only the upload key).
    - iOS: `applinks:<host>` in `Runner.entitlements` (Associated Domains), plus `https://<host>/.well-known/apple-app-site-association` (no extension) with `TEAM_ID.bundle.id`.
    - Flutter's built-in deep-link handling passes the URL to go_router. If the app also uses `app_links` (e.g., for Supabase auth callbacks), it owns the links instead: set `FlutterDeepLinkingEnabled` to `NO` in `Info.plist` and `flutter_deeplinking_enabled` to `false` in the manifest `<meta-data>`, then forward the links to the router yourself, so links aren't handled twice.
    - Verify on devices: `adb shell am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "https://<host>/orders/42" <package>` and `xcrun simctl openurl booted https://<host>/orders/42`. Check the app lands on the right screen, cold start included.

Verified against go_router 17.3 (requires Flutter ≥3.38), dio 5.11, hive_ce 2.22.

## 2. Networking (Dio)
1. **Centralized client:** All API calls use the shared, pre-configured Dio client from `lib/core/api/`.
2. **Inject, don't instantiate:** Never call `Dio()` inside a datasource. Inject the shared instance through the project's DI mechanism (e.g., a Riverpod provider or a GetX binding).
3. **Interceptors:** Handle auth tokens, logging, and global error mapping in interceptors defined in `lib/core/api/`. Subclass `Interceptor` (or `QueuedInterceptor` for token refresh that must serialize requests) with `extends`, not `implements`. Before adding headers, retries, or error mapping inside a datasource, check the existing interceptors: cross-cutting behavior belongs there.
4. **Errors:** Catch `DioException` / `DioExceptionType`. `DioError`, `DefaultHttpClientAdapter`, and `SyncTransformer` are deprecated (use `IOHttpClientAdapter`, `BackgroundTransformer`). A failed request throws or returns a typed failure, never `null` or an empty model that the UI shows as "no data".
5. **Large payloads:** `BackgroundTransformer` (Dio's default) already decodes large JSON responses off the UI isolate. If mapping thousands of items into models is also heavy, do it in the datasource with `Isolate.run(() => parseItems(data))` (a top-level or static function), not in a widget.
6. **Platform permissions:** Android release builds need `<uses-permission android:name="android.permission.INTERNET" />` in `android/app/src/main/AndroidManifest.xml` (debug adds it automatically, so it's easy to miss). macOS needs `com.apple.security.network.client` set to `true` in both `DebugProfile.entitlements` and `Release.entitlements`. Check these when "works in debug, fails in release" or "fails on macOS" shows up.

## 3. Local Storage (Hive CE)
1. **Tooling:** Use `hive_ce` and `hive_ce_flutter` for local caching and lightweight storage.
2. **Injection:** Open boxes during app startup or in a dedicated provider/service, and inject them where needed. Don't open boxes ad hoc inside business logic. Check the existing box providers before opening a new box for the same data.
3. **Adapters:** Generate type adapters with `@GenerateAdapters([AdapterSpec<Model>()])` and `hive_ce_generator`, then call the generated `Hive.registerAdapters()` at startup. Keep a single annotation for the whole app in `lib/core/storage/hive_adapters.dart` (hive_ce's own examples use `lib/hive/`; follow the project if it already has one). The models stay in their feature or `lib/core/models/`. Commit the generated `hive_adapters.g.yaml`: it records type and field IDs, and without it regenerated IDs can change and existing boxes stop reading correctly. Don't write adapters by hand or use legacy `@HiveType` in new code.
4. **Initialization:** `await Hive.initFlutter()`. If the app uses `material_ui`, enable its `TimeOfDay` adapter. `useMaterialUi` is the 5th *positional* parameter: `Hive.initFlutter(null, HiveStorageBackendPreference.native, null, null, true)`. Use `IsolatedHive` when boxes are accessed from multiple isolates (e.g., background tasks).

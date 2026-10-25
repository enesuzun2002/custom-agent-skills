---
name: supabase-flutter
description: Rules for Supabase in Flutter: client setup, auth & sessions, database queries with RLS, storage, and edge functions.
---

# Supabase Backend Skill

## Trigger Context
Load this skill when the user asks to set up Supabase, implement sign-in/sign-up or session handling, query or mutate database tables, upload or serve files, or call edge functions.

Verified against supabase_flutter 2.18 (3.0 is still in dev; don't use its APIs).

## 1. Setup & Client
1. **Initialize once:** Call `await Supabase.initialize(url: ..., publishableKey: ...)` in `main()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`. `anonKey` is deprecated; use `publishableKey`.
2. **No hardcoded credentials:** Read the URL and publishable key from `String.fromEnvironment` (`--dart-define` / `--dart-define-from-file`). Never ship the secret (service role) key in the app; it bypasses RLS.
3. **Inject, don't reach for the singleton:** Expose `Supabase.instance.client` once in `lib/core/api/` and inject the `SupabaseClient` through the project's DI (e.g., a Riverpod provider or a GetX binding). Only datasources use the client. Views, notifiers, and controllers never call `Supabase.instance` directly.

## 2. Auth & Sessions
1. **Single source of truth:** Derive auth state from `client.auth.onAuthStateChange` (`AuthState` → `event`, `session`), seeded with `client.auth.currentSession` for the first frame. Don't keep a separate "isLoggedIn" flag.
2. **Route guards:** Redirect on auth state in the router (go_router `onEnter`/`redirect` with a `refreshListenable` fed by the auth stream), not inside screens.
3. **Deep links:** Magic links, email confirmation, password reset, and `signInWithOAuth` need a custom scheme (e.g., `io.supabase.app://login-callback`) registered in the app (via `app_links` platform config) and in the dashboard's Additional Redirect URLs. Pass it as `emailRedirectTo` / `redirectTo`. PKCE is the default flow; don't switch to `AuthFlowType.implicit`.
4. **Native sign-in on mobile:** Prefer `signInWithIdToken(provider: OAuthProvider.google | .apple, idToken: ..., accessToken: ...)` with `google_sign_in` / `sign_in_with_apple` over the browser-based `signInWithOAuth`.
5. **Errors:** Catch `AuthException` in the datasource and map it to domain errors in the service layer. Don't show raw `message` strings to users.
6. **User data:** Keep profile fields in a `public.profiles` table keyed by `auth.users.id`, not in `userMetadata`, which the user can edit.

## 3. Database & RLS
1. **RLS is the security boundary:** Every table in an exposed schema has RLS enabled with explicit policies (using `auth.uid()`). Client-side `.eq('user_id', ...)` filters are for querying, not security.
2. **Typed results:** Select explicit columns (`.select('id, title, created_at')`, not `select()` / `*` in production code) and parse rows into typed `freezed` / `json_serializable` models (or `fromMap` models) inside the datasource. Raw `Map<String, dynamic>` never leaves the datasource; if the domain model differs from the row shape, the service maps the DTO to it.
3. **Query shape:** Use `.single()` when exactly one row must exist and `.maybeSingle()` when it may not. Paginate lists with `.range(from, to)` and order them deterministically with `.order(...)`. Fetch related rows with embedded selects (`'*, author:profiles(name)'`) instead of N+1 queries.
4. **Reuse first:** Before adding a query or datasource, search the existing datasources for the same table and extend them. Before writing a new Postgres function, check `supabase/migrations/` for one that already does the job.
5. **Server logic:** Multi-step or transactional writes go in Postgres functions called with `client.rpc('fn_name', params: {...})`, not in chained client calls.
6. **Errors:** Catch `PostgrestException` (`code`, `message`, `details`) in the datasource. A `42501` error on writes, or an unexpectedly empty result on reads, usually means an RLS policy is missing, not a client bug.
7. **Schema changes:** Keep schema, policies, and functions in `supabase/migrations/` via the Supabase CLI (`supabase migration new`, `supabase db push`). Don't edit production schema only through the dashboard.

## 4. Storage
1. **Store paths, not URLs:** Persist the object path (e.g., `<user_id>/<uuid>.jpg`) in the database and resolve URLs when displaying them.
2. **Private by default:** Use `createSignedUrl(path, expiresInSeconds)` for private buckets. Use `getPublicUrl(path)` only for buckets that are intentionally public.
3. **Policies:** Protect buckets with `storage.objects` RLS policies, typically checking that the first path segment matches `auth.uid()`.
4. **Uploads:** Use `upload` (`File`) on mobile/desktop or `uploadBinary` (`Uint8List`, works on web) with `FileOptions(contentType: ..., upsert: ...)`. Catch `StorageException`.

## 5. Edge Functions
1. **Calling:** Use `client.functions.invoke('fn-name', body: {...})`. It sends the user's JWT automatically; read `response.data` and catch `FunctionException` (`status`, `details`).
2. **Secrets stay server-side:** Third-party API keys, the secret key, and privileged logic (payments, webhooks, admin actions) live in edge functions, never in the Flutter app.

---
name: flutter-testing
description: Unit, widget, and integration tests for Flutter apps: layout, mocking, Riverpod/GetX test setup, pump rules, and a run-and-fix loop.
---

# Flutter Testing Skill

## Trigger Context
Load this skill when writing, fixing, or running tests, when a feature is finished and needs coverage, or when the user asks to test a widget, provider, controller, service, or user flow.

## 1. Layout & Naming
1. Mirror `lib/` under `test/`: `lib/features/cart/business_logic/cart_service.dart` → `test/features/cart/business_logic/cart_service_test.dart`. Every test file ends in `_test.dart`.
2. End-to-end flows go in `integration_test/` (see Section 6). Shared fakes, fixtures, and helpers go in `test/helpers/`. Search there before writing a new fake or `pumpApp` helper.
3. Name tests by behavior: `group('CartService')` → `test('applies the discount when the total exceeds the threshold')`. One behavior per test, Arrange / Act / Assert.

## 2. What to Test First
1. **Pure logic:** Model methods/getters and `lib/core/utils/` functions. Plain `test()`, no mocks.
2. **Services / business logic:** Mock the datasource. Check the mapping (DTO → domain model), the caching, and the mapping of raw exceptions to domain exceptions. Cover each `sealed` variant.
3. **State holders (Notifiers / controllers):** Check the state transitions (loading → data, loading → error) and that mutations call the right service method.
4. **Widgets:** Rendering per state (loading, empty, error, data) and key interactions. Don't test the framework or third-party widgets.
5. **Integration:** Only critical user flows (sign in, checkout). They are slow, so keep them few.

## 3. Mocking
1. **Library:** Follow the project's existing choice. If there is none, use `mocktail` (no code generation). With `mockito`, use `@GenerateNiceMocks([MockSpec<T>()])` and run `dart run build_runner build --delete-conflicting-outputs`. Never read or hand-edit `*.mocks.dart`.
2. **Mock at the boundary:** Mock datasources, `Dio`, `SupabaseClient` wrappers, Hive boxes, and platform plugins. Don't mock models, pure functions, or the class under test.
3. **Async stubs:** Stub `Future`/`Stream` methods with `thenAnswer((_) async => value)`, never `thenReturn`. mocktail needs `registerFallbackValue(...)` for custom types used with `any()`.
4. **Fakes over mocks** for simple contracts with state (an in-memory repository): write a small `Fake...` class in `test/helpers/` that `implements` the interface.
5. Classes that tests replace stay open (no `final`/`base`), as the architecture skills require.

## 4. State Management Setup
**Riverpod:**
- Unit-test providers with `final container = ProviderContainer.test(overrides: [...])`. It is disposed automatically at the end of the test. On Riverpod 2, create a `ProviderContainer` and call `addTearDown(container.dispose)`.
- Replace dependencies with `datasourceProvider.overrideWithValue(mockDatasource)`. Replace notifiers with `notifierProvider.overrideWith(FakeNotifier.new)`.
- Await async providers with `await container.read(featureProvider.future)`. Track transitions with `container.listen(provider, listener, fireImmediately: true)`.
- Riverpod 3 retries failed providers automatically. Pass `retry: (_, __) => null` to the container or `ProviderScope` in error-path tests so they fail fast.
- Widget tests: `pumpWidget(ProviderScope(overrides: [...], child: ...))`.

**GetX:**
- In `setUp`, set `Get.testMode = true` and register fakes with `Get.put<Service>(fakeService)` before building the controller. In `tearDown`, call `Get.reset()`.
- Test controllers directly by calling their methods and asserting on the observable fields. Use `GetMaterialApp` only in widget tests that need routing or snackbars.

## 5. Widget Tests
1. **Shell:** Build widgets through a shared `pumpApp` helper in `test/helpers/`. It wraps the widget in the same theme the app uses (Material `ThemeData` or forui `FTheme`), localizations, and provider overrides, so design tokens and `context.theme` resolve.
2. **Finders:** Prefer `find.byKey(const ValueKey('checkout_button'))` for interactive targets and `find.text` for visible copy. Add `Key`s to widgets that tests target. Avoid `find.byType` when there are several matches.
3. **Pumping:**
   - Static render: one `pumpWidget`, then `expect`.
   - After `tap` / `enterText`: `await tester.pump()` for a single rebuild.
   - Animations, route transitions, and futures: `await tester.pumpAndSettle()`. Never use it with infinite animations (progress indicators, shimmer skeletons) because it times out. Use `pump(const Duration(...))` instead.
   - Long lists: `await tester.scrollUntilVisible(finder, 300)` before interacting.
4. **Screen size:** For responsive layouts, set `tester.view.physicalSize` and `tester.view.devicePixelRatio`, and reset them with `addTearDown(tester.view.reset)`. Test at least one phone and one wide breakpoint.
5. **Navigation (GoRouter):** Build a real `GoRouter` with the screens under test in `MaterialApp.router`, trigger the action, `pumpAndSettle`, and assert on the destination screen.
6. **Network & timers:** Widget tests block real HTTP. Every network dependency must be overridden. Use `tester.runAsync` only for real async I/O (e.g., file decoding).

## 6. Integration Tests
1. Add `integration_test` and `flutter_test` (SDK) as dev dependencies. Call `IntegrationTestWidgetsFlutterBinding.ensureInitialized();` first in `main()`.
2. Drive the real app entry point (`app.main()` or the root widget), using backend overrides or a test environment, never production data.
3. Run with `flutter test integration_test/` on a device or emulator. If the Dart MCP server is available, explore the flow interactively first (launch the app, inspect the widget tree, tap) and then write the steps down as the test.

## 7. Run & Fix Loop
1. Run the narrowest scope first: `flutter test test/path/file_test.dart` (add `--plain-name 'test name'` for one test), then the whole suite before finishing.
2. When a test fails, read the failure, decide whether the test or the code is wrong, and fix that one. Never weaken an assertion, add `skip:`, or delete a test just to make it pass. Say so if you believe the test is wrong.
3. After changing annotated sources, regenerate (`dart run build_runner build --delete-conflicting-outputs`) before running the tests again.
4. Coverage, when asked: `flutter test --coverage` writes `coverage/lcov.info`.

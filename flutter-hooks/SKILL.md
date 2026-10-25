---
name: flutter-hooks
description: Rules for using Flutter Hooks to manage local widget state, controllers, and lifecycles, integrating with hooks_riverpod if Riverpod is present.
---

# Flutter Hooks & Hooks Riverpod Integration Skill

## Trigger Context

Load this skill when the user asks to manage local widget state (e.g., text controllers, animation controllers, focus nodes, scroll controllers), implement/refactor widgets using Flutter Hooks, or combine local hooks with global state management.

---

## 1. Core Principles of Flutter Hooks

Flutter Hooks are used to eliminate boilerplate associated with `StatefulWidget` lifecycles (like `initState`, `dispose`, `didUpdateWidget`) by managing stateful logic in reusable functions (Hooks).

### Rules of Hooks
1. **Only call hooks in `build` method:** Never call hooks in helper methods, callbacks, or conditional blocks. They must be called unconditionally at the top level of the widget's `build` method.
2. **Do not use hooks inside loops or conditions:** Hooks rely on the order of call execution. If a hook call is skipped, the state matching will break.
3. **Extend `HookWidget`:** Use `HookWidget` instead of `StatelessWidget` or `StatefulWidget` when using hooks inside a widget.

---

## 2. Common Hook Guidelines

Use standard hooks to handle common controller lifecycles. Do not manually instantiate controllers that require disposal inside a `StatefulWidget` unless hooks cannot handle it.

* **Text Controllers:** Use `useTextEditingController()` to automatically instantiate, persist, and dispose `TextEditingController`.
* **Focus Nodes:** Use `useFocusNode()` to automatically handle lifecycle of `FocusNode`.
* **Scroll Controllers:** Use `useScrollController()` to handle scrolling behaviors.
* **Animation Controllers:** Use `useAnimationController()` to manage transition animations, durations, and tickers.
* **Tab Controllers:** Use `useTabController()` for tab-based navigation configurations.
* **Local Simple State:** Use `useState(initialValue)` for simple local state that does not need a full state notifier (e.g., password visibility toggles, simple boolean flags).
* **Side Effects:** Use `useEffect(effect, keys)` to run initialization or side effects. The clean-up callback returned by `effect` acts as the `dispose` block.
* **Memoized Computations:** Use `useMemoized(valueBuilder, keys)` to cache expensive operations or instances across builds; `useCallback(fn, keys)` for stable callbacks.
* **Listening & Debouncing:** `useValueListenable(listenable)` rebuilds on changes; `useOnListenableChange(listenable, callback)` runs a callback without rebuilding; `useDebounced(value, duration)` returns the value after it stops changing. Don't hand-roll `Timer` debouncing.
* **Other Lifecycles:** `usePageController`, `useSearchController`, `useAppLifecycleState` / `useOnAppLifecycleStateChange`, `useOnStreamChange`, `useAutomaticKeepAlive`, `usePrevious`.
* **Custom Hooks:** Before writing one, check the built-ins above and the project's shared hooks (e.g., `lib/core/hooks/`). Extract a custom `use*` function when the same hook combination appears in two widgets.
* **Deprecated:** `useIsMounted` → check `context.mounted`; `useExpansionTileController` → `useExpansibleController`; `useMaterialStatesController` → `useWidgetStatesController`.

Verified against flutter_hooks 0.21 and hooks_riverpod 3.4.

---

## 3. Integration with Riverpod (Hooks Riverpod)

If the **`riverpod-app-architecture`** skill is installed or if the project uses Riverpod, combine them using the **`hooks_riverpod`** library to ensure clean dependency injection and reactive local state.

### Rules of Hooks + Riverpod
1. **Extend `HookConsumerWidget`:** Replace both `ConsumerWidget` and `HookWidget` with `HookConsumerWidget`.
2. **Accessing Ref:** Implement the build method as `Widget build(BuildContext context, WidgetRef ref)`. You can call hooks and read/watch providers in the same block.
3. **Stateful Hook Consumer:** For rare cases that require native stateful lifecycles along with hooks and providers, extend `StatefulHookConsumerWidget`; its state class extends `ConsumerState<T>` and can call hooks in `build`.
4. **Local Consumption:** Use `HookConsumer` for inline scope-limited consumer widgets that need access to both hooks and providers without rewriting the parent widget structure.

### Code Sample: Standard HookConsumerWidget
```dart
// Use the project's Material import: package:material_ui/material_ui.dart or package:flutter/material.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SearchInputWidget extends HookConsumerWidget {
  const SearchInputWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Flutter Hooks for local UI controller lifecycles
    final controller = useTextEditingController();
    final focusNode = useFocusNode();

    // 2. Debounce the typed text, then push it to the Notifier (searchProvider exposes setQuery)
    final text = useValueListenable(controller).text;
    final debouncedText = useDebounced(text, AppDurations.debounce);
    useEffect(() {
      if (debouncedText != null) {
        ref.read(searchProvider.notifier).setQuery(debouncedText);
      }
      return null;
    }, [debouncedText]);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      decoration: const InputDecoration(
        labelText: 'Search...',
        suffixIcon: Icon(Icons.search),
      ),
    );
  }
}
```

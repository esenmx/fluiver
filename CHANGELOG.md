# Changelog

## Unreleased

### Breaking

- Removed `TimeOfDay.onDate`, and fluiver no longer depends on `material_ui`.
  Migrate `time.onDate(date)` to
  `DateTime(date.year, date.month, date.day, time.hour, time.minute)`, or
  `DateTime.utc(...)` with the same arguments when `date` is UTC, which is what
  `onDate` did. An app that imports `package:material_ui` and got it only
  through fluiver adds it to its own `pubspec.yaml`
  (`flutter pub add material_ui`).

## 6.1.2 - 2026-12-05

### Changed

- Requires Dart 3.14 (was 3.13) and Flutter 3.50 (was 3.47).
- The README leads with `Grid` as a single render object that replaces an inline
  `GridView(shrinkWrap: true)`, and names extension members with their type
  (`Enum.byNameOrNull`, `Iterable.intersperse`). The agent skill triggers on the
  problems it solves, drops general Flutter inset advice, and names the errors
  `Grid`, `slidingWindows`, `LRUCache`, `LatestOnly` and `FastHash` throw.

## 6.1.1 - 2026-11-27

### Changed

- Shortened the README, moved detailed guides into `doc/`, and added a lossless
  animated demo (`doc/demo.webp`).

## 6.1.0 - 2026-11-27

### Added

- `UnfocusOnTapOutside` unfocuses the active text field on outside touch tap-up
  without interfering with scrolling, dragging, or gesture disambiguation. On
  touch, it waits for pointer up and cancels if the pointer moves past touch
  slop, is cancelled, is held for `kLongPressTimeout` or longer, or stops a
  moving scrollable (a fling or `animateTo`); mouse and other pointers keep
  Flutter's default pointer-down behavior, and `TextFieldTapRegion` / per-field
  `onTapOutside` continue to work as usual. Supports `enabled: false` for
  subtree opt-out.

## 6.0.0 - 2026-11-26

### BREAKING

- Zero-argument reads are getters again, reverting 5.0.0: `DateTime.isToday`,
  `isTomorrow`, `isYesterday`, `inThisYear`, `ScrollController.atTop`,
  `atBottom` and `Color.contrastText`. Migration: drop the `()` at each call
  site (`date.isToday`, `controller.atTop`, `color.contrastText`).
  `DateTime.truncateTime()` becomes the getter `dateOnly`: `d.truncateTime()` →
  `d.dateOnly`; its extension `DateTimeMerge` is renamed `DateTimeDateOnly`
  (`DateTimeMerge(d)` → `DateTimeDateOnly(d)`). The generic `whereKeyType<T>()`
  and `whereValueType<T>()` stay methods, since a getter can't take a type
  argument. The README and the agent skill use the getters.
- Renamed `Color.darken` to `darker` and `Color.lighten` to `lighter`, with no
  alias. `package:flex_color_scheme` exports its own `darken([int amount = 10])`
  and `lighten` on `Color`, so an app importing both could not call either
  without an extension override (`ambiguous_extension_member_access`). The two
  are not the same operation: flex takes a whole percent, silently returns the
  color for amounts of 0 or less and opaque black or white above 100, rounds to
  8 bits and returns sRGB; fluiver's `amount` is a lightness fraction in
  `[0, 1]`, keeps the color space and full precision, and throws on misuse. The
  same `color.darken(1)` meant 1% darker in flex and black in fluiver.
  Migration: `c.darken()` → `c.darker()`, `c.lighten(0.2)` → `c.lighter(0.2)`;
  the amount keeps its meaning.
- Removed `LegacyTimeOfDayOnDate`, the `onDate` extension on
  `package:flutter/material.dart`'s `TimeOfDay`. Flutter 3.50 deprecates that
  library; use `TimeOfDayOnDate.onDate` on `package:material_ui`'s `TimeOfDay`.
- Renamed `Iterable.separated` to `intersperse`, with no alias.
  `package:collection` 1.20.0-wip adds its own `Iterable.separated(value)` and
  `List.separated(value)`, so with both packages imported the old call stops
  compiling. `intersperse` still takes `(int index) => separator`.
- `Grid.count` and `Grid.extent` throw `ArgumentError` in every build mode for a
  `crossAxisCount`, `childAspectRatio` or `maxCrossAxisExtent` that isn't
  positive, and for a spacing or `mainAxisExtent` that is negative or not finite
  (previously a debug-only framework assert, or nothing at all, then negative
  sizes or NaN rects).
- `TickerBuilder.builder` takes a third argument, `Widget? child`: the new
  optional `TickerBuilder.child`, built once and handed back every frame, as in
  `AnimatedBuilder`. Migration: add the parameter to each builder
  (`(context, elapsed) =>` → `(context, elapsed, _) =>`).
- A negative `Grid.padding` reports `ArgumentError` when the grid builds, and
  `RenderGrid` throws it from its constructor and its `padding` setter
  (previously a debug-only overflow report, and nothing in release).
- `Grid` clips children that overflow a bounded box, and debug builds report the
  overflow and paint the striped indicator. A test that overflowed unnoticed now
  fails with a `FlutterError`.
- A negative duration now fails instead of being accepted silently:
  `Future.timeoutOrNull` and `NetworkProbe.checkConnection` throw
  `ArgumentError` (on web too, ahead of `UnsupportedError`), and
  `ScrollTrackingExpandable` reports `ArgumentError` when it builds, because its
  constructor is `const`.
- `ScrollController.animateToTop` and `animateToBottom` throw `ArgumentError`
  unless `duration` is positive. Zero is rejected too: the framework asserts
  against it in debug, and without asserts it raised a `LateError`.
- A second `dispose()` on `Debounce`, `ThrottleFirst`, `ThrottleLast` or
  `ThrottleLatest` throws `StateError`, like `LocaleListener` and
  `BrightnessListener`.
- `Color.contrastText` throws `ArgumentError` when a channel is outside
  `[0, 1]`, as `darker` and `lighter` do (previously a debug-only
  `AssertionError`, and a guess in release).

### Added

- `ViewInsetsPadding` pads its child by the keyboard insets no ancestor has
  consumed and removes them below, so nothing pads twice: modal sheet content, a
  `Scaffold(resizeToAvoidBottomInset: false)` body without a bottom bar or with
  `extendBody: true`, or an input bar in `Scaffold.bottomNavigationBar`. It pads
  nothing in a resizing `Scaffold` body, a `Dialog` or a nested
  `ViewInsetsPadding`, keeps exactly the home-indicator padding the keyboard
  leaves uncovered, and throws `StateError` without a `MediaQuery`.
  Widgets-only, so Cupertino apps can use it.
- `StatusBarHeader(color:, child:)` is an opaque header for a screen without an
  `AppBar`: it fills the width its parent allows, paints `color` behind the
  status bar, pads `child` below it and side cutouts, and sets status-bar icons
  that contrast `color` on iOS and Android, following `Color.contrastText`. It
  throws `ArgumentError` for a translucent or out-of-gamut color, `StateError`
  without a `MediaQuery` or when an ancestor already consumed the status-bar
  inset (a `SafeArea`, an `AppBar`, a `ListView`'s padding, a modal sheet), and
  `FlutterError` under an unbounded width, like `Grid`.
- `Debounce`, `ThrottleLast` and `ThrottleLatest` gain `flush()`, `cancel()` and
  `isPending` for the task they hold: `flush()` runs it now, `cancel()` drops it
  and keeps the object, `isPending` tells whether one is waiting. `dispose()`
  still drops a waiting task, so `flush()` first where the last call must not be
  lost (autosave, saving a scroll position). On `ThrottleLatest`, `flush()`
  starts a new window and `cancel()` leaves the current one running.
- `LatestOnly` delivers only the newest call's outcome:
  `await latest(() => api.search(query))` returns `null` when a newer call
  started or `dispose()` ran before it answered, so a slow old response can't
  replace a newer one. A superseded call's error is dropped as well; results
  must be non-nullable.
- `StatusBarIcons.light` and `StatusBarIcons.dark`: status-bar-only
  `SystemUiOverlayStyle`s equal to what a Material 3 `AppBar` derives. Unlike
  `SystemUiOverlayStyle.light` and `.dark`, they leave the Android navigation
  bar alone.

### Changed

- Requires `material_ui: ^1.11.1` (was `^1.6.0`). Its Dart and Flutter floors
  are the same, so fluiver's are unchanged.

### Fixed

- `LRUCache` eviction is truly O(1), on a `HashMap` plus a doubly linked list:
  it scanned past removed entries, so an evicting write slowed down as the
  capacity grew. The API, key equality and recency order are unchanged.
- `ScrollTrackingExpandable` with `duration: Duration.zero` reveals the child on
  expansion.
- `Color.contrastText` works on in-range extended sRGB colors in debug too.
- `LRUCache` names `maxEntries` in the `ArgumentError` it throws.
- Docs: `NetworkProbe.checkConnection` returns `false` on `SocketException`
  alone. A connect timeout is one; the `TimeoutException` the docs also named is
  never thrown.
- Docs: `TickerBuilder`'s elapsed time keeps counting while an ancestor
  `TickerMode` mutes it; only `enabled: false` holds it.
- Docs: `TextEditingController.text = ...` makes the selection invalid (offset
  `-1`) rather than moving the caret to `0`, and a focused field then repairs
  it: caret at the end on mobile and multiline, select-all on single-line
  desktop.

## 5.0.1 - 2026-10-16

### Changed

- The README opens with what the package does, why to use it and a short
  example. Every Dart sample in the README and the agent skill is analyzed with
  the package's lints and fits pub.dev without scrolling sideways.

## 5.0.0 - 2026-10-15

### Breaking

- `TimeOfDayOnDate` (`onDate`) now extends
  `package:material_ui/material_ui.dart`'s `TimeOfDay`. Callers still using
  `package:flutter/material.dart`'s `TimeOfDay` with explicit
  `show TimeOfDayOnDate` or `TimeOfDayOnDate(tod)` overrides should switch to
  `LegacyTimeOfDayOnDate` (plain barrel imports with implicit `.onDate` resolve
  automatically).
- Added `material_ui: ^1.6.0` as a runtime dependency.
- Removed deprecated `DateTime.withTimeOfDay` (use `time.onDate(date)`).
- Extension getters are now methods: `DateTime.isToday`, `isTomorrow`,
  `isYesterday`, `inThisYear`, `ScrollController.atTop`, `atBottom`, and
  `Color.contrastText`. Migration: add `()` at each call site (`date.isToday()`,
  `controller.atTop()`, `color.contrastText()`).
- `Debounce`, `ThrottleFirst`, `ThrottleLast`, and `ThrottleLatest` throw
  `StateError` in all build modes when called after `dispose()` (previously a
  debug-only `FlutterError`; release builds silently scheduled the task).
- `DisposableBagException.errors` and `stackTraces` are unmodifiable.
- `DisposableBag.add` after `dispose()` has settled throws `StateError`
  (previously it ran the disposer immediately and dropped its error into the
  zone). Every `dispose()` call returns the same future, so a second call during
  an in-flight dispose waits for the release and sees its
  `DisposableBagException` (previously it returned at once). Calling `dispose()`
  from one of the bag's own disposers, directly or through another bag's
  disposer, throws `StateError` instead of waiting on itself.
- `Debounce`, `ThrottleFirst`, `ThrottleLast`, and `ThrottleLatest` throw
  `ArgumentError` for a negative duration (previously treated as zero).
- `Color.darken` and `Color.lighten` throw `RangeError` when `amount` is outside
  `[0, 1]` or `NaN` (previously clamped), and `ArgumentError` when a channel is
  outside `[0, 1]` (previously clipped); map extended-sRGB colors into gamut
  first.
- `TextEditingController.setTextAndCaret` throws `RangeError` when `caret` is
  outside `0..text.length` (previously clamped).
- `ScrollController.atTop()`, `atBottom()`, `animateToTop`, and
  `animateToBottom` throw `StateError` when no scroll view is attached, like
  `ScrollController.position` (previously `false` / a no-op).
- `Future.timeoutOrNull` is only available on `Future<T>` with a non-nullable
  `T`, so `null` always means the timeout elapsed.
- `NetworkProbe.checkConnection` throws `UnsupportedError` on web (previously
  returned `navigator.onLine`); use `NetworkProbe.isBrowserOnline()`.
- `Grid` reports an unbounded cross axis in every build mode (previously a
  debug-only assert).
- `Iterable.windowed` is now `slidingWindows` (extension
  `IterableSlidingWindows`), and `Object.let` is now `into` (extension
  `ObjectInto`): the old names clashed with `package:dartx`'s `windowed` and
  other packages' `.let`. Migration: rename the call sites.
- `LocaleListener` and `BrightnessListener` register themselves with
  `WidgetsBinding` on construction and stop on `dispose()`, like
  `AppLifecycleListener`; a second `dispose()` throws `StateError`. They are no
  longer `WidgetsBindingObserver`s, so a leftover
  `WidgetsBinding.instance.addObserver(listener)` fails to compile instead of
  double-firing. Migration: delete the `addObserver`/`removeObserver` calls and
  call `listener.dispose()`.
- `Debounce`, `ThrottleFirst`, `ThrottleLast`, `ThrottleLatest`, `LRUCache`,
  `DisposableBag`, `DisposableBagException`, `LocaleListener`, and
  `BrightnessListener` are `final` classes: they can't be extended or
  implemented outside fluiver.

### Added

- `LegacyTimeOfDayOnDate` (`onDate`) for `package:flutter/material.dart`'s
  `TimeOfDay`.
- `NetworkProbe.isBrowserOnline()` returns the browser's `navigator.onLine` on
  web and throws `UnsupportedError` elsewhere.

### Changed

- Decoupled `Color`, `DateTime`, `Iterable`, `TextFieldBuilders`, and
  `DisposableBag` from `package:flutter/material.dart` runtime imports.

### Fixed

- `DateTime.isWithinFromNow` throws `ArgumentError` when `duration` is negative.
- `DisposableBag.dispose` runs and awaits disposers registered re-entrantly
  during an in-flight `dispose()` call inline.
- `NetworkProbe.checkConnection` calls `socket.destroy()` instead of
  `await socket.close()`, preventing hangs when a peer accepts the TCP handshake
  and never sends `FIN`.
- `ScrollTrackingExpandable` coalesces post-frame scroll callbacks to at most
  one per frame and uses an animation status listener so rapid
  collapse/re-expand toggles and `duration: Duration.zero` collapses reliably
  update offstage state.

## 4.2.0 - 2026-10-04

### Added

- Web and Wasm support: `NetworkProbe` sits behind a conditional import, so
  `package:fluiver/fluiver.dart` no longer reaches `dart:io`.
- `DateTime.age({DateTime? at})` takes an optional reference date.
- `LRUCache.peek`, `values` and `entries`.
- `DisposableBagException.stackTraces`.
- `TickerBuilder(enabled:)` pauses and resumes the ticker.

### Changed

- Requires Dart 3.13 / Flutter 3.47 (was Dart 3.10, no Flutter floor).
- Sources are per-file libraries re-exported by `package:fluiver/fluiver.dart`;
  that import is unaffected.
- `DateTime.withTimeOfDay` is deprecated; use `TimeOfDay.onDate(date)`.
- Agent skill renamed `skills/flutter-fluiver` → `skills/fluiver-usage`, so
  `dart run skills@ get --package fluiver --all` installs it.
- pubspec drops the dead `homepage` and the redundant `documentation` link.
- `age()` reads each date's calendar fields as stored: a local date of birth
  saved with `.toUtc()` now reads as the previous day east of UTC, so it counts
  the new year on the eve of the birthday. Call `.toLocal()` on it first.

### Fixed

- `NetworkProbe.checkConnection` on web returns `navigator.onLine` instead of
  always `true`.
- `Color.contrastText` returns the higher-contrast of black/white; the old 0.5
  luminance cutoff picked the worse one for mid tones (e.g. `Colors.blue` now
  gets black text).
- `darken`/`lighten` keep the colour space and sub-8-bit channel precision
  instead of rounding to 8 bits; channels outside `[0, 1]` (extended sRGB) are
  still clipped.
- `age()` no longer counts a UTC date of birth a day early west of UTC.
- `LRUCache.keys` returns a snapshot: reading each value while iterating it no
  longer throws `ConcurrentModificationError`.
- `ThrottleFirst` and `ThrottleLatest` open the window before running the task,
  so re-entrant or throwing tasks can't bypass it and `ThrottleLatest.dispose`
  leaves no timer pending.
- `ThrottleLast` keeps a call made while its task runs.
- `ScrollController` edge helpers work with several attached scroll views.
- `windowed` throws `RangeError` at the call, not on first iteration.
- A collapsed `ScrollTrackingExpandable` child is offstage: not focusable,
  hidden from semantics, tickers muted.
- README, skill and API-doc snippets compile; `FastHash` documents its UTF-16
  input.

## 4.1.0

- **Changed** — `DisposableBag.dispose` invokes disposers in registration order
  but awaits `Future`-returning ones together, so disposal takes as long as the
  slowest disposer instead of the sum, a stalled async disposer no longer
  starves the ones after it, and synchronous disposers queued behind an async
  one now run inside `dispose()` rather than after the async one settles. Steps
  that must wait for a previous async step (flush, then close) belong in one
  closure. `DisposableBagException.errors` stays in registration order.
- **Changed** — `LRUCache` hits cost one hash lookup instead of two (redundant
  `containsKey` probe removed).

## 4.0.0

Strips every API whose job the framework or core libraries already do — fluiver
keeps only genuine gaps.

- **Removed** — `AppLifecycleObserver`. The framework's `AppLifecycleListener`
  is the same wrapper with more granular callbacks:
  `AppLifecycleListener(onStateChange: (s) => ...)`.
- **Removed** — `DateTime.toTimeOfDay()`. Identical to the framework's
  `TimeOfDay.fromDateTime(dt)`.
- **Removed** — `Map.any` / `Map.every` / `Map.firstWhereOrNull`. Sugar over
  `map.entries`: `entries.any((e) => ...)`, `entries.every((e) => ...)`, and
  `entries.firstWhereOrNull(...)` via `package:collection`.
- **Renamed** — `LocaleObserver` → `LocaleListener`, `BrightnessObserver` →
  `BrightnessListener`, matching the framework's `AppLifecycleListener` naming.
- **Breaking** — `FlexGrid` is now `Grid` (`RenderFlexGrid` → `RenderGrid`),
  configured by the same `SliverGridDelegate` family as `GridView` for DX and
  agent predictability: `Grid(gridDelegate: ...)` takes any delegate (custom
  ones included), `Grid.count(...)` / `Grid.extent(...)` mirror `GridView.count`
  / `GridView.extent`. Migrate `FlexGrid(crossAxisCount: 3, ...)` →
  `Grid.count(crossAxisCount: 3, ...)`; the delegate's `mainAxisExtent`
  **overrides** `childAspectRatio` (the `GridView` contract, replacing the old
  additive behavior).
- **Added** — `Grid` covers what `GridView(shrinkWrap: true)` cannot: real
  intrinsics (no hard-coded estimates; unbounded extents shrink-wrap to child
  intrinsics), exact `computeDryLayout` and `computeDryBaseline`, first-child
  baseline, `debugFillProperties`, RTL cross-axis reversal matching `GridView`,
  a descriptive `FlutterError` under an unbounded cross axis, and degenerate
  constraints clamping cells to zero instead of negative.
- **Breaking** — `platformDispatch`'s `macOS` parameter is now `macos`, matching
  its all-lowercase siblings (`android`, `ios`, `linux`, …) — the name agents
  and autocomplete-blind humans guess first.
- **Breaking** — `NetworkProbe.hasConnection` → `checkConnection` (verb — it's
  an async probe, not a cheap property). Gains `host`/`port` (default unchanged:
  `1.0.0.1:53`) for self-hosted probe endpoints, its first tests, and the
  default `timeout` rises 2s → 3s so a lossy mobile network surviving two SYN
  retransmits still reports `true`.
- **Changed** — `RenderGrid` and `TickerBuilder` internals follow framework
  conventions: getter/field/setter property clusters, delegate relayout via
  `SliverGridDelegate.shouldRelayout`, named tick handler created in `initState`
  (side effects moved out of the `setState` closure).
- **Changed** — `unawaited_futures`/`discarded_futures` lints disabled
  package-wide: fire-and-forget futures in sync lifecycle methods are dropped
  bare, framework-style; `NetworkProbe` now awaits `socket.close()` before
  reporting reachability.

- **Fixed** — `TextEditingController.setTextAndCaret` now clamps `caret` to
  `0..text.length` instead of producing an out-of-range selection.
- **Changed** — `LRUCache` throws `ArgumentError` for `maxEntries <= 0` in all
  build modes (was a debug-only assert).
- **Changed** — `FastHash.fnv1a` iterates code units by index, avoiding an
  iterator allocation per call.
- **Changed** — `FastHash.fnv1a` now runs on Wasm builds (native 64-bit ints
  there); only JS web throws `UnsupportedError`.
- **Changed** — `Debounce`/`Throttle*` `dispose()` drops pending task references
  (no closure retention), and calling a disposed instance throws `FlutterError`
  in debug mode.
- **Changed** — a `Grid` given `EdgeInsetsDirectional` padding with no ambient
  `Directionality` now asserts in debug mode (framework behavior) instead of
  silently resolving as LTR.
- **Fixed** — an empty `Grid`'s cross-axis intrinsics no longer include phantom
  `crossAxisSpacing`; they report padding only.
- **Fixed** — `windowed(0)` (and `step: 0`) now throws
  `RangeError: size: must be > 0` instead of a misleading `-1` message.
- **Changed** — dropped the unused `meta` dependency.

Kept deliberately, verified against Flutter 3.41 / Dart 3.11: `truncateTime()`
(unlike `DateUtils.dateOnly` it preserves UTC-ness), `windowed`
(`package:collection` only has non-overlapping `slices`), `timeoutOrNull`
(`package:async` has no equivalent), `Map.where`/`whereKeyType`/`whereValueType`
(return a `Map`, narrow the static type), `separated` (Flex `spacing` only
covers blank gaps, not separator widgets), `byNameOrNull` (core's
`asNameMap()[name]` allocates a map per lookup and spells a simple scan
sideways).

## 3.3.1

- Not documented.

## 3.3.0

- **Added** — `ScrollTrackingExpandable` widget: animated expand/collapse that
  keeps the growing bottom edge visible in the nearest `Scrollable` while
  expanding, with `scrollOffset` for extra breathing room below.

## 3.2.3

- **Fixed** — SDK compatibility fix in `NetworkProbe` by replacing type-directed
  enum shorthand `.IPv4` with fully qualified enum reference.
- **Fixed** — Rescheduling timing bug in `ThrottleLatest`.
- **Fixed** — Memory leak in `ThrottleLast` by clearing callback references
  post-execution.
- **Fixed** — Native resource leak in `TickerBuilder` by disposing of ticker
  binding resources properly.
- **Fixed** — Exception safety in `DisposableBag` to prevent a single failing
  disposer from blocking subsequent disposers, raising `DisposableBagException`
  containing all errors at the end.
- **Fixed** — Timezone-safety alignment in `DateTimeCheck.age()` and
  `TimeOfDayOnDate.onDate()`.
- **Added** — Intrinsic height and width measurement calculations on
  `FlexGrid`'s custom `RenderBox` (`RenderFlexGrid`).
- **Changed** — Optimized lookup efficiency in `Map.entryOf` and generic
  compile-safety in `EnumIndexComparable`.

## 3.2.2

- **Fixed** — `FastHash.fnv1a`'s 64-bit offset-basis literal broke compilation
  on web targets (including `flutter widget-preview`). Now split into
  web-representable halves (bit-exact on the VM); throws `UnsupportedError` on
  web instead of corrupting hashes.

## 3.2.1

- **Changed** — Dropped `@useResult` from `Object.let`; the result can now be
  safely ignored (e.g. side-effecting transforms) without an analyzer warning.
- **Changed** — LLM artifact moved from a path-scoped rule to a
  description-triggered skill (`tool/claude/flutter-fluiver/SKILL.md`); loaded
  by relevance instead of on every `lib/` / `test/` file.

## 3.2.0

- **Added** — `LRUCache.putIfAbsent(K key, V Function() ifAbsent)`. Lazy compute
  on miss; hit promotes the entry to most-recently-used.
- **Added** — `DisposableBag.addAll(Iterable<FutureOr<void> Function()>)`.
  Bulk-register disposers; same semantics as repeated `add`.
- **Changed** — Rule file no-overlap callout narrowed to `package:collection`
  and `package:async`.

## 3.1.0

- **Added** — `Color.darken([amount])`, `Color.lighten([amount])`,
  `Color.contrastText`. HSL-based; `contrastText` picks black or white via
  luminance.
- **Added** — `ScrollController.atTop`, `.atBottom`,
  `.animateToTop({duration, curve})`, `.animateToBottom({duration, curve})`.
  `hasClients`-safe.
- **Added** — `Future<T>.timeoutOrNull(Duration)` → `Future<T?>`. Null on
  timeout, errors still propagate.
- **Added** — `Iterable<E>.windowed(int size, {int step = 1})`. Stepped sliding
  window; drops partial trailing window.
- **Added** — `TextEditingController.setTextAndCaret(String, {int? caret})`.
  Avoids the `controller.text = ...` caret-reset papercut.
- **Changed** — LLM artifact moved from `rules/fluiver.md` to
  `rules/flutter-fluiver.md`. Namespaced with the `flutter-` prefix.
- **Removed** — `PaddedFlex` / `PaddedRow` / `PaddedColumn` widgets. Use
  `Padding(padding: ..., child: Column(children: [...]))` / `Row` — LLMs reach
  for this natively.
- **Removed** — `IterableEnum.byNameOrElse(name, orElse: ...)`. Use
  `Enum.values.byNameOrNull(name) ?? .fallback` — Dart shorthand handles the
  fallback.

## 3.0.0 (not published)

**Breaking — utility-library pivot.** The "single-dot shortcut" framing collided
with LLM-assisted development: agents do not know the extensions exist, default
to stdlib forms, and teaching the API costs input tokens on every turn. The
sugar layer had to go. What remains is substance — things the SDK is genuinely
missing. Ships a compact rule file at `rules/fluiver.md` for consumer projects
to load into their LLM agent.

- **Removed** — `extensions/build_context.dart` (`context.primaryColor`,
  `context.titleLargeTextStyle`, `context.screenWidth`, `context.isThemeDark`,
  …). Use `Theme.of(context).colorScheme.primary`,
  `Theme.of(context).textTheme.titleLarge`, `MediaQuery.sizeOf(context).width`,
  `Theme.of(context).brightness == Brightness.dark`.
- **Removed** — `extensions/text_style.dart` (`withColor`, `withWeight400`,
  `withSize`, `withUnderline`, …). Use
  `style.copyWith(color: ..., fontWeight: FontWeight.w400, fontSize: ...)`.
- **Removed** — `extensions/edge_insets.dart` (`addLeft`, `onlyTop`, `setRight`,
  `withStatusBarMargin`, …). Use `EdgeInsets.only(...)`, `.copyWith(...)`,
  `MediaQuery.viewPaddingOf(context).top`.
- **Removed** — `extensions/border_radius.dart` (`addAll`, `onlyTopLeft`,
  `setBottomRight`, …). Use `BorderRadius.only(...)`, `.copyWith(...)`.
- **Removed** — `extensions/bool.dart` (`toInt`). Use `b ? 1 : 0`.
- **Removed** — `extensions/date_time.dart` arithmetic (`addYears`, `addMonths`,
  `addWeeks`, `addDays`, `addHours`, `addMinutes`, `addSeconds`). Use
  `dt.add(Duration(days: N))` / `DateTime(y + n, m, d)`.
- **Removed** — `extensions/key.dart` (`validateAndSave` on
  `GlobalKey<FormFieldState<T>>`). Use
  `if (k.currentState!.validate()) k.currentState!.save();`.
- **Removed** — `extensions/flutter_enums.dart` (`Axis.reverse`,
  `TextDirection.reverse`, `Brightness.reverse`, `Orientation.reverse`). Use
  inline ternary.
- **Removed** — `extensions/string.dart` (`capitalize`, `capitalizeAll`,
  `initials`, `safeSubstring`). Inline.
- **Renamed** — `fastHash(s)` → `FastHash.fnv1a(s)`. Namespace, algorithm-named,
  future-proof for other hashes.
- **Renamed** — `hasDeviceConnection()` →
  `NetworkProbe.hasConnection({timeout})`. Namespaced; `timeout` is now
  configurable.
- **Renamed** — `platformSpecific<T>(...)` → `platformDispatch<T>(...)`. Clearer
  name; matches `compute` / `dispatch` mental model.
- **Renamed** — `disabledInputCounterBuilder` →
  `TextFieldBuilders.disabledCounter`. Namespaced; room for more `TextField`
  helpers.
- **Renamed** — `TimeOfDay.todayAt()` → `TimeOfDay.onDate(DateTime date)`. Takes
  the calendar day explicitly — testable, no hidden `DateTime.now()`.
- **Fixed** — `Map.entryOf(k)` distinguishes "key absent" from "key present with
  null value"; previously returned `null` for both. `{'a': null}.entryOf('a')`
  now returns `MapEntry('a', null)`.
- **Fixed** — `DateTime.isTomorrow` / `isYesterday` used `Duration(days: 1)`
  (24h), which crosses DST fall-back days incorrectly. Now uses calendar-day
  arithmetic (`DateTime(y, m, d ± 1)`).
- **Fixed** — `NetworkProbe.hasConnection` short-circuits to `true` on web
  (previous `dart:io.Socket` call would have thrown at runtime), narrows its
  catch to `SocketException` / `TimeoutException` (no more swallowing
  programming bugs), and exposes the timeout as a parameter.
- **Fixed** — `PaddedFlex.textDirection` / `textBaseline` default to `null` —
  `Flex` resolves from ambient `Directionality`. Previously hardcoded
  `TextDirection.ltr` broke RTL layouts.
- **Fixed** — `TickerBuilder.initState` calls `super.initState()` before
  starting the ticker.
- **Fixed** — `ThrottleLast._last` initialized to a no-op closure instead of
  `late VoidCallback`.
- **Fixed** — `Let<T>` extension is now bounded to `T extends Object`, so `.let`
  no longer pollutes autocomplete on nullable receivers. Use `?.let(...)` for
  null-aware chaining.
- **Added** — `LRUCache<K, V>(maxEntries: N)`. Bounded least-recently-used
  cache; O(1) reads / writes / eviction; reads / writes promote.
- **Added** — `DisposableBag`. Collect `dispose` / `cancel` / `close` closures
  and flush in registration order with a single `dispose()`. Idempotent; adding
  after dispose runs the closure immediately.
- **Added** — `rules/fluiver.md`. Compact rule file for LLM agents; documents
  the surviving API surface and steers away from removed identifiers.

## 2.4.3

- Removed `StreamWhereType` (duplicates `dart:async`).
- Renamed `inToday` → `todayAt`, fixed `BuildContextsColorScheme` typo.
- Doc fixes.

## 2.4.2

- Removed `is*` enum getters; use shorthand comparisons (`x == .ltr`).
- Improved `hasDeviceConnection` (socket + timeout).
- Added `disabledInputCounterBuilder`.

## 2.4.1

- Broadened SDK constraint to `>=3.10.0 <4.0.0`.

## 2.4.0

- Added `platformSpecific` utility.
- Modernized observers to use `PlatformDispatcher`.
- Adopted shorthand enum values throughout.
- Fixed `ThrottleLast` task execution.

## 2.3.0

- Added `index` parameter to `Iterable.separated`.
- Added `let` scope extension on `Object`.
- Renamed `deviceHasConnection` → `hasDeviceConnection`.
- Added `fastHash`.

## 2.2.0

- Removed `Iterable` extensions that duplicate `package:collection`.
- Renamed `Iterable.separate` → `Iterable.separated`.

## 2.1.0

- Added `PaddedFlex`, `PaddedRow`, `PaddedColumn`.

## 2.0.0

- **Breaking:** `FlexGrid` rewritten as `MultiChildRenderObjectWidget`.
- Added `FlexGrid.padding`, all M3 `ColorScheme` context getters.
- Removed `BezierSquircleBorder`. Min SDK Dart 3.0.0.

## 1.2.0 (not published)

- Added `ColorScheme` context getters, `BezierSquircleBorder`,
  `StreamWhereType`.

## 1.1.1

- Added `TickerBuilder.onTick`.

## 1.1.0

- Added `TickerBuilder`.

## 1.0.1

- Updated `MediaQuery` lookups; removed `elementAtOrNull`, `singleOrNull` (now
  in core).

## 1.0.0

- Initial release.

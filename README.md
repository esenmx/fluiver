# fluiver

[![pub][pub-svg]][pub] [![points][points-svg]][score] [![CI][ci-svg]][ci]
[![license][license-svg]](LICENSE)

fluiver is a set of small widgets, extensions and helpers that the Flutter SDK
leaves out. Its centrepiece is `Grid`: `GridView`'s layout as a single render
object, so it sits inline in a `ListView` or `Column` with no `shrinkWrap` and
no nested viewport, for what a plain `Column` costs. Around it: debounce and
throttle, an LRU cache, date checks like `DateTime.isToday`, and more. Nothing
here duplicates `package:collection`, `package:async` or `flutter_hooks`, and
misuse throws instead of quietly clamping.

![fluiver demo](doc/demo.webp)

## Quick start

```bash
flutter pub add fluiver
```

```dart @example /test/doc/readme_quick_start.dart#quick-start
import 'package:fluiver/fluiver.dart';

Widget agenda(List<DateTime> meetings) {
  return ListView(
    children: [
      const Text('Meetings'),
      // GridView.count's layout as one render object, inline:
      // no shrinkWrap, no nested viewport.
      Grid.count(
        crossAxisCount: 3,
        children: [
          for (final start in meetings)
            Text(start.isToday ? 'Today' : '${start.month}/${start.day}'),
        ],
      ),
    ],
  );
}
```

## Why `Grid`

`GridView(shrinkWrap: true)` inside a scroll view still builds a whole viewport:
a scrollable, a sliver, plus a repaint boundary, keep-alive and semantics
wrapper per cell. `Grid` takes the same `SliverGridDelegate` and lays the cells
out itself, in one box:

| Added around the cells | `Grid` | `GridView(shrinkWrap: true)` |
| --- | --- | --- |
| Render objects | 1, like a `Column` | 12 + 2 per cell |
| Elements | 1, like a `Column` | 20 + 7 per cell |
| Inside `IntrinsicHeight` | sizes correctly | throws in debug, 0 in release |

It still builds every cell, like any `Column`. When the grid itself scrolls, or
is long enough that building cells lazily matters, use `GridView` or
`SliverGrid`.

## What's inside

| Area | Highlights |
| --- | --- |
| [Widgets](doc/widgets.md) | `Grid` (one render object, no `shrinkWrap`), `TickerBuilder`, `ScrollTrackingExpandable`, `ViewInsetsPadding`, `StatusBarHeader`, `StatusBarIcons`, `UnfocusOnTapOutside` |
| [Extensions](doc/extensions.md) | `Object.into`, `Enum.byNameOrNull`, `Map.where`/`Map.entryOf`, `Iterable.intersperse`/`Iterable.slidingWindows`, `DateTime.isToday`/`DateTime.age`, `TimeOfDay.onDate`, `Future.timeoutOrNull`, `Color.darker`/`Color.contrastText`, `ScrollController.atBottom`, `TextEditingController.setTextAndCaret` |
| [Helpers](doc/helpers.md) | `Debounce`, `ThrottleFirst`/`ThrottleLast`/`ThrottleLatest`, `LatestOnly`, `LRUCache`, `DisposableBag`, `LocaleListener`/`BrightnessListener`, `NetworkProbe`, `FastHash`, `platformDispatch`, `TextFieldBuilders` |

## Guides

- [Widgets](doc/widgets.md) — single-render-object `Grid`, `TickerBuilder`,
  `ScrollTrackingExpandable`, keyboard and status-bar insets, and
  `UnfocusOnTapOutside`.
- [Extensions](doc/extensions.md) — `Object.into`, iterable/map/enum
  gap-fillers, `DateTime` & `TimeOfDay`, `Future.timeoutOrNull`, `Color`
  transforms, `ScrollController`, and `TextEditingController`.
- [Helpers](doc/helpers.md) — `Debounce`/`Throttle*`, `LatestOnly`, `LRUCache`,
  `DisposableBag`, device listeners, and network/hashing/platform utilities.

## Agent skill

This package ships an agent skill in `skills/fluiver-usage/`, so coding agents
reach for these helpers instead of writing their own. Install it into your
project's agent config with:

```sh
dart run skills@ get --package fluiver --all
```

## Name

**flu**tter + [**quiver**](https://github.com/google/quiver-dart) — same spirit
as Google's Dart utility library, scoped to what Flutter apps need today.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT — see [LICENSE](LICENSE).

[pub]: https://pub.dev/packages/fluiver
[pub-svg]: https://img.shields.io/pub/v/fluiver.svg
[score]: https://pub.dev/packages/fluiver/score
[points-svg]: https://img.shields.io/pub/points/fluiver
[ci]: https://github.com/esenmx/fluiver/actions/workflows/ci.yaml
[ci-svg]: https://github.com/esenmx/fluiver/actions/workflows/ci.yaml/badge.svg
[license-svg]: https://img.shields.io/badge/license-MIT-blue.svg

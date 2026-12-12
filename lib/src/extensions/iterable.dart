/// @docImport 'package:flutter/widgets.dart';
/// @docImport 'package:material_ui/material_ui.dart';
library;

import 'dart:collection';

/// Separating [Iterable] elements.
extension IterableSeparator<E> on Iterable<E> {
  /// Yields each element of this iterable with the result of [separator]
  /// between each pair. More versatile than [ListTile.divideTiles] — works
  /// anywhere ([Flex], [Scrollable], `InlineSpan`, …).
  ///
  /// ```dart
  /// <Widget>[Child(), Child()].intersperse((_) => const Divider())
  /// // → [Child(), Divider(), Child()]
  /// ```
  ///
  /// The argument to [separator] is the separator index (0 between the
  /// first two elements, 1 between the next, …), not the element index.
  Iterable<E> intersperse(E Function(int index) separator) sync* {
    final itr = iterator;
    if (itr.moveNext()) {
      yield itr.current;
    }
    var i = 0;
    while (itr.moveNext()) {
      yield separator(i);
      yield itr.current;
      i++;
    }
  }
}

/// Stepped sliding-window iteration over an [Iterable].
///
/// Fills a gap left by `package:collection` — its `slices` only yields
/// non-overlapping chunks, with no step parameter. Kotlin's `windowed`,
/// named so it doesn't clash with `package:dartx`'s `windowed`.
extension IterableSlidingWindows<E> on Iterable<E> {
  /// Yields fixed-[size] windows, advancing by [step] each time.
  ///
  /// - [size] must be `> 0`.
  /// - [step] must be `> 0`. Defaults to `1` (every overlapping window).
  /// - Partial trailing windows (fewer than [size] elements) are
  ///   dropped — matches Kotlin's default `partialWindows: false`.
  ///
  /// ```dart
  /// [1, 2, 3, 4, 5].slidingWindows(3);            // ([1,2,3], [2,3,4], [3,4,5])
  /// [1, 2, 3, 4, 5].slidingWindows(2, step: 2);   // ([1,2], [3,4])
  /// [1, 2].slidingWindows(3);                     // () — size > length
  /// ```
  Iterable<List<E>> slidingWindows(int size, {int step = 1}) {
    if (size < 1) throw RangeError.value(size, 'size', 'must be > 0');
    if (step < 1) throw RangeError.value(step, 'step', 'must be > 0');
    return _slidingWindows(size, step);
  }

  Iterable<List<E>> _slidingWindows(int size, int step) sync* {
    final buffer = ListQueue<E>(size);
    var skip = 0;
    for (final element in this) {
      if (skip > 0) {
        skip--;
        continue;
      }
      buffer.addLast(element);
      if (buffer.length == size) {
        yield List<E>.unmodifiableOf(buffer);
        if (step >= size) {
          buffer.clear();
          skip = step - size;
        } else {
          for (var i = 0; i < step; i++) {
            buffer.removeFirst();
          }
        }
      }
    }
  }
}

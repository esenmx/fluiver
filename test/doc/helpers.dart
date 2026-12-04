import 'package:fluiver/fluiver.dart';
import 'package:material_ui/material_ui.dart';

void debounce() {
  // #region debounce
  // dispose() it with its owner, e.g. in State.dispose.
  final debounce = Debounce(const Duration(milliseconds: 300));

  Widget searchField(ValueChanged<String> search) {
    return TextField(onChanged: (query) => debounce(() => search(query)));
  }
  // #endregion
}

void flush() {
  // #region flush
  final autosave = Debounce(const Duration(seconds: 2));

  void closeEditor() {
    autosave
      ..flush()
      ..dispose();
  }
  // #endregion
}

void latestOnly() {
  // #region latest-only
  final debounce = Debounce(const Duration(milliseconds: 300));
  final latest = LatestOnly();

  void onQueryChanged(
    String query,
    Future<List<String>> Function(String query) search,
    void Function(List<String> hits) show,
  ) {
    debounce(() async {
      final hits = await latest(() => search(query));
      if (hits != null) show(hits);
    });
  }
  // #endregion
}

void lruCache() {
  // #region lru-cache
  final cache = LRUCache<String, DateTime>(maxEntries: 100);

  // Lazy on miss; a hit promotes the entry to most-recently-used.
  DateTime parse(String iso) =>
      cache.putIfAbsent(iso, () => DateTime.parse(iso));

  cache['epoch'] = DateTime.utc(1970);
  final hit = cache['epoch']; // promotes to most-recent
  final peeked = cache.peek('epoch'); // no promotion
  // keys, values and entries are snapshots, least-recently-used first
  for (final MapEntry(:key, :value) in cache.entries) {
    debugPrint('$key: $value');
  }
  // #endregion
}

Future<void> disposableBag() async {
  // #region disposable-bag
  final debounce = Debounce(const Duration(milliseconds: 300));
  final controller = TextEditingController();
  final subscription = Stream<void>.periodic(const Duration(seconds: 1))
      .listen((_) => debugPrint('tick'));

  final bag = DisposableBag()
    ..add(debounce.dispose)
    ..addAll([subscription.cancel, controller.dispose]);
  // Once, from State.dispose or ref.onDispose:
  await bag.dispose();
  // #endregion
}

void localeListener() {
  // #region locale-listener
  final locales = ValueNotifier<List<Locale>?>(
    WidgetsBinding.instance.platformDispatcher.locales,
  );
  final listener = LocaleListener((next) => locales.value = next);
  // Call listener.dispose() when the owner goes away.
  // #endregion
}

Future<void> platform() async {
  // #region platform
  // Native only (TCP); throws UnsupportedError on web.
  // A negative timeout throws ArgumentError everywhere.
  if (await NetworkProbe.checkConnection()) {
    debugPrint('online');
  }
  // Web only; false only when the browser knows it is offline.
  if (NetworkProbe.isBrowserOnline()) {
    debugPrint('not known to be offline');
  }

  // FNV-1a-64 over UTF-16BE code units (≠ FNV-1a over UTF-8).
  // Throws on JS web; VM and Wasm are fine.
  final hash = FastHash.fnv1a('input');

  final storeUrl = platformDispatch<String>(
    android: () =>
        'https://play.google.com/store/apps/details?id=com.example.app',
    ios: () => 'https://apps.apple.com/app/id123456789',
  );

  const field = TextField(buildCounter: TextFieldBuilders.disabledCounter);
  // #endregion
}

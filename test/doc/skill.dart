import 'package:fluiver/fluiver.dart';
import 'package:material_ui/material_ui.dart';

void localeListener() {
  // #region locale-listener
  final locales = ValueNotifier<List<Locale>?>(
    WidgetsBinding.instance.platformDispatcher.locales,
  );
  final listener = LocaleListener((next) => locales.value = next);
  // Riverpod: `state = next` in build(), ref.onDispose(listener.dispose).
  // #endregion
}

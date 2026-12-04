import 'package:fluiver/fluiver.dart';
import 'package:material_ui/material_ui.dart';

// #region into
// Null-aware transform — returns a value, not a side effect
int? port(Map<String, String> env) => env['PORT']?.into(int.parse);

// Inline widget construction via tear-off
Widget header(String title, {String? subtitle, String? avatarUrl}) {
  return Column(
    children: [
      Text(title),
      ?subtitle?.into(Text.new),
      ?avatarUrl?.into(Image.network),
    ],
  );
}

// Chain pure transforms without temp vars
int userKey(int userId) => userId.toString().into(FastHash.fnv1a);
String pathSegment(String title) =>
    title.trim().toLowerCase().into(Uri.encodeComponent);
// #endregion

void collections() {
  // #region collections
  // Enum — non-throwing lookup, no asNameMap() allocation
  Brightness themeFrom(String saved) =>
      Brightness.values.byNameOrNull(saved) ?? .light;

  // Map — filters that return a Map, not an entry iterable
  final json = <Object, Object?>{'id': 1, 'name': 'Ada', 2: null};
  final present = json.where((key, value) => value != null);
  final named = json.whereKeyType<String>(); // Map<String, Object?>
  final ints = json.whereValueType<int>(); // Map<Object, int>: {'id': 1}
  // null only when the key is absent: entryOf(2) is MapEntry(2: null)
  final entry = json.entryOf(2);

  // Iterable
  final rows = const <Widget>[
    Text('A'),
    Text('B'),
  ].intersperse((i) => const Divider()); // A, Divider, B
  final windows = [1, 2, 3, 4, 5].slidingWindows(3);
  // ([1, 2, 3], [2, 3, 4], [3, 4, 5])
  // #endregion
}

void dateTime() {
  // #region date-time
  final dt = DateTime.now();
  final today = dt.isToday;
  final tomorrow = dt.isTomorrow;
  final yesterday = dt.isYesterday;
  final thisYear = dt.inThisYear;
  final recent = dt.isWithinFromNow(const Duration(minutes: 5));

  final birthday = DateTime(1990, 5, 17);
  final age = birthday.age(); // full years as of now
  final ageIn2030 = birthday.age(at: DateTime(2030));

  final midnight = dt.dateOnly; // keeps UTC, unlike DateUtils.dateOnly
  final nineToday = const TimeOfDay(hour: 9, minute: 0).onDate(dt);
  // #endregion
}

void timeOfDay() {
  // #region time-of-day
  const nine = TimeOfDay(hour: 9, minute: 0);
  final today = nine.onDate(DateTime.now()); // today 09:00
  final launch = nine.onDate(DateTime(2030, 1, 15)); // any date 09:00
  // #endregion
}

// #region timeout-or-null
Future<String> greeting(Future<String> Function() fetchName) async {
  final name = await fetchName().timeoutOrNull(const Duration(seconds: 2));
  if (name == null) {
    return 'Hello!'; // timed out
  }
  return 'Hello, $name!';
}
// #endregion

void color() {
  // #region color
  const brand = Color(0xFF6750A4);
  final pressed = brand.darker();
  final hover = brand.lighter();

  final tag = ColoredBox(
    color: brand,
    child: Text('New', style: TextStyle(color: brand.contrastText)),
  );
  // #endregion
}

// #region scroll-controller
Future<void> showLatest(ScrollController controller) async {
  // atTop / atBottom: true when every attached view is at that edge.
  if (!controller.atBottom) {
    await controller.animateToBottom(); // 250ms easeOut by default
  }
}

Future<void> backToTop(ScrollController controller) =>
    controller.animateToTop(duration: const Duration(milliseconds: 400));
// #endregion

void textEditingController() {
  // #region text-editing-controller
  final controller = TextEditingController()
    ..setTextAndCaret('hello') // caret at end
    ..setTextAndCaret('hello', caret: 0); // caret at start
  // #endregion
}

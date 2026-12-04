import 'package:fluiver/fluiver.dart';
import 'package:material_ui/material_ui.dart';

void grid() {
  // #region grid
  final featured = ListView(
    children: [
      const Text('Featured'),
      Grid.count(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        children: [for (var i = 0; i < 6; i++) Text('Product $i')],
      ),
    ],
  );
  // #endregion
}

// #region ticker-builder
Widget stopwatch({required bool done}) {
  return TickerBuilder(
    enabled: !done,
    builder: (context, elapsed, _) => Text('${elapsed.inSeconds}s'),
  );
}
// #endregion

// #region scroll-tracking-expandable
Widget shippingDetails({required bool expanded}) {
  return ScrollTrackingExpandable(
    isExpanded: expanded,
    // Extra breathing room below the bottom edge.
    scrollOffset: 16,
    child: const Text('Ships in 2–4 days. Free returns within 30 days.'),
  );
}
// #endregion

// #region bottom-sheet
Future<void> rename(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // Without it the sheet stops at 9/16 of the screen: a long form overflows.
    isScrollControlled: true,
    builder: (context) => const ViewInsetsPadding(
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: .min,
          children: [Text('Rename'), TextField(autofocus: true)],
        ),
      ),
    ),
  );
}
// #endregion

// #region chat
Widget chat(Widget messages, Widget composer) {
  return Scaffold(
    body: messages,
    bottomNavigationBar: ViewInsetsPadding(child: composer),
  );
}
// #endregion

// #region status-bar-header
Widget profile(String name) {
  return Scaffold(
    body: Column(
      children: [
        StatusBarHeader(
          color: Colors.indigo,
          child: Padding(
            padding: const .all(16),
            child: Text(
              name,
              style: TextStyle(color: Colors.indigo.contrastText),
            ),
          ),
        ),
        const Expanded(child: Placeholder()),
      ],
    ),
  );
}
// #endregion

// #region status-bar-icons
final blackAppBar = AppBar(
  backgroundColor: Colors.black,
  systemOverlayStyle: StatusBarIcons.light,
);

// A dark hero image at the top of a page without an AppBar.
Widget hero(ImageProvider image) {
  return AnnotatedRegion(
    value: StatusBarIcons.light,
    child: Image(image: image, height: 300, fit: .cover),
  );
}
// #endregion

// #region safe-area
Widget bottomBar(Widget actions) {
  return ColoredBox(
    color: Colors.indigo,
    child: SafeArea(top: false, child: actions),
  );
}
// #endregion

// #region unfocus
Widget app(Widget home) {
  return UnfocusOnTapOutside(child: MaterialApp(home: home));
}
// #endregion

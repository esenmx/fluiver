import 'package:material_ui/material_ui.dart';

// #region quick-start
import 'package:fluiver/fluiver.dart';

Widget agenda(List<DateTime> meetings) {
  return ListView(
    children: [
      const Text('Meetings'),
      // GridView.count's layout without its own scrolling:
      // no shrinkWrap, no NeverScrollableScrollPhysics.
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
// #endregion

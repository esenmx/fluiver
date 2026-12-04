import 'package:material_ui/material_ui.dart';

// #region quick-start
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
// #endregion

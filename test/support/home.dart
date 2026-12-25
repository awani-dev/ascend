import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Home shows the next two times until the whole day is opened.
Future<void> openWholeDay(WidgetTester tester) async {
  final open = find.byIcon(Icons.expand_more_outlined);
  await tester.ensureVisible(open);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(open);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

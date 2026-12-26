import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Home shows the next two times. This opens the page with the whole day.
Future<void> openWholeDay(WidgetTester tester) async {
  final open = find.text('See the whole day');
  await tester.ensureVisible(open);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(open);
  await _settle(tester);
}

/// From a page that was opened from home, back to it.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).hitTestable());
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

import 'package:ascend/app.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('an alarm for 9 and 10 Muharram, then for an ordinary date', (
    tester,
  ) async {
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> tapText(String text) async {
      // The text of a chosen chip lies beside its checkmark and does not take
      // the tap itself, the chip does.
      final chip = find.widgetWithText(RawChip, text);
      final target = chip.evaluate().isEmpty ? find.text(text).last : chip.last;
      await tester.ensureVisible(target);
      await settle();
      await tester.tap(target);
      await settle();
    }

    tester.view
      ..physicalSize = const Size(412, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final a = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    await tester.pumpWidget(a.wrap(const AscendApp()));
    await settle();
    await tapText('Alarms');
    await tester.tap(find.byType(FloatingActionButton));
    await settle();
    await tapText('More');
    await tapText('Yearly');
    // It begins with today, 21 Ramadan.
    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Ramadan'),
      ),
    );
    await settle();
    await tapText('Muharram');
    for (final day in ['21', '9', '10']) {
      await tapText(day);
    }
    expect(find.text('Wed, Jun 24'), findsOneWidget);
    await tapText('30');
    expect(find.textContaining('has no such day'), findsOneWidget);
    await tapText('30');
    await tapText('Save');
    expect(find.text('Yearly · 9, 10 Muharram'), findsOneWidget);
    final saved = (await a.services.alarms.all()).single.repeat;
    expect((saved as YearlyRepeat).days, {9, 10});

    await tapText('Yearly · 9, 10 Muharram');
    await tapText('Use Hijri months');
    expect(find.text('March'), findsOneWidget);
    await tapText('Save');
    expect(find.text('Yearly · Mar 10'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

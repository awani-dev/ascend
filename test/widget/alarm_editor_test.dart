import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

extension on WidgetTester {
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> openAlarms(TestApp app) async {
    view
      ..physicalSize = const Size(412, 1000)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
    GoRouter.of(element(find.byType(NavigationBar))).go('/alarms');
    await settle();
  }

  Future<void> tapText(String text) async {
    // The text of a chosen chip lies beside its checkmark and does not take
    // the tap itself, the chip does.
    final chip = find.widgetWithText(RawChip, text);
    final target = chip.evaluate().isEmpty ? find.text(text).last : chip.last;
    await ensureVisible(target);
    await settle();
    await tap(target);
    await settle();
  }

  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 1));
  }
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  // Tuesday, 21 Ramadan 1447.
  TestApp app() => TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));

  testWidgets('the last ten days of Ramadan take two taps', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tester.tapText('Ramadan');
    // All of it, until something else is chosen.
    expect(find.text('Choose days'), findsOneWidget);
    expect(find.text('17'), findsNothing);
    await tester.tapText('Last 10 days');
    await tester.tapText('Save');
    expect(find.text('Last 10 days of Ramadan'), findsOneWidget);
    final saved = (await a.services.alarms.all()).single.repeat as YearlyRepeat;
    expect((saved.month, saved.isHijri), (9, true));
    expect(saved.days, YearlyRepeat.lastTenDays);

    // It opens again as it was left, and single days can be taken out.
    await tester.tapText('Last 10 days of Ramadan');
    expect(find.text('Edit alarm'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Last 10 days'))
          .selected,
      isTrue,
    );
    await tester.tapText('Choose days');
    await tester.tapText('30');
    await tester.tapText('Save');
    expect(find.text('Yearly · 21–29 Ramadan'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('before, at or after a prayer, and by how much', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    // 30 minutes before a 05:00 Fajr.
    expect(find.text('04:30'), findsOneWidget);
    await tester.tapText('45');
    expect(find.text('04:15'), findsOneWidget);
    await tester.tapText('On time');
    expect(find.text('05:00'), findsOneWidget);
    expect(find.text('How long'), findsNothing);
    // What was chosen before comes back.
    await tester.tapText('After');
    expect(find.text('05:45'), findsOneWidget);
    // So it does after a look at the clock.
    await tester.tapText('Asr');
    await tester.tapText('Clock time');
    expect(find.text('06:00'), findsNWidgets(2));
    await tester.tapText('Prayer times');
    await tester.tapText('Save');
    final saved = (await a.services.alarms.all()).single;
    expect(saved.anchor, const PrayerAnchor(Prayer.asr));
    expect(saved.direction, AlarmDirection.after);
    expect(saved.offset, const Minutes(45));
    await tester.stop();
  });

  testWidgets('all seven days chosen one by one stay in sight', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    expect(find.text('Mon'), findsNothing);
    await tester.tapText('Weekly');
    for (final day in ['Mon', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      await tester.tapText(day);
    }
    expect(find.text('Mon'), findsOneWidget);
    await tester.tapText('Save');
    expect(find.text('Every day'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('what is folded says what it is set to', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    expect(find.text('Snooze length'), findsNothing);
    expect(find.text('Vibrate · Snooze: 9 minutes'), findsOneWidget);
    final more = find.descendant(
      of: find.byType(ExpansionTile),
      matching: find.text('More'),
    );
    await tester.ensureVisible(more);
    await tester.settle();
    await tester.tap(more);
    await tester.settle();
    await tester.tapText('Vibrate');
    expect(find.text('Snooze: 9 minutes'), findsOneWidget);
    await tester.stop();
  });
}

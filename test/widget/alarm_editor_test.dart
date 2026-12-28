import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/wheel.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

extension on WidgetTester {
  Future<void> openAlarms(TestApp app) =>
      open(app, '/alarms', size: const Size(412, 1000));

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

  /// Turns the wheel called [name] by [rows], down for more.
  Future<void> turn(String name, int rows, {int at = 0}) async {
    final wheel = find
        .descendant(
          of: find.byWidgetPredicate((w) => w is Wheel && w.name == name),
          matching: find.byType(ListWheelScrollView),
        )
        .at(at);
    final extent = widget<ListWheelScrollView>(wheel).itemExtent;
    final gesture = await startGesture(getCenter(wheel));
    // Past the slop first, so that the rest counts in full.
    final step = Offset(0, rows.isNegative ? 20 : -20);
    await gesture.moveBy(step);
    await gesture.moveBy(Offset(0, -rows * extent));
    await pump(const Duration(milliseconds: 200));
    await gesture.up();
    await settle(12);
  }
}

const _asr = PrayerAnchor(Prayer.asr);

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  // Tuesday, 21 Ramadan 1447.
  TestApp app() => TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));

  testWidgets('the last ten days of Ramadan take two taps', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tester.tapText('Repeat');
    await tester.tapText('Ramadan');
    // All of it, until something else is chosen.
    expect(find.text('Choose days'), findsOneWidget);
    expect(find.text('17'), findsNothing);
    await tester.tapText('Last 10 days');
    await tester.tapText('Done');
    await tester.tapText('Save');
    expect(find.text('Last 10 days of Ramadan'), findsOneWidget);
    final saved = (await a.services.alarms.all()).single.repeat as YearlyRepeat;
    expect((saved.month, saved.isHijri), (9, true));
    expect(saved.days, YearlyRepeat.lastTenDays);

    // It opens again as it was left, and single days can be taken out.
    await tester.tapText('Last 10 days of Ramadan');
    expect(find.text('Edit alarm'), findsOneWidget);
    await tester.tapText('Repeat');
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Last 10 days'))
          .selected,
      isTrue,
    );
    await tester.tapText('Choose days');
    await tester.tapText('30');
    await tester.tapText('Done');
    await tester.tapText('Save');
    expect(find.text('Yearly · 21–29 Ramadan'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('before, at or after a prayer, and by how much', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    // 30 minutes before a 05:00 Fajr.
    expect(find.text('04:30'), findsOneWidget);
    await tester.turn('How long', -3);
    expect(find.text('04:15'), findsOneWidget);
    await tester.turn('How long', 9);
    expect(find.text('05:00'), findsOneWidget);
    await tester.turn('How long', 9);
    expect(find.text('05:45'), findsOneWidget);
    await tester.turn('When', AlarmAnchor.all.indexOf(_asr));
    // It comes back after a look at the clock.
    await tester.tapText('Clock time');
    expect(find.text('Wed, Mar 11'), findsOneWidget);
    await tester.tapText('Prayer times');
    await tester.tapText('Save');
    final saved = (await a.services.alarms.all()).single;
    expect(saved.anchor, const PrayerAnchor(Prayer.asr));
    expect(saved.direction, AlarmDirection.after);
    expect(saved.offset, const Minutes(45));
    await tester.leave();
  });

  testWidgets('all seven days chosen one by one stay in sight', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tester.tapText('Repeat');
    expect(find.text('Mon'), findsNothing);
    await tester.tapText('Weekly');
    for (final day in ['Mon', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      await tester.tapText(day);
    }
    expect(find.text('Mon'), findsOneWidget);
    await tester.tapText('Done');
    await tester.tapText('Save');
    expect(find.text('Every day'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a clock time is turned, across noon and midnight', (
    tester,
  ) async {
    final a = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        display: DisplaySettings(clock: ClockFormat.twelveHours),
      ),
    );
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tester.tapText('Clock time');
    // From 6:00 AM.
    await tester.turn('Rings at', 1, at: 1);
    await tester.turn('Rings at', 7);
    await tester.turn('minutes', -5);
    await tester.tapText('Save');
    final saved = (await a.services.alarms.all()).single;
    expect(saved.anchor, const ClockAnchor(MinuteOfDay(13 * 60 + 55)));
    await tester.leave();
  });

  testWidgets('a screen reader turns a wheel one step', (tester) async {
    final semantics = tester.ensureSemantics();
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    final wheel = find.semantics.byLabel('How long');
    expect(wheel.evaluate().single.value, '30 minutes before');
    tester.semantics.increase(wheel);
    await tester.settle();
    expect(find.text('04:35'), findsOneWidget);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('each row says what it is set to', (tester) async {
    final a = app();
    await tester.openAlarms(a);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    expect(find.text('9 minutes, 3×'), findsOneWidget);
    await tester.tapText('Snooze');
    await tester.tapText('15 min');
    await tester.tapText('5');
    await tester.tapText('Done');
    expect(find.text('15 minutes, 5×'), findsOneWidget);
    // Any other number, behind "Custom".
    await tester.tapText('Snooze');
    await tester.tapText('Custom');
    await tester.tapText('Done');
    await tester.tapText('Name');
    await tester.enterText(find.byType(TextField), 'Suhur');
    await tester.settle();
    await tester.tapText('Done');
    expect(find.text('Suhur'), findsOneWidget);
    await tester.tapText('Save');
    final saved = (await a.services.alarms.all()).single;
    expect((saved.snooze, saved.maxSnoozes), (const Minutes(15), 5));
    expect(saved.label, 'Suhur');
    await tester.leave();
  });
}

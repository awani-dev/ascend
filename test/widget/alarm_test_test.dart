import 'package:ascend/app.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final now = local('Africa/Algiers', 2026, 3, 10, 13);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<TestApp> open(
    WidgetTester tester, {
    void Function(FakeDevice device)? phone,
  }) async {
    tester.view
      ..physicalSize = const Size(380, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(now: now);
    phone?.call(app.device);
    await app.services.alarms.save(const Alarm(id: AlarmId('mine')));
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go('/section/alarms');
    await settle(tester);
    return app;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a test rings after the chosen delay and can be cancelled', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.tap(find.text('Rings after'));
    await settle(tester);
    await tester.tap(find.text('1 minute').last);
    await settle(tester);
    await tester.tap(find.text('Start test'));
    await settle(tester);
    expect(app.scheduler.testAt, now.add(const Duration(minutes: 1)));
    expect(find.text('Rings in 01:00'), findsOneWidget);
    expect(find.text('Start test'), findsNothing);

    await tester.tap(find.text('Cancel test'));
    await settle(tester);
    expect(app.scheduler.testAt, isNull);
    expect(find.text('Start test'), findsOneWidget);

    // The user's own alarm was planned as always, and the test never was.
    expect((await app.services.alarms.all()).single.id.value, 'mine');
    for (final plan in app.scheduler.plans) {
      expect({for (final a in plan.alarms) a.alarm.id.value}, {'mine'});
    }
    await close(tester);
  });

  testWidgets('it names what could stop an alarm, each with its fix', (
    tester,
  ) async {
    final app = await open(
      tester,
      phone: (device) => device
        ..alarmVolumeLow = true
        ..alarmsSilenced = true,
    );
    expect(find.text('Full-screen alarms'), findsOneWidget);
    expect(find.text('Notifications'), findsNothing);
    for (final (title, screen) in [
      ('Alarm volume is at its lowest', SystemSettingsTarget.alarmVolume),
      ('Do Not Disturb holds alarms back', SystemSettingsTarget.alarmSilence),
    ]) {
      final open = find.descendant(
        of: find.widgetWithText(ListTile, title),
        matching: find.text('Open settings'),
      );
      await tester.ensureVisible(open);
      await settle(tester);
      await tester.tap(open);
      expect(app.device.opened.last, screen);
    }
    await close(tester);
  });

  testWidgets('the alarms page names what keeps an alarm from being heard', (
    tester,
  ) async {
    final app = await open(
      tester,
      phone: (device) => device
        ..alarmVolumeLow = true
        ..fullScreen = true,
    );
    GoRouter.of(tester.element(find.text('Start test'))).go('/alarms');
    await settle(tester);
    expect(find.text('Alarm volume is at its lowest'), findsOneWidget);
    expect(find.textContaining('You may not hear an alarm'), findsOneWidget);

    // After saving, it stands beside the time that is left.
    await tester.tap(find.text('30 minutes before Fajr'));
    await settle(tester);
    expect(find.text('Edit alarm'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(
      find.textContaining(
        RegExp(r'^Rings in .*\nAlarm volume is at its lowest'),
      ),
      findsOneWidget,
    );

    // Nothing is said about alarms that are off.
    await tester.tap(find.byType(Switch));
    await settle(tester);
    expect(find.text('Alarm volume is at its lowest'), findsNothing);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('04:30'), findsOneWidget);
    expect((await app.services.alarms.all()).single.enabled, isFalse);
    await close(tester);
  });

  testWidgets('it says so when nothing is in the way', (tester) async {
    await open(tester, phone: (device) => device.fullScreen = true);
    expect(
      find.text('Nothing found that would stop an alarm.'),
      findsOneWidget,
    );
    await close(tester);
  });
}

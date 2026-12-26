import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final now = local('Africa/Algiers', 2026, 3, 10, 13);

  Future<TestApp> open(
    WidgetTester tester, {
    void Function(FakeDevice device)? phone,
  }) async {
    final app = TestApp(now: now);
    phone?.call(app.device);
    await app.services.alarms.save(const Alarm(id: AlarmId('mine')));
    await tester.open(app, '/section/alarms', size: const Size(380, 1800));
    return app;
  }

  testWidgets('a test rings after the chosen delay and can be cancelled', (
    tester,
  ) async {
    final app = await open(tester);
    await tester.tap(find.text('Rings after'));
    await tester.settle(10);
    await tester.tap(find.text('1 minute').last);
    await tester.settle(10);
    await tester.tap(find.text('Start test'));
    await tester.settle(10);
    expect(app.scheduler.testAt, now.add(const Duration(minutes: 1)));
    expect(find.text('Rings in 01:00'), findsOneWidget);
    expect(find.text('Start test'), findsNothing);

    await tester.tap(find.text('Cancel test'));
    await tester.settle(10);
    expect(app.scheduler.testAt, isNull);
    expect(find.text('Start test'), findsOneWidget);

    // The user's own alarm was planned as always, and the test never was.
    expect((await app.services.alarms.all()).single.id.value, 'mine');
    for (final plan in app.scheduler.plans) {
      expect({for (final a in plan.alarms) a.alarm.id.value}, {'mine'});
    }
    await tester.leave();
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
      await tester.settle(10);
      await tester.tap(open);
      expect(app.device.opened.last, screen);
    }
    await tester.leave();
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
    await tester.settle(10);
    expect(find.text('Alarm volume is at its lowest'), findsOneWidget);
    expect(find.textContaining('You may not hear an alarm'), findsOneWidget);

    // After saving, it stands beside the time that is left.
    await tester.tap(find.text('30 minutes before Fajr'));
    await tester.settle(10);
    expect(find.text('Edit alarm'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.settle(10);
    expect(
      find.textContaining(
        RegExp(r'^Rings in .*\nAlarm volume is at its lowest'),
      ),
      findsOneWidget,
    );

    // Nothing is said about alarms that are off.
    await tester.tap(find.byType(Switch));
    await tester.settle(10);
    expect(find.text('Alarm volume is at its lowest'), findsNothing);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('04:30'), findsOneWidget);
    expect((await app.services.alarms.all()).single.enabled, isFalse);
    await tester.leave();
  });

  testWidgets('it says so when nothing is in the way', (tester) async {
    await open(tester, phone: (device) => device.fullScreen = true);
    expect(
      find.text('Nothing found that would stop an alarm.'),
      findsOneWidget,
    );
    await tester.leave();
  });
}

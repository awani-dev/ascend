import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/prayer_screen.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// The page of one prayer, with all that belongs to it.
void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  TestApp app([NotificationSettings? notifications]) => TestApp(
    now: local('Africa/Algiers', 2026, 3, 10, 13),
    settings: AppSettings(
      onboarded: true,
      place: algiers,
      notifications: notifications ?? const NotificationSettings(),
    ),
  );
  const tall = Size(412, 1800);

  testWidgets('a tap on a prayer opens its page, and the bell does not', (
    tester,
  ) async {
    await tester.start(app());
    await tester.tapOn(find.byTooltip('Asr · Sound · Today'));
    expect(find.byType(PrayerScreen), findsNothing);
    for (final (name, title) in [
      ('Asr', 'Asr'),
      ('Sunrise', 'Sunrise'),
      ('Midnight', 'Midnight'),
    ]) {
      await tester.tapOn(find.text(name).last);
      expect(find.widgetWithText(PrayerScreen, title), findsWidgets);
      // Only prayers have an iqama and silence the phone.
      expect(find.text('Iqama'), name == 'Asr' ? findsOneWidget : findsNothing);
      await tester.goBack();
    }
    await tester.leave();
  });

  testWidgets('the iqama is counted from the adhan, or stands by the clock', (
    tester,
  ) async {
    final a = app();
    await tester.open(a, '/prayer/asr', size: tall);
    NotificationSettings saved() => a.store.value.notifications;
    await tester.tapOn(find.text('Iqama'));
    // Nobody is reminded of an iqama that does not exist.
    expect(find.text('Reminder before the iqama'), findsNothing);
    await tester.tapOn(find.text('After the adhan'));
    expect(saved().iqamaOffsets, {Prayer.asr: 15});
    await tester.tapOn(find.text('30 min').first);
    expect(saved().iqamaOffsets, {Prayer.asr: 30});
    // Asr is at 15:45.
    expect(find.text('Iqama 16:15'), findsOneWidget);
    await tester.tapOn(find.text('10 min').last);
    expect(saved().ruleFor(Prayer.asr).beforeIqama, {10});
    // The others keep the common reminders.
    expect(saved().overrides.keys, [Prayer.asr]);
    expect(
      a.scheduler.plans.last.reminders.map((r) => r.id),
      contains('2026-03-10|asr|i10'),
    );
    await tester.tapOn(find.text('Fixed time').first);
    expect(saved().iqamaOffsets, isEmpty);
    expect(saved().iqamaTimes[Prayer.asr]?.value, 16 * 60);
    expect(find.text('Iqama 16:00'), findsOneWidget);
    await tester.tapOn(find.text('Off').last);
    expect(saved().hasIqama(Prayer.asr), isFalse);
    await tester.tapOn(find.text('Done'));
    expect(find.textContaining('Iqama 1'), findsNothing);
    await tester.leave();
  });

  testWidgets('whoever wants only the iqama gets no other reminder', (
    tester,
  ) async {
    final a = app(
      const NotificationSettings(
        defaults: ReminderRule(enabled: false),
        iqamaOffsets: {Prayer.asr: 20},
      ),
    );
    await tester.open(a, '/prayer/asr', size: tall);
    await tester.tapOn(find.text('Iqama'));
    await tester.tapOn(find.text('5 min').last);
    final rule = a.store.value.notifications.ruleFor(Prayer.asr);
    expect(rule.triggers.map((t) => t.key), ['i5']);
    await tester.leave();
  });

  testWidgets('one prayer can silence the phone alone, from its iqama', (
    tester,
  ) async {
    final a = app(const NotificationSettings(iqamaOffsets: {Prayer.asr: 20}));
    await tester.open(a, '/prayer/asr', size: tall);
    await tester.tapOn(find.text('Silence during prayer'));
    await tester.tapOn(
      find.widgetWithText(SwitchListTile, 'Silence during prayer'),
    );
    final dnd = a.store.value.doNotDisturb;
    expect(dnd.enabled, isTrue);
    expect(dnd.prayers, {Prayer.asr});
    await tester.tapOn(find.text('Done'));
    expect(find.text('From the iqama, for 20 minutes'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('its time can be moved, and it goes back to the common rule', (
    tester,
  ) async {
    final a = app();
    await tester.open(a, '/prayer/asr', size: tall);
    expect(find.text('Same as “All prayers”'), findsOneWidget);
    await tester.tapOn(find.text('Adjust time'));
    await tester.tapOn(find.byTooltip('Increase Adjust time'));
    await tester.tapOn(find.text('Done'));
    expect(a.store.value.calculation.adjustments, {Prayer.asr: 1});
    await tester.tapOn(find.byType(Switch).first);
    expect(a.store.value.notifications.overrides[Prayer.asr]?.enabled, isFalse);
    await tester.tapOn(find.text('Use the settings of “All prayers”'));
    expect(a.store.value.notifications.overrides, isEmpty);
    await tester.leave();
  });

  testWidgets('an address that no longer exists does not end in nothing', (
    tester,
  ) async {
    await tester.open(app(), '/prayer/dhikr');
    expect(find.text('Notifications'), findsWidgets);
    await tester.leave();
  });
}

import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

extension on WidgetTester {
  /// Opens [page] on a screen high enough to hold all of it.
  Future<void> openAll(TestApp app, String page) =>
      open(app, page, size: const Size(412, 6000));

  double top(String text) => getTopLeft(find.text(text).first).dy;
}

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);
  const base = AppSettings(onboarded: true, place: algiers);
  const adhan = AppSettings(
    onboarded: true,
    place: algiers,
    notifications: NotificationSettings(
      defaults: ReminderRule(delivery: ReminderDelivery.adhan),
    ),
  );

  group('the full adhan', () {
    Future<void> openRule(WidgetTester tester, AppSettings settings) async {
      await tester.openAll(
        TestApp(now: now, settings: settings),
        '/section/notifications',
      );
      await tester.tap(find.text('All prayers'));
      await tester.load();
    }

    testWidgets('is not offered without a recording, and says how to get it', (
      tester,
    ) async {
      await openRule(tester, base);
      expect(
        find.textContaining('add your own recording under Sound'),
        findsOneWidget,
      );
      expect(find.text('Silence the adhan'), findsNothing);
      expect(find.text('Volume of your own sounds'), findsNothing);
      await tester.tap(find.text('How it alerts'));
      await tester.load();
      expect(find.text('Vibrate only'), findsWidgets);
      expect(find.text('Full adhan'), findsNothing);
      await tester.leave(3);
    });

    testWidgets('is offered once there is a recording', (tester) async {
      await openRule(
        tester,
        base.copyWith(customSounds: {'custom_1.mp3': 'Mine'}),
      );
      await tester.tap(find.text('How it alerts'));
      await tester.load();
      expect(find.text('Full adhan'), findsOneWidget);
      await tester.tap(find.text('Full adhan'));
      await tester.load();
      await tester.goBack();
      expect(find.text('Silence the adhan'), findsOneWidget);
      expect(find.text('Volume of your own sounds'), findsOneWidget);
      await tester.leave(3);
    });

    testWidgets('stays for whoever chose it earlier', (tester) async {
      await openRule(tester, adhan);
      expect(find.text('Full adhan'), findsOneWidget);
      expect(find.textContaining('Until then a short tone'), findsOneWidget);
      await tester.goBack();
      expect(find.text('Silence the adhan'), findsOneWidget);
      await tester.leave(3);
    });
  });

  testWidgets('the reminders come first on the notification page', (
    tester,
  ) async {
    await tester.openAll(TestApp(now: now), '/section/notifications');
    final order = [
      'All prayers',
      'Other times',
      'Quiet hours',
      'Countdown notification',
      'What reminders show',
    ].map(tester.top).toList();
    expect(order, [...order]..sort());
    // What is less often needed has its own page, and says how it is set.
    expect(find.text('Notification icon'), findsNothing);
    expect(find.text('Off'), findsNWidgets(2));
    expect(find.text('On'), findsOneWidget);
    await tester.tap(find.text('Quiet hours'));
    await tester.load();
    await tester.tap(find.byType(Switch));
    await tester.load();
    await tester.tap(find.byType(BackButton));
    await tester.load();
    expect(find.text('23:00 – 04:00'), findsOneWidget);
    // Sentences instead of signs.
    expect(find.text('15 min before · At prayer time'), findsOneWidget);
    await tester.leave(3);
  });

  testWidgets('the main switch says what being off means', (tester) async {
    await tester.openAll(TestApp(now: now), '/section/notifications');
    expect(find.textContaining('For prayers and other times'), findsOneWidget);
    await tester.tap(find.text('Reminders'));
    await tester.load();
    expect(find.textContaining('No reminder arrives.'), findsOneWidget);
    await tester.leave(3);
  });

  testWidgets('the usual method keeps the corrections and can be undone', (
    tester,
  ) async {
    const mine = CalculationSettings(
      method: PrayerMethod.karachi,
      madhab: AsrMadhab.hanafi,
      highLatitude: HighLatitudeMode.seventhOfNight,
      adjustments: {Prayer.dhuhr: 7},
    );
    final app = TestApp(
      now: now,
      settings: base.copyWith(calculation: mine),
    );
    await tester.openAll(app, '/section/calculation');
    await tester.tap(find.text('Use the usual method for my country'));
    await tester.load();
    final changed = app.store.value.calculation;
    expect(changed.method, CalculationSettings.suggestedFor('DZ').method);
    expect(changed.highLatitude, HighLatitudeMode.automatic);
    expect(changed.adjustmentFor(Prayer.dhuhr), 7);
    await tester.tap(find.text('Undo'));
    await tester.load();
    expect(app.store.value.calculation.toJson(), mine.toJson());
    await tester.leave(3);
  });

  testWidgets('own angles show their sliders, and are kept', (tester) async {
    final app = TestApp(
      now: now,
      settings: base.copyWith(
        calculation: const CalculationSettings(method: PrayerMethod.custom),
      ),
    );
    await tester.openAll(app, '/section/calculation');
    expect(find.text('Own angles'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase Fajr angle'));
    await tester.load();
    expect(app.store.value.calculation.fajrAngle, 18.5);
    expect(find.text('18.5°'), findsOneWidget);
    await tester.tap(find.text('Use the usual method for my country'));
    await tester.load();
    expect(find.text('Fajr angle'), findsNothing);
    expect(app.store.value.calculation.fajrAngle, 18.5);
    await tester.leave(3);
  });

  testWidgets('on iPhone nothing is shown that does nothing there', (
    tester,
  ) async {
    final app = TestApp(now: now, isAndroid: false);
    await tester.openAll(app, '/section/alarms');
    expect(find.text('Start quietly'), findsNothing);
    expect(find.text('New alarms start with these.'), findsOneWidget);
    GoRouter.of(tester.element(find.text('Sound'))).go('/alarms');
    await tester.load();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.load();
    await tester.ensureVisible(find.text('Snooze').last);
    await tester.load();
    await tester.tap(find.text('Snooze').last);
    await tester.load();
    expect(find.text('Snooze length'), findsOneWidget);
    expect(find.text('Snoozes allowed'), findsNothing);
    final snooze = find.widgetWithText(SwitchListTile, 'Snooze');
    expect(tester.widget<SwitchListTile>(snooze).value, isTrue);
    await tester.ensureVisible(snooze);
    await tester.load();
    await tester.tap(snooze);
    await tester.load();
    expect(tester.widget<SwitchListTile>(snooze).value, isFalse);
    await tester.leave(3);
  });

  testWidgets('following a journey says when it cannot work', (tester) async {
    await tester.openAll(TestApp(now: now), '/location');
    expect(find.text('Works after you tap Use my location.'), findsOneWidget);
    await tester.leave(3);

    final app = TestApp(
      now: now,
      settings: base.copyWith(
        place: const Place(
          point: GeoPoint(36.7538, 3.0588),
          zoneId: 'Africa/Algiers',
          name: 'Algiers',
          countryCode: 'DZ',
          source: LocationSource.gps,
        ),
      ),
    );
    await tester.openAll(app, '/location');
    expect(find.textContaining('it asks first'), findsOneWidget);
    await tester.tap(find.text('Update when I travel'));
    await tester.load();
    expect(find.textContaining('follow by themselves'), findsOneWidget);
    await tester.leave(3);
  });

  testWidgets('screen readers get each explanation with its control', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.openAll(TestApp(now: now), '/section/alarms');
    // A slider, a list of choices and a switch.
    final slider = tester
        .getSemantics(
          find.descendant(
            of: find
                .ancestor(
                  of: find.text('Start quietly'),
                  matching: find.byType(Column),
                )
                .first,
            matching: find.byType(Slider),
          ),
        )
        .getSemanticsData();
    expect(slider.label, 'Start quietly');
    expect(slider.hint, contains('gets louder'));
    expect(slider.value, isNotEmpty);
    expect(slider.hasAction(SemanticsAction.increase), isTrue);
    // Said once, with the slider, and not again on its own.
    expect(find.bySemanticsLabel(RegExp('gets louder')), findsNothing);
    await tester.leave(3);

    await tester.openAll(TestApp(now: now), '/section/calculation');
    expect(
      find.bySemanticsLabel(RegExp(r'Asr time[\s\S]*schools differ')),
      findsOneWidget,
    );
    await tester.leave(3);

    await tester.openAll(TestApp(now: now), '/day');
    final bell = tester.getSemantics(find.byTooltip(RegExp('^Asr · Sound')));
    expect(bell.hint, 'Change to Vibrate only');
    expect(bell.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.leave(3);
    handle.dispose();
  });
}

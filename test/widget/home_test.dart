import 'package:ascend/core/floating_bar.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/wavy_progress.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_part_card.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times_screen.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_card.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// What the first screen shows, and when.
void main() {
  setUpAll(initializeDateFormatting);

  Future<TestApp> start(
    WidgetTester tester, {
    int hour = 13,
    int minute = 0,
    bool hasPlace = true,
    bool blocked = false,
    bool has24Hours = true,
    double scale = 1,
    PrayerTimesCalculator calculator = const FixedTimesCalculator(
      'Africa/Algiers',
    ),
    CalculationSettings calculation = const CalculationSettings(),
    NotificationSettings notifications = const NotificationSettings(),
    // The test font is wider than a real one. From 600 on, tabs move aside.
    Size size = const Size(599, 900),
  }) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour, minute),
      calculator: calculator,
      settings: AppSettings(
        onboarded: true,
        place: hasPlace ? algiers : null,
        calculation: calculation,
        notifications: notifications,
      ),
    );
    app.device
      ..blocked = blocked
      ..has24Hours = has24Hours;
    await tester.start(app, size: size, textScale: scale);
    return app;
  }

  Finder inCard(String text) => find.descendant(
    of: find.byType(NextPrayerCard),
    matching: find.text(text),
  );

  Finder inDay(String text) =>
      find.descendant(of: find.byType(DayTimes), matching: find.text(text));

  testWidgets('home has every time of the day, in order, with its bell', (
    tester,
  ) async {
    await start(tester);
    var above = 0.0;
    for (final name in [
      ...['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
      // In a card of their own.
      ...['Other times', 'Sunrise', 'Last third of the night'],
    ]) {
      final y = tester.getCenter(inDay(name)).dy;
      expect(y, greaterThan(above), reason: name);
      above = y;
    }
    // Asr has not come yet, so its bell is for today.
    for (final (state, next) in [
      ('Sound', 'Vibrate only'),
      ('Vibrate only', 'Silent'),
      ('Silent', 'Sound'),
    ]) {
      await tester.tapOn(find.byTooltip('Asr · $state · Today'));
      expect(find.byTooltip('Asr · $next · Today'), findsOneWidget);
    }
    await tester.leave();
  });

  testWidgets('other days are one tap away, and so is the way back', (
    tester,
  ) async {
    await start(tester);
    expect(inDay('Today'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Next day'));
    expect(inDay('Tomorrow'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Next day'));
    expect(inDay('Thursday, March 12, 2026'), findsOneWidget);
    await tester.tapOn(inDay('Thursday, March 12, 2026'));
    expect(inDay('Today'), findsOneWidget);
    // A swipe does the same as the arrows.
    await tester.fling(inDay('Asr'), const Offset(-200, 0), 800);
    await tester.settle();
    expect(inDay('Tomorrow'), findsOneWidget);
    await tester.fling(inDay('Asr'), const Offset(200, 0), 800);
    await tester.settle();
    expect(inDay('Today'), findsOneWidget);
    // Home stays open, so it must not show another day tomorrow.
    await tester.tapOn(find.byTooltip('Next day'));
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.settle();
    expect(inDay('Today'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the first card says what comes next, and when', (tester) async {
    // Maghrib is at 18:10.
    for (final (hour, minute, shown) in [
      (17, 0, 'in 1 h 10 min'),
      (17, 10, 'in 1 h'),
      (17, 11, 'in 59 min'),
      (18, 5, 'in 5 min'),
    ]) {
      await start(tester, hour: hour, minute: minute);
      expect(inCard(shown), findsOneWidget);
      expect(inCard('Maghrib'), findsOneWidget);
      expect(inCard('Next prayer · 18:10'), findsOneWidget);
      await tester.leave();
    }
  });

  testWidgets('it also counts to the other times, unless they are hidden', (
    tester,
  ) async {
    Finder marked() => find.byWidgetPredicate(
      (widget) => widget is MomentSymbol && widget.isMarked,
    );
    // How many are marked: the next prayer, and the time that is before it.
    for (final (shows, hour, name, marks) in [
      (true, 22, 'Midnight', 2),
      // That night began yesterday.
      (true, 1, 'Last third of the night', 2),
      (true, 4, 'Fajr', 1),
      (true, 6, 'Sunrise', 1),
      (false, 22, 'Fajr', 1),
      (false, 1, 'Fajr', 1),
      (false, 6, 'Sunrise', 0),
    ]) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, hour),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(showsOtherTimes: shows),
        ),
      );
      await tester.start(app);
      expect(inCard(name), findsOneWidget, reason: '$hour, $shows');
      expect(marked(), findsNWidgets(marks), reason: '$hour, $shows');
      await tester.leave();
    }
  });

  testWidgets('after the adhan it counts to the iqama, then to the next', (
    tester,
  ) async {
    const mosque = NotificationSettings(iqamaOffsets: {Prayer.dhuhr: 20});
    // Dhuhr is at 12:30.
    for (final (minute, name, label, left) in [
      (29, 'Dhuhr', 'Next prayer · 12:30', 'in 1 min'),
      (35, 'Dhuhr', 'Until the iqama · 12:50', 'in 15 min'),
      (50, 'Asr', 'Next prayer · 15:45', 'in 2 h 55 min'),
    ]) {
      await start(tester, hour: 12, minute: minute, notifications: mosque);
      expect(inCard(name), findsOneWidget);
      expect(inCard(label), findsOneWidget);
      expect(inCard(left), findsOneWidget);
      expect(inDay('Iqama 12:50'), findsOneWidget);
      await tester.leave();
    }
  });

  testWidgets('the next prayer is marked', (tester) async {
    const prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    bool isMarked(String name) {
      final row = tester.element(inDay(name));
      final ground = tester.widget<Material>(
        find
            .ancestor(
              of: inDay(name),
              matching: find.byWidgetPredicate(
                (w) => w is Material && w.type != MaterialType.transparency,
              ),
            )
            .first,
      );
      return ground.color == Theme.of(row).colorScheme.secondaryContainer;
    }

    await start(tester);
    expect(prayers.where(isMarked), ['Asr']);
    await tester.leave();
    // After the last prayer of a day comes the first of the next.
    await start(tester, hour: 21);
    expect(prayers.where(isMarked), ['Fajr']);
    await tester.leave();
  });

  testWidgets('the city and the compass are two buttons', (tester) async {
    await start(tester);
    await tester.tap(find.text('Algiers'));
    await tester.settle(10);
    expect(find.byType(LocationScreen), findsOneWidget);
    await tester.goBack();
    await tester.tap(find.text('Qibla'));
    await tester.settle(10);
    expect(find.byType(QiblaScreen), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a saved place gets the better Arabic name of an update', (
    tester,
  ) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: AppSettings(
        onboarded: true,
        place: algiers.withArabicName(null),
      ),
    );
    await tester.start(app);
    expect(app.store.value.place?.arabicName, algiers.arabicName);
    expect(app.store.value.place?.point, algiers.point);
    await tester.leave();
  });

  testWidgets('the Hijri date opens the calendar', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    expect(find.text('21 Ramadan 1447 AH'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Calendar'));
    expect(find.byType(CalendarScreen), findsOneWidget);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('the ring fills until the day ends, and then the night', (
    tester,
  ) async {
    // Fajr is at 5:00 and Maghrib at 18:10.
    for (final (hour, words, share) in [
      (3, 'Night ends in', 0.8),
      (13, 'Day ends in', 0.6),
      (21, 'Night ends in', 0.25),
    ]) {
      await start(tester, hour: hour);
      expect(find.text(words), findsOneWidget);
      if (hour == 13) expect(find.text('5 h 10 min 0 s'), findsOneWidget);
      final ring = tester.widget<WavyRing>(
        find.descendant(
          of: find.byType(DayPartCard),
          matching: find.byType(WavyRing),
        ),
      );
      expect(ring.value, closeTo(share, 0.03), reason: words);
      await tester.leave();
    }
  });

  testWidgets('the first card grows with the text of the phone', (
    tester,
  ) async {
    // On screen, after anything that makes it fit.
    double height() => tester.getRect(inCard('in 1 h 10 min')).height;
    await start(tester, hour: 17, scale: 0.7);
    final small = height();
    await tester.leave();
    await start(tester, hour: 17, scale: 1.4);
    expect(height(), greaterThan(small * 1.5));
    await tester.leave();
  });

  testWidgets('a phone shows the five prayers without scrolling', (
    tester,
  ) async {
    // With the bars of the phone.
    tester.view.padding = tester.view.viewPadding = const FakeViewPadding(
      top: 36,
      bottom: 20,
    );
    addTearDown(tester.view.reset);
    for (final size in const [Size(377, 831), Size(412, 915)]) {
      // With Duha, and while a forbidden time lasts.
      await start(
        tester,
        hour: 17,
        size: size,
        // The letters of the test font are wider than real ones.
        scale: 0.7,
        calculator: const AdhanDartCalculator(),
      );
      expect(inDay('Duha'), findsOneWidget);
      expect(
        tester.getRect(inDay('Isha')).bottom,
        lessThan(tester.getRect(find.byType(FloatingBar)).top),
        reason: '$size',
      );
      await tester.drag(inDay('Asr'), const Offset(0, -600));
      await tester.settle();
      // Nothing ends below the floating bar.
      expect(
        tester.getRect(find.text('Share')).bottom,
        lessThan(tester.getRect(find.byType(FloatingBar)).top),
      );
      await tester.leave();
    }
  });

  testWidgets('times are written as on the phone', (tester) async {
    await start(tester);
    expect(inDay('18:10'), findsOneWidget);
    await tester.leave();
    final app = await start(tester, has24Hours: false);
    expect(inDay('6:10 PM'), findsOneWidget);
    // Changed in the settings of the phone meanwhile.
    app.device.has24Hours = true;
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.settle(10);
    expect(inDay('18:10'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('one line tells about the forbidden times, and explains them', (
    tester,
  ) async {
    // Algiers, with the real sun: it is highest at 12:58 that day.
    for (final (hour, minute, line) in [
      (11, 0, 'Voluntary prayers allowed until 12:48'),
      (12, 50, 'No voluntary prayers until 12:59'),
      // From Asr on, not only while the sun sinks.
      (16, 30, 'After Asr: no voluntary prayers until 18:50'),
      (18, 40, 'No voluntary prayers until 18:50'),
    ]) {
      await start(
        tester,
        hour: hour,
        minute: minute,
        calculator: const AdhanDartCalculator(),
      );
      expect(inCard(line), findsOneWidget);
      expect(
        find.textContaining(RegExp('oluntary|orbidden')),
        findsOneWidget,
        reason: 'the only place on home',
      );
      await tester.tapOn(find.text(line));
      expect(find.byType(ForbiddenTimesScreen), findsOneWidget);
      expect(find.text('12:48 – 12:59'), findsOneWidget);
      await tester.leave();
    }
    // What is allowed, and who says so.
    await start(tester, calculator: const AdhanDartCalculator());
    await tester.go('/forbidden-times');
    await tester.scrollUntilVisible(
      find.text('A missed obligatory prayer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('midday and sunset: Hanafi'), findsOneWidget);
    // Its hadith is one tap away.
    expect(find.text('Sahih al-Bukhari 597'), findsNothing);
    await tester.tapOn(find.text('A missed obligatory prayer'));
    expect(find.text('Sahih al-Bukhari 597'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('screen readers hear a prayer with its time', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    expect(find.bySemanticsLabel(RegExp('Asr, 15:45')), findsWidgets);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('after Isha it shows tomorrow', (tester) async {
    await start(tester, hour: 21);
    expect(inDay('Tomorrow'), findsOneWidget);
    expect(inDay('Wednesday, March 11, 2026'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('blocked notifications show a warning until they are allowed', (
    tester,
  ) async {
    final app = await start(tester, blocked: true);
    const warning =
        'Notifications are off for Ascend. '
        "Turn them on in your phone's settings.";
    expect(find.text(warning), findsOneWidget);
    await tester.tap(find.text(warning));
    await tester.settle(10);
    expect(find.byType(DeliveryWarning), findsNothing);
    app.device.blocked = false;
    await tester.tap(find.byType(BackButton));
    await tester.settle(10);
    expect(find.byType(DeliveryWarning), findsOneWidget);
    expect(find.text(warning), findsNothing);
    await tester.leave();
  });

  testWidgets('without a city, it asks for one', (tester) async {
    await start(tester, hasPlace: false);
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    // Nobody knows the Hijri day yet, but the calendar can be opened.
    expect(find.byTooltip('Calendar'), findsOneWidget);
    expect(find.byType(NextPrayerCard), findsNothing);
    await tester.leave();
  });

  testWidgets('days without times say so and offer what can help', (
    tester,
  ) async {
    const message = 'Prayer times cannot be calculated for this day here.';
    await start(tester, calculator: const _NoTimesCalculator());
    expect(find.text(message), findsOneWidget);
    // No other rule finds more days than the automatic one.
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    expect(find.textContaining('high latitudes'), findsNothing);
    expect(find.byType(NextPrayerCard), findsNothing);
    await tester.leave();
    await start(
      tester,
      calculator: const _NoTimesCalculator(),
      calculation: const CalculationSettings(
        highLatitude: HighLatitudeMode.middleOfNight,
      ),
    );
    await tester.tap(find.text('Open the prayer time method'));
    await tester.settle(10);
    expect(find.text('Fajr and Isha on short nights'), findsOneWidget);
    await tester.leave();
  });
}

final class _NoTimesCalculator implements PrayerTimesCalculator {
  const new();

  @override
  Result<PrayerDay> compute({
    required CivilDate date,
    required DateTime noon,
    required GeoPoint point,
    required CalculationSettings settings,
  }) => const Err(PrayerTimesUnavailable());
}

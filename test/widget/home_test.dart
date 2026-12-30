import 'dart:async';

import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_screen.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_card.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/hijri/presentation/hijri_date_card.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_screen.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/prayer_times/presentation/sky_stage.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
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
    QuranRepository? quran,
    AthkarSettings athkar = const AthkarSettings(),
    // The test font is wider than a real one. From 600 on, tabs move aside.
    Size size = const Size(599, 900),
  }) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour, minute),
      calculator: calculator,
      quran: quran,
      settings: AppSettings(
        onboarded: true,
        place: hasPlace ? algiers : null,
        calculation: calculation,
        athkar: athkar,
        // This day is in Ramadan, so a plan with it would not ask.
        fasting: const FastingSettings(
          askOnHome: true,
          plan: FastingPlan(days: {}),
        ),
      ),
    );
    app.device
      ..blocked = blocked
      ..has24Hours = has24Hours;
    await tester.start(app, size: size, textScale: scale);
    return app;
  }

  Finder onHome(String text) => find.descendant(
    of: find.byType(UpcomingTimes),
    matching: find.text(text),
  );

  Finder inDay(String text) =>
      find.descendant(of: find.byType(DayScreen), matching: find.text(text));

  testWidgets('the whole day has every time, in order, with its bell', (
    tester,
  ) async {
    await start(tester);
    await tester.openWholeDay();
    var above = 0.0;
    for (final name in [
      ...['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
      ...['Midnight', 'Last third of the night'],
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
    await tester.openWholeDay();
    expect(inDay('Today'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Next day'));
    expect(inDay('Tomorrow'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Next day'));
    expect(inDay('Thursday, March 12, 2026'), findsOneWidget);
    await tester.tapOn(inDay('Thursday, March 12, 2026'));
    expect(inDay('Today'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('one button has the athkar in their time, else the counter', (
    tester,
  ) async {
    const labels = {
      8: 'Morning athkar',
      13: 'After-prayer athkar',
      14: null,
      17: 'Evening athkar',
    };
    for (final scale in [1.0, 2.0]) {
      for (final MapEntry(key: hour, value: due) in labels.entries) {
        await start(tester, hour: hour, scale: scale);
        for (final label in labels.values.nonNulls) {
          expect(
            find.text(label),
            label == due ? findsOneWidget : findsNothing,
            reason: '$label at $hour',
          );
        }
        if (due != null) {
          // It is the same button as the counter.
          expect(find.text('Dhikr counter'), findsNothing);
          await tester.tapOn(find.text(due));
          expect(find.byType(AthkarReaderScreen), findsOneWidget);
          await tester.tap(find.byType(BackButton));
          await tester.settle(10);
        } else {
          await tester.tapOn(find.text('Dhikr counter'));
          expect(find.byType(TasbeehCounterScreen), findsOneWidget);
        }
        await tester.leave();
      }
    }
  });

  testWidgets('the countdown says what it counts to, unlike a time of day', (
    tester,
  ) async {
    // Maghrib is at 18:10.
    for (final (hour, minute, shown) in [
      (17, 0, '1:10:00'),
      (17, 10, '1:00:00'),
      (17, 11, '59 min'),
      (18, 5, '5 min'),
    ]) {
      await start(tester, hour: hour, minute: minute);
      expect(find.text(shown), findsOneWidget);
      expect(find.text('until Maghrib'), findsOneWidget);
      await tester.leave();
    }
  });

  testWidgets('home lists the five prayers, and the rest is on a page', (
    tester,
  ) async {
    const prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    void showsList() {
      var above = 0.0;
      for (final name in prayers) {
        final y = tester.getCenter(onHome(name)).dy;
        expect(y, greaterThan(above), reason: name);
        above = y;
      }
      expect(onHome('Sunrise'), findsNothing);
    }

    bool isMarked(String name) =>
        tester.widget<Text>(onHome(name)).style!.fontWeight == FontWeight.w700;

    await start(tester);
    showsList();
    expect(prayers.where(isMarked), ['Asr']);
    await tester.openWholeDay();
    for (final name in [...prayers, 'Sunrise']) {
      expect(inDay(name), findsOneWidget, reason: name);
    }
    await tester.tapOn(find.byTooltip('Next day'));
    await tester.goBack();
    expect(find.byType(DayScreen), findsNothing);
    // It opens on the day of the next prayer again.
    await tester.openWholeDay();
    expect(inDay('Today'), findsOneWidget);
    await tester.leave();
    // After the last prayer of a day comes the first of the next.
    await start(tester, hour: 21);
    showsList();
    expect(prayers.where(isMarked), ['Fajr']);
    await tester.leave();
  });

  testWidgets('the sky says what it counts to once', (tester) async {
    await start(tester, hour: 17);
    Finder inSky(String text) =>
        find.descendant(of: find.byType(SkyStage), matching: find.text(text));
    expect(inSky('Maghrib'), findsNothing);
    expect(inSky('المغرب'), findsNothing);
    expect(inSky('until Maghrib'), findsOneWidget);
    expect(find.text('18:10'), findsOneWidget);
    expect(onHome('18:10'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the city and the compass are two buttons', (tester) async {
    await start(tester);
    await tester.tap(find.text('Algiers'));
    await tester.settle(10);
    expect(find.byType(LocationScreen), findsOneWidget);
    await tester.goBack();
    await tester.tap(find.byTooltip('Qibla'));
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
    await tester.tapOn(find.byType(HijriDateCard));
    expect(find.byType(CalendarScreen), findsOneWidget);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('the fasting card asks, then counts down either way', (
    tester,
  ) async {
    Finder inPill(Finder what) =>
        find.descendant(of: find.byType(FastingCard), matching: what);
    for (final (hour, left) in [(13, '5 h 10 min'), (17, '1 h 10 min')]) {
      await start(tester, hour: hour, scale: 0.8);
      expect(
        find.descendant(
          of: find.byType(HijriDateCard),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );
      await tester.tap(find.text('Yes'));
      await tester.settle(10);
      final countdown = inPill(find.text('Iftar in $left'));
      expect(countdown, findsOneWidget);
      // A tap still changes the answer.
      await tester.tapOn(countdown);
      await tester.tap(find.text('No'));
      await tester.settle(10);
      final day = inPill(find.textContaining('Day ends in $left'));
      expect(day, findsOneWidget);
      expect(tester.widget<Text>(day).data, endsWith(' s'));
      await tester.tapOn(day);
      await tester.tap(find.text('Yes'));
      await tester.settle(10);
      expect(countdown, findsOneWidget);
      await tester.leave();
    }
  });

  testWidgets('from Maghrib on the fasting card counts down to Fajr', (
    tester,
  ) async {
    await start(tester, hour: 21);
    expect(find.text('Yes'), findsNothing);
    expect(find.textContaining('Night ends in '), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the words in the sky grow with the text of the phone', (
    tester,
  ) async {
    // On screen, after anything that makes them fit.
    double heightOf(String text) =>
        tester.getRect(find.text(text).first).height;
    for (final (size, hour) in [
      (const Size(412, 915), 17),
      (const Size(599, 900), 17),
      (const Size(599, 900), 22),
    ]) {
      final words = hour == 17 ? 'until Maghrib' : 'until Fajr';
      await start(tester, hour: hour, size: size, scale: 0.7);
      final small = heightOf(words);
      await tester.leave();
      await start(tester, hour: hour, size: size, scale: 1.4);
      expect(heightOf(words), greaterThan(small * 1.5), reason: '$size $hour');
      await tester.leave();
    }
  });

  testWidgets('home fits a phone, under a sky that keeps its size', (
    tester,
  ) async {
    double overflow() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .maxScrollExtent;
    double sky() => tester.getSize(find.byType(SkyStage)).height;
    // With the bars of the phone.
    tester.view.padding = tester.view.viewPadding = const FakeViewPadding(
      top: 36,
      bottom: 20,
    );
    addTearDown(tester.view.reset);
    for (final size in const [Size(377, 831), Size(412, 915)]) {
      // With the question, the forbidden time and the athkar all at once.
      await start(
        tester,
        hour: 17,
        size: size,
        // The letters of the test font are wider than real ones.
        scale: 0.7,
        calculator: const AdhanDartCalculator(),
      );
      expect(find.text('Yes'), findsOneWidget);
      expect(
        find.text('After Asr: no voluntary prayers until 18:50'),
        findsOneWidget,
      );
      expect(overflow(), 0, reason: '$size');
      expect(
        tester.getRect(find.byType(DhikrTile)).bottom,
        lessThanOrEqualTo(size.height - 100),
        reason: '$size',
      );
      final before = sky();
      await tester.tap(find.text('No'));
      await tester.settle(10);
      expect(sky(), before);
      await tester.leave();
    }
    // Nothing is cut off with large text.
    await start(tester, size: const Size(360, 740), scale: 2);
    expect(overflow(), greaterThan(0));
    await tester.leave();
  });

  testWidgets('times are written as on the phone', (tester) async {
    await start(tester);
    expect(onHome('18:10'), findsOneWidget);
    await tester.leave();
    final app = await start(tester, has24Hours: false);
    expect(onHome('6:10 PM'), findsOneWidget);
    // Changed in the settings of the phone meanwhile.
    app.device.has24Hours = true;
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.settle(10);
    expect(onHome('18:10'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the forbidden times are listed, and announced while they last', (
    tester,
  ) async {
    // Algiers, with the real sun: it is highest at 12:58 that day.
    await start(tester, calculator: const AdhanDartCalculator());
    await tester.openWholeDay();
    expect(find.text('Forbidden prayer times'), findsOneWidget);
    expect(find.text('12:48 – 12:59'), findsOneWidget);
    expect(find.textContaining('oluntary prayers until'), findsNothing);
    await tester.leave();
    await start(
      tester,
      hour: 12,
      minute: 50,
      calculator: const AdhanDartCalculator(),
    );
    expect(find.text('No voluntary prayers until 12:59'), findsOneWidget);
    // It leads to what is allowed, and who says so.
    await tester.tap(find.text('No voluntary prayers until 12:59'));
    await tester.settle();
    expect(find.text('Forbidden prayer times'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('A missed obligatory prayer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Hanafi school'), findsOneWidget);
    await tester.leave();
    // From Asr on, not only while the sun sinks.
    for (final (hour, minute) in [(16, 30), (18, 40)]) {
      await start(
        tester,
        hour: hour,
        minute: minute,
        calculator: const AdhanDartCalculator(),
      );
      expect(
        find.text(
          hour == 16
              ? 'After Asr: no voluntary prayers until 18:50'
              : 'No voluntary prayers until 18:50',
        ),
        findsOneWidget,
      );
      await tester.leave();
    }
    await start(tester, hour: 19, calculator: const AdhanDartCalculator());
    expect(find.textContaining('oluntary prayers until'), findsNothing);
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
    await tester.openWholeDay();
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

  testWidgets('the counter tile shows its dhikr, without a number', (
    tester,
  ) async {
    await start(tester, hour: 14);
    final tile = find.byType(DhikrTile);
    Finder on(Finder what) => find.descendant(of: tile, matching: what);
    expect(on(find.text('Subhan Allahi wa bihamdih')), findsOneWidget);
    await tester.tapOn(tile);
    await tester.tap(find.byKey(const ValueKey('tasbeeh-tap')));
    await tester.settle(10);
    await tester.binding.handlePopRoute();
    await tester.settle(10);
    expect(on(find.textContaining(RegExp('[0-9]'))), findsNothing);
    await tester.leave();
  });

  testWidgets('without a city, it asks for one and the counter works', (
    tester,
  ) async {
    await start(tester, hasPlace: false);
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.text('Dhikr counter'), findsOneWidget);
    // Nobody knows the Hijri day yet, but the calendar can be opened.
    expect(find.byTooltip('Calendar'), findsOneWidget);
    expect(find.byType(UpcomingTimes), findsNothing);
    await tester.leave();
  });

  testWidgets('the main button starts the Quran, then goes on in it', (
    tester,
  ) async {
    final quran = _OneSurah();
    await start(tester, quran: quran);
    expect(find.text('Start reading'), findsOneWidget);
    await tester.leave();
    quran.last = (surah: 1, ayah: 5);
    await start(tester, quran: quran);
    expect(find.text('Start reading'), findsNothing);
    expect(find.text('Al-Fatihah 5'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('nothing moves when the place in the Quran is found', (
    tester,
  ) async {
    final quran = _OneSurah()..wait = Completer();
    await start(tester, quran: quran);
    final before = tester.getRect(find.byType(ContinueReadingButton));
    expect(find.text('Start reading'), findsNothing);
    quran.wait!.complete();
    await tester.settle(10);
    expect(find.text('Start reading'), findsOneWidget);
    expect(tester.getRect(find.byType(ContinueReadingButton)), before);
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
    expect(find.byType(UpcomingTimes), findsNothing);
    expect(find.text('Start reading'), findsOneWidget);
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

final class _OneSurah extends EmptyQuran {
  AyahRef? last;
  Completer<void>? wait;

  @override
  Future<List<Surah>> surahs() async => const [
    Surah(
      number: 1,
      nameArabic: 'الفاتحة',
      nameLatin: 'Al-Fatihah',
      meaning: 'The Opening',
      ayahCount: 7,
      isMeccan: true,
    ),
  ];

  @override
  Future<Readings> readings() async {
    await wait?.future;
    return Readings([Reading(id: 1, last: last)]);
  }
}

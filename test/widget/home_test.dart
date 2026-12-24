import 'dart:async';

import 'package:ascend/app.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_screen.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_list.dart';
import 'package:ascend/features/prayer_times/presentation/day_screen.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// What the first screen shows, and when.
void main() {
  setUpAll(initializeDateFormatting);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<TestApp> start(
    WidgetTester tester, {
    int hour = 13,
    bool hasPlace = true,
    bool blocked = false,
    double scale = 1,
    PrayerTimesCalculator calculator = const FixedTimesCalculator(
      'Africa/Algiers',
    ),
    CalculationSettings calculation = const CalculationSettings(),
    QuranRepository? quran,
    AthkarSettings athkar = const AthkarSettings(),
    Size size = const Size(599, 900),
  }) async {
    tester.view
      // The test font is wider than a real one. From 600 on, tabs move aside.
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour),
      calculator: calculator,
      quran: quran,
      settings: AppSettings(
        onboarded: true,
        place: hasPlace ? algiers : null,
        calculation: calculation,
        athkar: athkar,
        // This day is in Ramadan, so a plan with it would not ask.
        fasting: const FastingSettings(plan: FastingPlan(days: {})),
      ),
    );
    app.device.blocked = blocked;
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    return app;
  }

  Future<void> stop(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder inList(String text) =>
      find.descendant(of: find.byType(DayList), matching: find.text(text));
  Finder inDay(String text) => find.descendant(
    of: find.byType(DayScreen),
    matching: find.textContaining(text),
  );

  testWidgets('the five prayers are on the first screen, one below the other', (
    tester,
  ) async {
    await start(tester);
    for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(inList(name), findsOneWidget);
      expect(tester.getRect(inList(name)).bottom, lessThan(900 - 80));
    }
    expect(inList('Sunrise'), findsNothing);
    expect(
      tester.getCenter(inList('Fajr')).dy,
      lessThan(tester.getCenter(inList('Isha')).dy),
    );
    // It leads to the page with every time and its bell.
    await tester.tap(inList('Asr'));
    await settle(tester);
    expect(inDay('Isha'), findsOneWidget);
    expect(inDay('Tuesday, March 10'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(DayScreen), findsNothing);
    await stop(tester);
  });

  testWidgets('large text puts the notes under the names', (tester) async {
    for (final (scale, isBeside) in [(1.0, true), (2.0, false)]) {
      await start(tester, scale: scale);
      expect(
        (tester.getCenter(inList('Fajr')).dy -
                    tester.getCenter(inList('Morning athkar')).dy)
                .abs() <
            4,
        isBeside,
      );
      await stop(tester);
    }
  });

  testWidgets('what belongs to a prayer stands beside it', (tester) async {
    await start(tester, hour: 17);
    double y(String text) => tester.getCenter(inList(text)).dy;
    expect(y('Morning athkar'), closeTo(y('Fajr'), 2));
    expect(y('Evening athkar'), closeTo(y('Asr'), 2));
    // The question has room of its own, right below Maghrib.
    expect(y('Fasting today?'), inExclusiveRange(y('Maghrib'), y('Isha')));
    await tester.tap(inList('Yes'));
    await settle(tester);
    expect(y('Iftar in 1 h 10 min'), closeTo(y('Maghrib'), 2));
    // The notes are their own buttons.
    await tester.tap(inList('Evening athkar'));
    await settle(tester);
    expect(find.byType(DayScreen), findsNothing);
    expect(find.byType(AthkarReaderScreen), findsOneWidget);
    await stop(tester);
  });

  testWidgets('athkar of the evening before stand above a new day', (
    tester,
  ) async {
    // Isha is over at 19:40, and these athkar last until midnight.
    await start(
      tester,
      hour: 21,
      athkar: const AthkarSettings(eveningEnd: EveningEnd.midnight),
    );
    expect(inList('Evening athkar'), findsOneWidget);
    expect(inList('Morning athkar'), findsNothing);
    expect(
      tester.getCenter(inList('Evening athkar')).dy,
      lessThan(tester.getCenter(inList('Fajr')).dy),
    );
    // The fast of today is not a matter of tomorrow's Maghrib.
    expect(inList('Fasting today?'), findsNothing);
    await stop(tester);
  });

  testWidgets('screen readers hear a prayer with its time', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    expect(find.bySemanticsLabel(RegExp('Asr, 15:45')), findsWidgets);
    semantics.dispose();
    await stop(tester);
  });

  testWidgets('after Isha it shows tomorrow', (tester) async {
    await start(tester, hour: 21);
    expect(inList('Tomorrow'), findsOneWidget);
    await tester.tap(inList('Fajr'));
    await settle(tester);
    expect(inDay('Wednesday, March 11'), findsOneWidget);
    await stop(tester);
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
    await settle(tester);
    expect(find.byType(BlockedWarning), findsNothing);
    app.device.blocked = false;
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(BlockedWarning), findsOneWidget);
    expect(find.text(warning), findsNothing);
    await stop(tester);
  });

  testWidgets('the counter is one tap away, beside the date', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Dhikr counter'));
    await settle(tester);
    expect(find.byType(TasbeehCounterScreen), findsOneWidget);
    await stop(tester);
  });

  testWidgets('without a city, it asks for one and the counter works', (
    tester,
  ) async {
    await start(tester, hasPlace: false);
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.text('Dhikr counter'), findsOneWidget);
    expect(find.byType(DayList), findsNothing);
    await stop(tester);
  });

  testWidgets('home fits a phone without scrolling', (tester) async {
    await start(tester, hour: 17, size: const Size(412, 915));
    // Only the question of the day may need a little more.
    await tester.tap(inList('No'));
    await settle(tester);
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(page.position.maxScrollExtent, 0);
    await stop(tester);
  });

  testWidgets('the main button starts the Quran, then goes on in it', (
    tester,
  ) async {
    final quran = _OneSurah();
    await start(tester, quran: quran);
    expect(find.text('Continue reading'), findsNothing);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    await stop(tester);
    quran.last = (surah: 1, ayah: 5);
    await start(tester, quran: quran);
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Al-Fatihah 5'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('nothing moves when the place in the Quran is found', (
    tester,
  ) async {
    final quran = _OneSurah()..wait = Completer();
    await start(tester, quran: quran);
    final before = tester.getRect(find.byType(ContinueReadingButton));
    expect(find.text('Start reading'), findsNothing);
    quran.wait!.complete();
    await settle(tester);
    expect(find.text('Start reading'), findsOneWidget);
    expect(tester.getRect(find.byType(ContinueReadingButton)), before);
    await stop(tester);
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
    expect(find.byType(DayList), findsNothing);
    expect(find.text('Start reading'), findsOneWidget);
    await stop(tester);
    await start(
      tester,
      calculator: const _NoTimesCalculator(),
      calculation: const CalculationSettings(
        highLatitude: HighLatitudeMode.middleOfNight,
      ),
    );
    await tester.tap(find.text('Open the prayer time method'));
    await settle(tester);
    expect(find.text('High latitudes'), findsOneWidget);
    await stop(tester);
  });
}

final class _NoTimesCalculator implements PrayerTimesCalculator {
  const new();

  @override
  Result<PrayerDay> compute({
    required CivilDate date,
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

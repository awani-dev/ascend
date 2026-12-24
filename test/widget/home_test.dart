import 'dart:async';

import 'package:ascend/app.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_screen.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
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
    int minute = 0,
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

  Finder inTimes(String text) =>
      find.descendant(of: find.byType(DayTimes), matching: find.text(text));

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await settle(tester);
    await tester.tap(target);
    await settle(tester);
  }

  testWidgets('every time of the day is on home, in order, with its bell', (
    tester,
  ) async {
    await start(tester);
    var above = 0.0;
    for (final name in [
      ...['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
      ...['Midnight', 'Last third of the night'],
    ]) {
      final y = tester.getCenter(inTimes(name)).dy;
      expect(y, greaterThan(above), reason: name);
      above = y;
    }
    // Asr has not come yet, so its bell is for today.
    for (final (state, next) in [
      ('Sound', 'Vibrate only'),
      ('Vibrate only', 'Silent'),
      ('Silent', 'Sound'),
    ]) {
      await tapOn(tester, find.byTooltip('Asr · $state · Today'));
      expect(find.byTooltip('Asr · $next · Today'), findsOneWidget);
    }
    await stop(tester);
  });

  testWidgets('other days are one tap away, and so is the way back', (
    tester,
  ) async {
    await start(tester);
    expect(inTimes('Today'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Next day'));
    expect(inTimes('Tomorrow'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Next day'));
    expect(inTimes('Thursday, March 12, 2026'), findsOneWidget);
    await tapOn(tester, inTimes('Thursday, March 12, 2026'));
    expect(inTimes('Today'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('athkar stand beside the counter only while their time lasts', (
    tester,
  ) async {
    const labels = {8: 'Morning athkar', 13: null, 17: 'Evening athkar'};
    for (final scale in [1.0, 2.0]) {
      for (final MapEntry(key: hour, value: due) in labels.entries) {
        await start(tester, hour: hour, scale: scale);
        for (final label in ['Morning athkar', 'Evening athkar']) {
          expect(
            find.text(label),
            label == due ? findsOneWidget : findsNothing,
            reason: '$label at $hour',
          );
        }
        if (due != null) {
          expect(inTimes(due), findsNothing);
          await tapOn(tester, find.text(due));
          expect(find.byType(AthkarReaderScreen), findsOneWidget);
          await tester.tap(find.byType(BackButton));
          await settle(tester);
        }
        await tapOn(tester, find.text('Dhikr counter'));
        expect(find.byType(TasbeehCounterScreen), findsOneWidget);
        await stop(tester);
      }
    }
  });

  testWidgets('all buttons are in view without scrolling', (tester) async {
    await start(tester, hour: 17, size: const Size(412, 915));
    for (final label in ['Start reading', 'Evening athkar', 'Dhikr counter']) {
      expect(tester.getRect(find.text(label)).bottom, lessThan(915 - 80));
    }
    await stop(tester);
  });

  testWidgets('the fast of today is in view, beside the Hijri date', (
    tester,
  ) async {
    await start(tester, hour: 17, size: const Size(412, 915));
    expect(tester.getRect(find.text('Yes')).bottom, lessThan(915 - 80));
    await stop(tester);
    // Smaller, because the test font is so much wider than a real one.
    await start(tester, hour: 17, scale: 0.8);
    await tester.tap(find.text('Yes'));
    await settle(tester);
    expect(
      tester.getCenter(find.text('Iftar in 1 h 10 min')).dy,
      closeTo(tester.getCenter(find.textContaining('21 Ramadan')).dy, 4),
    );
    await stop(tester);
  });

  testWidgets('the forbidden times are listed, and announced while they last', (
    tester,
  ) async {
    // Algiers, with the real sun: it is highest at 12:58 that day.
    await start(tester, calculator: const AdhanDartCalculator());
    expect(find.text('Forbidden prayer times'), findsOneWidget);
    expect(find.text('12:48 – 12:59'), findsOneWidget);
    expect(find.textContaining('No voluntary prayers until'), findsNothing);
    await stop(tester);
    await start(
      tester,
      hour: 12,
      minute: 50,
      calculator: const AdhanDartCalculator(),
    );
    expect(find.text('No voluntary prayers until 12:59'), findsOneWidget);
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
    expect(inTimes('Tomorrow'), findsOneWidget);
    expect(inTimes('Wednesday, March 11, 2026'), findsOneWidget);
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
    expect(find.byType(DeliveryWarning), findsNothing);
    app.device.blocked = false;
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(DeliveryWarning), findsOneWidget);
    expect(find.text(warning), findsNothing);
    await stop(tester);
  });

  testWidgets('the counter button shows its dhikr and how far the round is', (
    tester,
  ) async {
    await start(tester);
    final card = find.ancestor(
      of: find.text('Dhikr counter'),
      matching: find.byType(InkWell),
    );
    Finder on(Finder what) => find.descendant(of: card, matching: what);
    expect(on(find.text('After prayer')), findsOneWidget);
    expect(find.byType(CountBar), findsNothing);
    await tapOn(tester, find.text('Dhikr counter'));
    await tester.tap(find.byKey(const ValueKey('tasbeeh-tap')));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(on(find.byType(CountBar)), findsOneWidget);
    expect(on(find.textContaining('33')), findsNothing);
    await stop(tester);
  });

  testWidgets('without a city, it asks for one and the counter works', (
    tester,
  ) async {
    await start(tester, hasPlace: false);
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.text('Dhikr counter'), findsOneWidget);
    expect(find.byType(DayTimes), findsNothing);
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
    expect(find.byType(DayTimes), findsNothing);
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
    expect(find.text('Fajr and Isha on short nights'), findsOneWidget);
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

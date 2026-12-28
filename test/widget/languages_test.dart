import 'dart:async';

import 'package:ascend/app.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:ascend/features/zad/presentation/challenge_card.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/covered_ayahs.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_session_end.dart';
import 'package:ascend/features/zad/presentation/narration.dart';
import 'package:ascend/features/zad/presentation/pause_tile.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

final _pages = [
  ...[
    '/',
    '/quran',
    '/athkar',
    '/alarms',
    '/settings',
    '/calendar',
    '/fasting',
    '/day',
    '/month',
    '/forbidden-times',
  ],
  ...['/moon', '/qibla', '/tasbeeh', '/tasbeeh/beforeSleep'],
  ...['/location', '/reliability'],
  ...['/read-athkar/morning', '/read/2/255', '/read'],
  '/zad',
  '/zad/hifz',
  '/zad/milestones',
  '/zad/challenge/later',
  for (final challenge in Challenge.values) '/zad/challenge/${challenge.name}',
];

/// Every page in every language, on a small phone with larger text. Words
/// that do not fit show up as an overflow, which fails the test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();

  setUpAll(initializeDateFormatting);

  testWidgets('the Qibla page fits in every language with double text', (
    tester,
  ) async {
    tester.useWindow(const Size(360, 640), textScale: 2);
    const jeddah = GeoPoint(21.54, 39.17);
    SatelliteReading heard(SatelliteAccess access, {int? age}) =>
        SatelliteReading(
          access: access,
          used: 12,
          inView: 31,
          age: Duration(seconds: age ?? 0),
          fix: age == null ? null : (point: jeddah, accuracyMeters: 18),
        );
    final problems = <String>[];
    for (final language in AppLanguage.values) {
      for (final (calibration, satellites) in [
        (Calibration.good, heard(.on, age: 0)),
        (Calibration.poor, heard(.on)),
        (null, heard(.on, age: 50)),
        (null, heard(.notAllowed)),
        (null, heard(.turnedOff)),
        (null, heard(.unavailable)),
      ]) {
        final app = TestApp(
          now: local('Africa/Algiers', 2026, 3, 10, 13),
          settings: AppSettings(
            onboarded: true,
            place: const Place(
              point: jeddah,
              zoneId: 'Asia/Riyadh',
              name: 'Jeddah',
              source: LocationSource.city,
            ),
            display: DisplaySettings(language: language),
          ),
        );
        app.device
          ..heard = satellites
          ..compass = calibration == null
              ? null
              : (
                  degrees: 200,
                  isTrueNorth: true,
                  errorDegrees: null,
                  calibration: calibration,
                  isDisturbed: false,
                );
        await tester.pumpWidget(app.wrap(const AscendApp()));
        await tester.pump(const Duration(milliseconds: 300));
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/qibla');
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final error = tester.takeException();
        if (error != null) {
          problems.add('${language.name}, ${satellites.access.name}: $error');
        }
        await tester.leave(6);
      }
    }
    expect(problems, isEmpty);
  });

  for (final language in AppLanguage.values) {
    testWidgets('${language.nativeName} fits', (tester) async {
      tester.useWindow(const Size(360, 640), textScale: 1.3);
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump(const Duration(milliseconds: 250));
        }
      }

      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language, clock: .twelveHours),
          // Shows everything about the full adhan.
          customSounds: const {'mine.mp3': 'Adhan'},
        ),
        quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
        athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
      );
      await app.services.alarms.save(
        const Alarm(id: AlarmId('a'), repeat: WeeklyRepeat({1, 4}, every: 2)),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await settle();
      final problems = <String>[];
      void check(String place) {
        if (tester.takeException() != null) problems.add(place);
      }

      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      for (final path in [
        ..._pages,
        for (final section in SettingsSection.values)
          '/section/${section.name}',
      ]) {
        router.go(path);
        await settle();
        check(path);
        // What starts below the screen is only laid out once it is near.
        final list = find.byType(Scrollable).hitTestable();
        if (path == '/qibla' || path.startsWith('/read')) continue;
        if (list.evaluate().isEmpty) continue;
        for (var i = 0; i < 3; i++) {
          await tester.drag(
            list.first,
            const Offset(0, -500),
            warnIfMissed: false,
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await settle();
        check('$path, further down');
      }
      // A session with every step: a verse to review, one to learn, the end.
      final day = CivilDate(2026, 3, 10);
      await app.services.zad.save([
        HifzAyah(
          ref: (surah: 112, ayah: 1),
          place: 0,
          memory: Memory(step: 2, due: day, last: day.addDays(-4)),
          slips: const {1: 2},
        ),
        const HifzAyah(ref: (surah: 112, ayah: 2), place: 1),
      ]);
      router.go('/');
      await settle();
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      )..invalidate(hifzProvider);
      await scope
          .read(settingsProvider.notifier)
          .change(
            (s) => s.copyWith(
              zad: const ZadSettings(
                withDhikr: true,
                reminder: PrayerAnchor(Prayer.isha),
              ),
              notifications: s.notifications.copyWith(
                quietHours: () => (
                  start: const MinuteOfDay(18 * 60),
                  end: const MinuteOfDay(4 * 60),
                ),
              ),
            ),
          );
      for (final path in ['/', '/section/quran']) {
        router.go(path);
        await settle();
        check('$path, with a reminder');
      }
      expect(find.byType(PauseTile, skipOffstage: false), findsOne);
      await tester.ensureVisible(find.byType(PauseTile, skipOffstage: false));
      await settle();
      check('the settings of Zad');
      await tester.tap(find.byType(PauseTile));
      await settle();
      expect(find.byType(Narration), findsOne);
      check('the choices of a pause');
      await tester.binding.handlePopRoute();
      await settle();
      unawaited(scope.read(zadDaysProvider.notifier).pause(last: day));
      await settle();
      expect(find.byType(PausedNotice), findsOne);
      check('a pause in the settings');
      for (final path in ['/quran', '/zad', '/zad/hifz']) {
        router.go(path);
        await settle();
        expect(find.byType(PausedNotice), findsOne);
        check('$path, during a pause');
      }
      unawaited(scope.read(zadDaysProvider.notifier).resume());
      await settle();
      for (final path in ['/quran', '/zad', '/zad/hifz', '/zad/session']) {
        router.go(path);
        await settle();
        check('$path, with verses');
      }
      expect(find.byType(CoveredAyahs), findsOne);
      for (var i = 0; i < 20; i++) {
        final next = find.byType(FilledButton).hitTestable();
        if (find.byType(CoveredAyahs).evaluate().isEmpty) break;
        await tester.ensureVisible(next.first);
        await tester.tap(next.first, warnIfMissed: false);
        await settle();
        check('step ${i + 1} of a session');
      }
      expect(find.byType(HifzSessionEnd), findsOne);
      // The challenges to choose from, one that runs, one whose days are over
      // and one that is complete. The session left milestones behind.
      router.go('/zad');
      await settle();
      final card = find.byType(ChallengeCard);
      await tester.scrollUntilVisible(
        card,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(card);
      await settle();
      await tester.tap(card);
      await settle();
      expect(find.byType(BottomSheet), findsOne);
      check('the challenges to choose from');
      await tester.binding.handlePopRoute();
      await settle();
      for (final run in [
        ChallengeRun(challenge: Challenge.mulk, first: day, days: 30),
        ChallengeRun(
          challenge: Challenge.kahf,
          first: day.addDays(-20),
          days: 7,
        ),
        ChallengeRun(challenge: Challenge.firm, first: day, surahs: const [1]),
      ]) {
        await app.services.zad.saveChallenge(run);
        scope.invalidate(challengeProvider);
        await settle();
        check('${run.challenge.name} on the Zad page');
        router.go('/zad/challenge/${run.challenge.name}');
        await settle();
        check('${run.challenge.name}, running');
        router.go('/zad');
        await settle();
      }
      router.go('/zad/milestones');
      await settle();
      check('the milestones');
      // What only a tap brings up: a reminder's choices and a new alarm.
      router.go('/section/notifications');
      await settle();
      final rule = find.byType(ExpansionTile).first;
      await tester.ensureVisible(rule);
      await settle();
      await tester.tap(rule);
      await settle();
      check('the choices of a reminder');
      router.go('/alarms');
      await settle();
      await tester.tap(find.byType(FloatingActionButton));
      await settle();
      check('a new alarm');
      final rows = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.unfold_more_outlined),
      );
      await tester.ensureVisible(rows.first);
      await settle();
      await tester.tap(rows.first);
      await settle();
      check('how an alarm repeats');
      await tester.leave(6);
      expect(problems, isEmpty);
    });
  }

  testWidgets('the digits of the athkar follow the settings', (tester) async {
    for (final hasArabicDigits in [false, true]) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(
            language: AppLanguage.arabic,
            arabicDigits: hasArabicDigits,
          ),
        ),
      );
      await tester.open(app, '/read-athkar/morning');
      final latin = find.textContaining(RegExp('[0-9]'));
      final arabic = find.textContaining(RegExp('[٠-٩]'));
      expect(hasArabicDigits ? arabic : latin, findsWidgets);
      expect(hasArabicDigits ? latin : arabic, findsNothing);
      await tester.leave();
    }
  });
}

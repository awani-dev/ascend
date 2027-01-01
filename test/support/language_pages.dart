import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';
import 'tester.dart';

final _pages = [
  ...['/', '/alarms', '/settings', '/calendar', '/month', '/forbidden-times'],
  ...['/moon', '/qibla'],
  ...['/location', '/reliability'],
];

/// Every page in every language, on a small phone with larger text. Words
/// that do not fit show up as an overflow, which fails the test.
///
/// Files run side by side and the tests in one do not, so a few files share the
/// languages.
void testPagesIn(Iterable<AppLanguage> languages) {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initializeDateFormatting);

  for (final language in languages) {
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
          // Shows everything about the iqama, the silence and the full adhan.
          notifications: const NotificationSettings(
            iqamaOffsets: {Prayer.dhuhr: 20},
            jumuahAt: MinuteOfDay(13 * 60),
          ),
          doNotDisturb: const DoNotDisturbSettings(enabled: true),
          customSounds: const {'mine.mp3': 'Adhan'},
        ),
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
        if (path == '/qibla') continue;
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
      for (final name in ['all', 'jumuah', 'at-duha']) {
        router.go('/prayer/$name');
        await settle();
        check('the page of $name');
      }
      // Each sheet that a row of these pages opens.
      for (final page in [
        '/prayer/dhuhr',
        '/prayer/jumuah',
        '/forbidden-times',
      ]) {
        router.go(page);
        await settle();
        final rows = find.byIcon(Icons.unfold_more_outlined);
        for (var i = 0; i < rows.evaluate().length; i++) {
          await tester.ensureVisible(rows.at(i));
          await settle();
          await tester.tap(rows.at(i));
          await settle();
          check('sheet $i of $page');
          Navigator.pop(tester.element(find.byType(BottomSheet)));
          await settle();
        }
      }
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
}

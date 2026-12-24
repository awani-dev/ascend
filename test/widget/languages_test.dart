import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

const _pages = [
  ...[
    '/',
    '/quran',
    '/athkar',
    '/alarms',
    '/settings',
    '/calendar',
    '/fasting',
    '/month',
  ],
  ...['/moon', '/qibla', '/tasbeeh', '/tasbeeh/afterPrayer'],
  ...['/location', '/reliability'],
  ...['/read-athkar/morning', '/read/2/255', '/read'],
];

/// Every page in every language, on a small phone with larger text. Words
/// that do not fit show up as an overflow, which fails the test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late AssetDatabases assets;

  setUpAll(() async {
    await initializeDateFormatting();
    directory = Directory.systemTemp.createTempSync('ascend_languages');
    assets = AssetDatabases(directory);
    await assets.open('quran.db');
    await assets.open('athkar.db');
  });
  tearDownAll(() async {
    for (final name in ['quran.db', 'athkar.db']) {
      (await assets.open(name)).close();
    }
    directory.deleteSync(recursive: true);
  });

  for (final language in AppLanguage.values) {
    testWidgets('${language.nativeName} fits', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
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
          display: DisplaySettings(language: language, use24Hour: false),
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
      final prayer = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(ChoiceChip),
      );
      await tester.ensureVisible(prayer.at(1));
      await settle();
      await tester.tap(prayer.at(1));
      await settle();
      check('an alarm around a prayer');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
      expect(problems, isEmpty);
    });
  }
}

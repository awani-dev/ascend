import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/home.dart';

/// Saving, sharing, suggestions, shortcuts and the layout of wide windows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late AssetDatabases assets;
  late TestApp app;
  late List<String> shared;

  setUpAll(() async {
    await initializeDateFormatting();
    directory = Directory.systemTemp.createTempSync('ascend_features');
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<GoRouter> start(
    WidgetTester tester, {
    Size size = const Size(412, 915),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    shared = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Share.invoke') shared.add(call.arguments as String);
        return null;
      },
    );
    app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
      athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  Future<void> stop(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await settle(tester);
    await tester.tap(target);
    await settle(tester);
  }

  testWidgets('a topic unfolds, and a saved chapter moves up', (tester) async {
    final router = await start(tester);
    router.go('/athkar');
    await settle(tester);
    expect(find.text('For travel'), findsNothing);
    await tapOn(tester, find.text('Travel'));
    await tapOn(tester, find.text('For travel'));
    await tester.tap(find.byTooltip('Save these athkar'));
    await settle(tester);
    expect(await app.services.athkar.savedCategories(), ['ch97']);
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    // Still in its topic, and among the saved ones further up.
    expect(find.text('For travel'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
    await settle(tester);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('For travel'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a dhikr, a verse and a day can be shared', (tester) async {
    final router = await start(tester);
    router.go('/read-athkar/ch97');
    await settle(tester);
    final dhikr = (await tester.runAsync(
      () => app.services.athkar.items('ch97'),
    ))!.first;
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await settle(tester);
    await tester.tap(find.byTooltip('Share'));
    expect(shared.single, startsWith(dhikr.arabic));
    expect(shared.single, contains(dhikr.translation));
    expect(shared.single, endsWith(dhikr.sourceEnglish ?? dhikr.source));

    router.go('/read/112/1');
    await settle(tester);
    await tester.tap(find.byTooltip('Share').hitTestable().first);
    await settle(tester);
    expect(shared.last, endsWith('(الإخلاص 1)'));

    router.go('/');
    await settle(tester);
    await openWholeDay(tester);
    await tapOn(tester, find.text('Share'));
    expect(shared.last, startsWith('Prayer times · Algiers\n'));
    expect(shared.last, contains('Asr: 15:45'));
    await stop(tester);
  });

  testWidgets('a suggested alarm can be checked, then saved', (tester) async {
    final router = await start(tester);
    router.go('/alarms');
    await settle(tester);
    await tapOn(tester, find.text('30 minutes before Fajr'));
    expect(await app.services.alarms.all(), isEmpty);
    await tapOn(tester, find.text('Save'));
    final alarm = (await app.services.alarms.all()).single;
    expect(alarm.offset.value, 30);
    expect(alarm.direction, AlarmDirection.before);
    expect((alarm.repeat as WeeklyRepeat).weekdays, WeeklyRepeat.allDays);
    expect(find.text('Suggestions'), findsNothing);
    await stop(tester);
  });

  testWidgets('Back from a launcher shortcut finds the prayers', (
    tester,
  ) async {
    await start(tester);
    for (final (page, title) in [
      ('qibla', 'Qibla'),
      ('tasbeeh', 'Dhikr counter'),
      ('widget/day', 'Home screen widget'),
    ]) {
      await tester.binding.handlePushRoute('ascend://open/$page');
      await settle(tester);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsWidgets,
      );
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
      expect(find.text('Asr'), findsWidgets);
    }
    // A link that leads nowhere shows the prayers and no error page.
    await tester.binding.handlePushRoute('ascend://open/nowhere');
    await settle(tester);
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    await stop(tester);
  });

  testWidgets('wide windows have the pages beside the content', (tester) async {
    final router = await start(tester, size: const Size(1000, 700));
    expect(find.byType(NavigationBar), findsNothing);
    final rail = find.byType(NavigationRail);
    for (final (label, path) in [
      ('Quran', '/quran'),
      ('Athkar', '/athkar'),
      ('Alarms', '/alarms'),
      ('Settings', '/settings'),
    ]) {
      await tester.tap(find.descendant(of: rail, matching: find.text(label)));
      await settle(tester);
      expect(router.state.uri.path, path);
    }
    // Rows do not stretch over the whole window.
    expect(
      tester.getSize(find.byType(SearchBar).hitTestable()).width,
      lessThan(720),
    );
    // Turning the phone keeps the page.
    tester.view.physicalSize = const Size(400, 800);
    await settle(tester);
    expect(rail, findsNothing);
    expect(router.state.uri.path, '/settings');
    await stop(tester);
  });

  testWidgets('nothing overflows on its side', (tester) async {
    final router = await start(tester, size: const Size(740, 360));
    for (final path in [
      ...[
        '/',
        '/quran',
        '/athkar',
        '/alarms',
        '/settings',
        '/calendar',
        '/fasting',
      ],
      ...['/month', '/moon', '/qibla', '/tasbeeh', '/tasbeeh/afterPrayer'],
      ...['/read-athkar/morning', '/read/2/255', '/read'],
      '/section/notifications',
    ]) {
      router.go(path);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: path);
    }
    await stop(tester);
  });
}

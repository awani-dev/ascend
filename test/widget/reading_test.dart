import 'package:ascend/core/badges.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// The Quran and athkar pages with the texts the app ships.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();

  setUpAll(initializeDateFormatting);

  for (final (language, scale) in [
    (AppLanguage.english, 1.0),
    (AppLanguage.arabic, 1.0),
    (AppLanguage.french, 2.0),
  ]) {
    testWidgets('${language.name} at ${scale}x', (tester) async {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language),
        ),
        quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
        athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
      );
      await tester.start(app, size: const Size(320, 640), textScale: scale);
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
      for (final (path, shows) in [
        ('/quran', find.byType(StarBadge)),
        ('/athkar', find.byType(SkyScene)),
        ('/read-athkar/morning', find.byType(ValuePill)),
        ('/read/2/1', find.byType(PageView)),
      ]) {
        router.go(path);
        await tester.load();
        expect(tester.takeException(), isNull, reason: path);
        for (var i = 0; i < 4 && shows.evaluate().isEmpty; i++) {
          // Very large text puts the list below the first screen.
          await tester.drag(
            find.byType(NestedScrollView),
            const Offset(0, -400),
          );
          await tester.load();
          expect(tester.takeException(), isNull, reason: path);
        }
        expect(shows, findsWidgets, reason: path);
      }
      await tester.leave();
    });
  }

  testWidgets('the reader hides its bar, and copies a verse', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );

    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        quran: QuranSettings(layout: QuranLayout.verses),
      ),
      quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
      athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
    );
    await tester.open(app, '/read/2/1', size: const Size(400, 800));
    double bar() =>
        tester.widget<AnimatedSlide>(find.byType(AnimatedSlide)).offset.dy;
    final page = find.byType(CustomScrollView);
    expect(find.text('Al-Baqara'), findsOneWidget);
    expect(bar(), 0);

    await tester.drag(page, const Offset(0, -300));
    await tester.load();
    expect(bar(), lessThan(0));
    await tester.drag(page, const Offset(0, 120));
    await tester.load();
    expect(bar(), 0);

    // Another layout keeps the place.
    await tester.tap(find.byTooltip('Text and page'));
    await tester.load();
    await tester.tap(find.text('Continuous text').last);
    await tester.load();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Verse list').last);
    await tester.load();
    Navigator.of(tester.element(find.text('Continuous text').last)).pop();
    await tester.load();

    await tester.tap(
      find
          .descendant(of: page, matching: find.byType(InkWell))
          .hitTestable()
          .at(1),
    );
    await tester.load();
    await tester.tap(find.text('Copy verse'));
    await tester.load();
    expect(copied, contains('('));
    expect(copied, isNot(contains('\u06DD')));
    expect(tester.takeException(), isNull);
    await tester.leave(5);
  });

  testWidgets('a swipe brings the next verse, and staying counts it', (
    tester,
  ) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        quran: QuranSettings(dailyGoal: 2),
      ),
      quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
      athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
    );
    await tester.start(app, size: const Size(400, 800));
    final router = GoRouter.of(tester.element(find.byType(NavigationBar)))
      ..go('/read');
    await tester.load();
    expect(find.text('0 of 2 verses today'), findsOneWidget);
    await tester.load(40);
    expect(find.text('1 of 2 verses today'), findsOneWidget);
    expect(app.device.pulses, hasLength(1));

    // Too quick: verse 2 is passed without counting yet.
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(0, -300), 1500);
      await tester.load(4);
    }
    expect(find.text('1 of 2 verses today'), findsOneWidget);
    await tester.load(20);
    expect(find.text('Today’s goal is complete'), findsOneWidget);
    expect(find.text('1 day in a row'), findsOneWidget);
    await tester.load(40);
    expect(find.text('Today’s goal is complete'), findsNothing);

    // The longest verse scrolls by itself, and turns once pulled past its end.
    router.go('/quran');
    await tester.load();
    router.go('/read/2/282');
    await tester.load();
    final long = find.descendant(
      of: find.byType(PageView),
      matching: find.byType(SingleChildScrollView),
    );
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: long.first, matching: find.byType(Scrollable)),
        )
        .position;
    expect(position.maxScrollExtent, greaterThan(100));
    await tester.drag(long.first, const Offset(0, -200));
    await tester.load();
    expect(position.pixels, greaterThan(100));
    position.jumpTo(position.maxScrollExtent);
    await tester.load();
    await tester.timedDrag(
      long.first,
      const Offset(0, -160),
      const Duration(milliseconds: 300),
    );
    await tester.load();
    expect(
      tester.widget<PageView>(find.byType(PageView)).controller!.page,
      7 + 282,
    );
    expect(tester.takeException(), isNull);
    await tester.leave(5);
  });

  group('long pages', () {
    late TestApp app;
    late GoRouter router;

    Future<void> start(
      WidgetTester tester, {
      QuranLayout layout = QuranLayout.ayah,
    }) async {
      app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          quran: QuranSettings(layout: layout),
        ),
        quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
        athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
      );
      await tester.start(app, size: const Size(400, 800));
      router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    }

    testWidgets('an arrow returns to the top', (tester) async {
      await start(tester);
      for (final (path, page) in [
        ('/athkar', find.byType(CustomScrollView)),
        ('/quran', find.byType(NestedScrollView)),
      ]) {
        router.go(path);
        await tester.load();
        final title = find.byType(SearchBar);
        final before = tester.getTopLeft(title);
        expect(find.byTooltip('Back to top'), findsNothing);
        for (var i = 0; i < 4; i++) {
          await tester.drag(page.first, const Offset(0, -500));
          await tester.load();
        }
        expect(find.byTooltip('Back to top').hitTestable(), findsOneWidget);
        await tester.tap(find.byTooltip('Back to top'));
        await tester.load();
        expect(tester.getTopLeft(title), before, reason: path);
        expect(find.byTooltip('Back to top'), findsNothing);
      }
      await tester.leave(6);
    });

    double page(WidgetTester tester) =>
        tester.widget<PageView>(find.byType(PageView)).controller!.page!;

    Future<Reading> current() async =>
        (await app.services.quran.readings()).current;

    Future<void> stay(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 3));
        await tester.load();
      }
    }

    testWidgets('looking something up records nothing', (tester) async {
      await start(tester);
      router.go('/quran');
      await tester.load();
      // The cards above the list leave little room for it.
      await tester.drag(find.byType(NestedScrollView), const Offset(0, -300));
      await tester.load();
      await tester.tap(find.text('Al-Baqara'));
      await tester.load();
      expect(page(tester), 7);
      expect(find.byTooltip('Back to the start of the surah'), findsNothing);
      await stay(tester);
      expect(find.textContaining('verses today'), findsNothing);
      await tester.fling(find.byType(PageView), const Offset(0, -300), 1500);
      await stay(tester);
      expect(page(tester), 8);
      expect((await current()).last, isNull);
      expect(await app.services.quran.readCounts(), {1: 0});
      // Neither the list nor home points there.
      router.go('/quran');
      await tester.load();
      expect(find.text('Start reading'), findsWidgets);
      expect(find.text('0 of 10'), findsOneWidget);
      await tester.leave(6);
    });

    testWidgets('continue reading goes on after the last verse read', (
      tester,
    ) async {
      await start(tester);
      router.go('/');
      await tester.load();
      await tester.ensureVisible(find.text('Start reading'));
      await tester.load();
      await tester.tap(find.text('Start reading'));
      await stay(tester);
      expect((await current()).last, (surah: 1, ayah: 1));
      await tester.fling(find.byType(PageView), const Offset(0, -300), 1500);
      await stay(tester);
      expect((await current()).last, (surah: 1, ayah: 2));
      expect(find.text('2 of 10 verses today'), findsOneWidget);

      // Going back over them does not move the place.
      await tester.fling(find.byType(PageView), const Offset(0, 300), 1500);
      await stay(tester);
      expect((await current()).last, (surah: 1, ayah: 2));

      // Neither does a jump, and one tap returns.
      await tester.tap(find.byTooltip('Go to a page or juz'));
      await tester.load();
      await tester.tap(find.text('30'));
      await stay(tester);
      expect(page(tester), greaterThan(5000));
      expect(find.text('Your place: Al-Faatiha 2'), findsOneWidget);
      expect((await current()).last, (surah: 1, ayah: 2));
      expect(await app.services.quran.readCounts(), {1: 2});
      await tester.tap(find.text('Return'));
      await tester.load();
      expect(page(tester), 1);
      expect(find.textContaining('Your place'), findsNothing);

      // Something else opened in between changes nothing.
      router.go('/read/18/10');
      await stay(tester);
      router.go('/');
      await tester.load();
      await tester.ensureVisible(find.text('Al-Faatiha 2'));
      await tester.load();
      await tester.tap(find.text('Al-Faatiha 2'));
      await tester.load();
      expect(page(tester), 1);
      await tester.leave(6);
    });

    testWidgets('running text keeps the place after a finished page', (
      tester,
    ) async {
      await start(tester, layout: QuranLayout.flowing);
      router.go('/read');
      await tester.load();
      expect((await current()).last, isNull);
      // The stopwatch runs in real time.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 8500)),
      );
      for (var i = 0; i < 8 && (await current()).last == null; i++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
        await tester.load();
      }
      expect((await current()).last, (surah: 1, ayah: 7));
      router.go('/quran');
      await tester.load();
      router.go('/read');
      await tester.load();
      // That page is done, so the next one opens.
      expect(find.text('Al-Baqara'), findsWidgets);
      await tester.tap(find.byTooltip('Go to a page or juz'));
      await tester.load();
      await tester.tap(find.text('30'));
      await tester.load();
      expect(find.text('Your place: Al-Faatiha 7'), findsOneWidget);
      await tester.leave(6);
    });

    testWidgets('several readings each keep their place', (tester) async {
      await start(tester);
      router.go('/quran');
      await tester.load();
      await tester.tap(find.text('My reading'));
      await tester.load();
      await tester.tap(find.text('New reading'));
      await tester.load();
      final fields = find.descendant(
        of: find.byType(BottomSheet).last,
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.first, 'Memorizing');
      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.load();
      await tester.enterText(fields.at(1), 'Al-Mulk');
      await tester.load();
      await tester.tap(find.text('67. Al-Mulk').last);
      await tester.load();
      await tester.ensureVisible(find.text('Save'));
      await tester.load();
      await tester.tap(find.text('Save'));
      await tester.load();
      expect(
        await current(),
        isA<Reading>().having((r) => r.name, 'name', 'Memorizing'),
      );
      expect((await current()).start, (surah: 67, ayah: 1));

      // The new one goes on, on home too.
      await tester.tap(find.text('Memorizing').last);
      await stay(tester);
      expect((await current()).last, (surah: 67, ayah: 1));
      router.go('/');
      await tester.load();
      expect(find.text('Al-Mulk 1 · Memorizing'), findsOneWidget);

      // The first is where it was.
      router.go('/quran');
      await tester.load();
      await tester.tap(find.text('Memorizing'));
      await tester.load();
      await tester.tap(find.text('My reading'));
      await tester.load();
      expect(page(tester), 0);
      expect((await current()).id, 1);

      // Deleting asks first.
      router.go('/quran');
      await tester.load();
      await tester.tap(find.text('My reading'));
      await tester.load();
      await tester.tap(find.byTooltip('Edit reading').last);
      await tester.load();
      await tester.ensureVisible(find.text('Delete reading'));
      await tester.load();
      await tester.tap(find.text('Delete reading'));
      await tester.load();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete reading'));
      await tester.load();
      expect((await app.services.quran.readings()).all, hasLength(1));
      expect(find.text('Memorizing'), findsNothing);
      await tester.leave(6);
    });

    testWidgets('athkar open at the first unfinished one', (tester) async {
      await start(tester);
      router.go('/read-athkar/morning');
      await tester.load();
      final position = find.textContaining(RegExp(r'^\d+ / \d+$'));
      String shown() => tester.widget<Text>(position.first).data!;
      expect(shown(), startsWith('1 / '));
      // Whatever its number of repetitions, until the next one shows.
      for (var i = 0; i < 100 && shown().startsWith('1 / '); i++) {
        await tester.tap(find.byType(CircularProgressIndicator).first);
        await tester.load();
      }
      expect(shown(), startsWith('2 / '));
      router.go('/athkar');
      await tester.load();
      router.go('/read-athkar/morning');
      await tester.load();
      expect(shown(), startsWith('2 / '));
      await tester.tap(find.byTooltip('Start again'));
      await tester.load();
      // Counted ones are asked about first.
      expect(shown(), startsWith('2 / '));
      await tester.tap(find.widgetWithText(FilledButton, 'Start again'));
      await tester.load();
      expect(shown(), startsWith('1 / '));
      // There is nothing left to clear.
      await tester.tap(find.byTooltip('Start again'));
      await tester.load();
      expect(find.byType(FilledButton), findsNothing);
      // What the text looks like is one tap away.
      await tester.tap(find.byTooltip('Text and page'));
      await tester.load();
      expect(find.text('Arabic font'), findsOne);
      await tester.leave(6);
    });

    testWidgets('the month table follows either calendar', (tester) async {
      await start(tester);
      router.go('/month');
      await tester.load();
      expect(find.text('March 2026'), findsOneWidget);
      expect(find.text('Ramadan 1447 – Shawwal 1447'), findsOneWidget);
      expect(find.text('Ramadan 1447'), findsOneWidget);
      expect(find.text('Shawwal 1447'), findsOneWidget);
      await tester.tap(find.text('Hijri'));
      await tester.load();
      expect(find.text('Ramadan 1447'), findsOneWidget);
      expect(find.text('February 2026 – March 2026'), findsOneWidget);
      await tester.tap(find.byTooltip('Next month'));
      await tester.load();
      expect(find.text('Shawwal 1447'), findsOneWidget);
      await tester.tap(find.text('Today'));
      await tester.load();
      // It went on to the row of today.
      await tester.tap(find.byTooltip('Back to top'));
      await tester.load();
      expect(find.text('Ramadan 1447'), findsOneWidget);
      await tester.leave(6);
    });
  });
}

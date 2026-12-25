import 'dart:async';
import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_screen.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/quran/presentation/quran_reader_screen.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_screen.dart';
import 'package:ascend/features/zad/presentation/hifz_session_screen.dart';
import 'package:ascend/features/zad/presentation/memorize_tile.dart';
import 'package:ascend/features/zad/presentation/star_map.dart';
import 'package:ascend/features/zad/presentation/today_card.dart';
import 'package:ascend/features/zad/presentation/zad_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// The Today card and the Zad page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late AssetDatabases assets;
  final today = CivilDate(2026, 3, 10);

  setUpAll(() async {
    await initializeDateFormatting();
    directory = Directory.systemTemp.createTempSync('ascend_zad_page');
    assets = AssetDatabases(directory);
    await assets.open('quran.db');
    await assets.open('athkar.db');
  });
  tearDownAll(() async {
    (await assets.open('quran.db')).close();
    (await assets.open('athkar.db')).close();
    directory.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  TestApp newApp({
    ZadSettings zad = const ZadSettings(),
    int goal = 2,
    int hour = 13,
    int month = 3,
  }) => TestApp(
    now: local('Africa/Algiers', 2026, month, 10, hour),
    settings: AppSettings(
      onboarded: true,
      place: algiers,
      quran: QuranSettings(dailyGoal: goal),
      zad: zad,
    ),
    quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
    athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
  );

  Future<void> open(WidgetTester tester, TestApp app, String path) async {
    tester.view
      ..physicalSize = const Size(400, 860)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
    await settle(tester);
  }

  /// As if the app was closed.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(Navigator).first),
    listen: false,
  );

  Future<void> read(WidgetTester tester, int from, int to) async {
    unawaited(
      container(tester)
          .read(readingProgressProvider.notifier)
          .recordRead((surah: 1, ayah: from), (surah: 1, ayah: to)),
    );
    await settle(tester);
  }

  /// Days on which only the reading goal was kept, as before Zad.
  void seedGoalDays(TestApp app, Iterable<int> ago) {
    for (final days in ago) {
      app.database.execute('INSERT INTO quran_goal_day VALUES (?)', [
        today.addDays(-days).toString(),
      ]);
    }
  }

  List<HifzAyah> verses(int surah, int count, {int step = 3, int due = 0}) => [
    for (var i = 1; i <= count; i++)
      HifzAyah(
        ref: (surah: surah, ayah: i),
        place: surah * 300 + i,
        memory: Memory(
          step: step,
          due: today.addDays(due),
          last: today.addDays(-4),
        ),
      ),
  ];

  testWidgets('old days go on, and the goal still counts once', (tester) async {
    final app = newApp();
    seedGoalDays(app, [1, 2, 3, 10]);
    await open(tester, app, '/quran');
    expect(find.text('Read 2 verses'), findsOne);
    expect(find.text('0 of 2'), findsOne);
    expect(find.text('3 days in a row'), findsOne);
    await read(tester, 1, 1);
    expect(find.text('1 of 2'), findsOne);
    expect(find.text('3 days in a row'), findsOne);
    await read(tester, 2, 2);
    expect(find.text('2 of 2'), findsNothing);
    expect(find.byIcon(Icons.check_circle_outlined), findsOne);
    expect(find.text('4 days in a row'), findsOne);

    await tester.tap(find.text('Done for today'));
    await settle(tester);
    expect(find.text('What you read, learn and say'), findsOne);
    expect(find.text('verses read'), findsOne);
    // Three old days, the one before them, and today.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('5 days'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('4 days in a row'), findsOne);
    await tester.scrollUntilVisible(
      find.textContaining('Zad means provision'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await close(tester);
  });

  testWidgets('a row that ended is not mentioned', (tester) async {
    final app = newApp();
    seedGoalDays(app, [6, 7, 8]);
    await open(tester, app, '/quran');
    expect(find.text('Carry on where you stopped.'), findsOne);
    expect(find.textContaining('in a row'), findsNothing);
    await close(tester);
  });

  testWidgets('reading after midnight belongs to the evening', (tester) async {
    final app = newApp(hour: 2);
    await open(tester, app, '/quran');
    await read(tester, 1, 2);
    final days = await app.services.zad.days();
    expect(days.on(today.addDays(-1)), {ZadStep.read});
    expect(days.on(today), isEmpty);
    expect(find.text('1 day in a row'), findsOne);
    await close(tester);
  });

  testWidgets('steps appear once they are used, and tick themselves off', (
    tester,
  ) async {
    final app = newApp(zad: const ZadSettings(withDhikr: true));
    await app.services.zad.save(verses(67, 5));
    await open(tester, app, '/quran');
    expect(find.text('Read 2 verses'), findsOne);
    expect(find.text('Review 5 verses'), findsOne);
    expect(find.text('One round of dhikr or your athkar'), findsOne);
    expect(find.bySemanticsLabel(RegExp('0 of 3 steps done today')), findsOne);

    final counter = container(tester).listen(tasbeehProvider, (_, _) {});
    await settle(tester);
    final item = tasbeehList.firstWhere((t) => t.narratedTotal != null);
    final tasbeeh = container(tester).read(tasbeehProvider.notifier);
    for (var i = 1; i < item.narratedTotal!; i++) {
      tasbeeh.tap(item);
    }
    await settle(tester);
    expect((await app.services.zad.days()).steps, isEmpty);
    tasbeeh.tap(item);
    await settle(tester);
    counter.close();
    expect(find.bySemanticsLabel(RegExp('1 of 3 steps done today')), findsOne);
    expect(find.text('1 day in a row'), findsOne);
    await read(tester, 1, 2);
    expect(find.bySemanticsLabel(RegExp('2 of 3 steps done today')), findsOne);
    expect(find.text('Today'), findsOne);
    await close(tester);
  });

  testWidgets('the evening athkar are a step, once all are said', (
    tester,
  ) async {
    for (final withDhikr in [false, true]) {
      final app = newApp(zad: ZadSettings(withDhikr: withDhikr));
      await open(tester, app, '/athkar/evening');
      final scope = container(tester);
      final session = scope.read(athkarSessionKeyProvider('evening'));
      final items = scope.read(athkarItemsProvider('evening')).requireValue;
      // All but the last repetition of the last one.
      final progress = scope.read(athkarProgressProvider(session).notifier);
      for (final dhikr in items) {
        final isLast = dhikr == items.last;
        for (var i = 0; i < dhikr.repeat - (isLast ? 1 : 0); i++) {
          progress.count(dhikr);
        }
      }
      await close(tester);
      await open(tester, app, '/athkar/evening');
      expect((await app.services.zad.days()).steps, isEmpty);
      await tester.tap(
        find.bySemanticsLabel(RegExp('Count one repetition')).last,
      );
      await settle(tester);
      expect(
        (await app.services.zad.days()).on(today),
        withDhikr ? {ZadStep.dhikr} : isEmpty,
      );
      await close(tester);
    }
  });

  testWidgets('each star says and shows how well its surah is known', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = newApp();
    await app.services.zad.save([
      ...verses(1, 3, due: 2),
      ...verses(2, 5, due: -60),
      ...verses(4, 176, step: 5, due: 10),
    ]);
    await open(tester, app, '/zad');
    await tester.scrollUntilVisible(
      find.byType(StarLegend),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // It has one of each.
    final legend = tester.widgetList<SurahStar>(
      find.descendant(
        of: find.byType(StarLegend),
        matching: find.byType(SurahStar),
      ),
    );
    expect(legend.map((s) => s.memory), SurahMemory.values);
    await tester.scrollUntilVisible(
      find.bySemanticsLabel(RegExp('^An-Nisaa')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    for (final label in [
      'Al-Faatiha, Learning, 3 of 7 verses',
      'Al-Baqara, Needs review, 5 of 286 verses',
      'Aal-i-Imraan, Not started, 0 of 200 verses',
      'An-Nisaa, Firm, 176 of 176 verses',
    ]) {
      final star = find.bySemanticsLabel(label);
      expect(star, findsOne, reason: label);
      final size = tester.getSize(star);
      expect(size.shortestSide, greaterThanOrEqualTo(48));
    }
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // A known surah opens its page, another one the way to begin it.
    await tester.tap(find.bySemanticsLabel(RegExp('^An-Nisaa')));
    await settle(tester);
    expect(find.textContaining('Stop reviewing'), findsOne);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^Aal-i-Imraan')));
    await settle(tester);
    expect(find.text('Add verses'), findsWidgets);
    await close(tester);
    handle.dispose();
  });

  testWidgets('each row of today opens its own task', (tester) async {
    for (final (row, page) in [
      ('Read 2 verses', find.byType(QuranReaderScreen)),
      ('Review 5 verses', find.byType(HifzScreen)),
      ('One round of dhikr or your athkar', find.byType(TasbeehCounterScreen)),
      ('Today', find.byType(ZadScreen)),
    ]) {
      final app = newApp(zad: const ZadSettings(withDhikr: true));
      await app.services.zad.save(verses(67, 5));
      await open(tester, app, '/quran');
      final target = find.text(row);
      expect(tester.getSize(target).height, greaterThan(0));
      await tester.tap(target);
      await settle(tester);
      expect(page, findsOne, reason: row);
      await close(tester);
    }
  });

  testWidgets('surahs can be shown by name, as they are with large text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, newApp(), '/zad');
      final toggle = find.byTooltip(scale == 1 ? 'Show names' : 'Show stars');
      await tester.scrollUntilVisible(
        toggle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(toggle);
      await settle(tester);
      if (scale == 1) {
        await tester.tap(toggle);
        await settle(tester);
      }
      await tester.scrollUntilVisible(
        find.text('Al-Faatiha'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Not started · 0 of 7 verses'), findsOne);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('Zad can be hidden, and keeps what was done', (tester) async {
    final app = newApp(zad: const ZadSettings(isShown: false));
    seedGoalDays(app, [1, 2]);
    await app.services.zad.save(verses(67, 5));
    await open(tester, app, '/quran');
    expect(find.byType(TodayCard), findsNothing);
    expect(find.text('Memorize'), findsNothing);
    await read(tester, 1, 2);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/section/quran');
    await settle(tester);
    final show = find.text('Show Zad');
    await tester.scrollUntilVisible(
      show,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hidden everywhere. Your progress is kept.'), findsOne);
    expect(find.text('Daily goal'), findsNothing);
    await tester.tap(show);
    await settle(tester);
    expect(find.text('Daily goal'), findsWidgets);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/quran');
    await settle(tester);
    expect(find.text('3 days in a row'), findsOne);
    await close(tester);
  });

  testWidgets('without a goal the way to Zad stays', (tester) async {
    await open(tester, newApp(goal: 0), '/quran');
    expect(find.text('Zad'), findsOne);
    await close(tester);
  });

  /// Everything that was ticked off, as the session leaves it.
  Future<void> finishReviews(WidgetTester tester) async {
    final hifz = container(tester).read(hifzProvider.notifier);
    for (final ayah in container(
      tester,
    ).read(hifzProvider).requireValue.byRef.keys) {
      unawaited(hifz.answer(ayah, Recall.known, seconds: 5));
      await settle(tester);
    }
    unawaited(hifz.finishDay());
    await settle(tester);
  }

  testWidgets('home names what is due, and says when it is done', (
    tester,
  ) async {
    final app = newApp();
    await app.services.zad.save(verses(67, 5));
    await open(tester, app, '/');
    Finder tile(String text) => find.descendant(
      of: find.byType(MemorizeTile),
      matching: find.text(text),
    );
    expect(tile('Al-Mulk 1–5'), findsOne);
    await tester.ensureVisible(find.byType(MemorizeTile));
    await settle(tester);
    await tester.tap(find.byType(MemorizeTile));
    await settle(tester);
    expect(find.byType(HifzSessionScreen), findsOne);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await finishReviews(tester);
    expect(tile('Al-Mulk 1–5'), findsNothing);
    expect(tile('Done today'), findsOne);
    await close(tester);
  });

  testWidgets('without verses home leads to choosing some, unless off', (
    tester,
  ) async {
    for (final (zad, count) in const [
      (ZadSettings(), 0),
      (ZadSettings(isOnHome: false), 5),
      (ZadSettings(isShown: false), 5),
    ]) {
      final app = newApp(zad: zad);
      await app.services.zad.save(verses(67, count));
      await open(tester, app, '/');
      expect(find.byType(ContinueReadingButton), findsOne);
      final tile = find.byType(MemorizeTile);
      expect(tile, count == 0 ? findsOne : findsNothing);
      if (count == 0) {
        expect(find.text('Start'), findsOne);
        await tester.ensureVisible(tile);
        await settle(tester);
        await tester.tap(tile);
        await settle(tester);
        expect(find.byType(HifzScreen), findsOne);
      }
      await close(tester);
    }
  });

  testWidgets('a finished day takes its reminder along', (tester) async {
    final app = newApp(
      zad: const ZadSettings(reminder: PrayerAnchor(Prayer.isha)),
    );
    await app.services.zad.save(verses(67, 2));
    await open(tester, app, '/');
    bool isPlanned() =>
        app.scheduler.plans.last.reminders.any((r) => r.id == '$today|hifz');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(isPlanned(), isTrue);
    await finishReviews(tester);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(isPlanned(), isFalse);
    expect(app.scheduler.plans.last.reminders, isNotEmpty);
    await close(tester);
  });

  testWidgets('a challenge shows what it rests on, and starts', (tester) async {
    final app = newApp();
    await open(tester, app, '/zad');
    final card = find.text('Challenge');
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(card);
    await settle(tester);
    await tester.tap(card);
    await settle(tester);
    // 10 March 2026 is in Ramadan, so it is offered.
    expect(find.text('The Quran in Ramadan'), findsOne);
    await tester.tap(find.text('Ten verses of al-Kahf'));
    await settle(tester);
    expect(find.text('Narrated'), findsOne);
    expect(find.text('Muslim 809'), findsOne);
    expect(find.text('10 days'), findsOne);
    await tester.tap(find.text('Start'));
    await settle(tester);
    expect(find.text('0 of 10'), findsOne);
    final run = (await app.services.zad.challenge())!;
    expect((run.challenge, run.days, run.first), (Challenge.kahf, 10, today));
    expect((await app.services.zad.hifz()).bySurah[18], hasLength(10));
    await tester.tap(find.text('Stop challenge'));
    await settle(tester);
    expect(await app.services.zad.challenge(), isNull);
    // The verses stay.
    expect((await app.services.zad.hifz()).bySurah[18], hasLength(10));
    await close(tester);
  });

  testWidgets('a shared link opens its challenge, or says it is unknown', (
    tester,
  ) async {
    // Weeks after Ramadan.
    final app = newApp(month: 6);
    await open(tester, app, '/zad/challenge/ramadan');
    expect(find.text('The Quran in Ramadan'), findsOne);
    expect(find.text('Your own goal'), findsOne);
    expect(find.text('It can be started in Ramadan.'), findsOne);
    expect(await app.services.zad.challenge(), isNull);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/zad/challenge/later');
    await settle(tester);
    expect(find.textContaining('not in your Ascend'), findsOne);
    await close(tester);
  });

  testWidgets('milestones are written down with their day', (tester) async {
    final app = newApp();
    await open(tester, app, '/zad/milestones');
    expect(find.text('The first one comes with your first surah.'), findsOne);
    await close(tester);
    final other = newApp();
    await other.services.zad.save(verses(112, 4, step: 4, due: 7));
    await open(tester, other, '/zad/milestones');
    expect(find.text('First surah by heart'), findsOne);
    expect(find.byIcon(Icons.share_outlined), findsOne);
    expect(await other.services.zad.milestones(), {'surahs:1': today});
    await close(tester);
  });

  testWidgets('a pause asks for nothing and keeps the days', (tester) async {
    final app = newApp();
    seedGoalDays(app, [1, 2, 3]);
    await app.services.zad.save(verses(67, 5));
    await open(tester, app, '/zad');
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    final pause = find.text('Pause');
    await tester.scrollUntilVisible(
      pause,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(pause);
    await settle(tester);
    await tester.tap(pause);
    await settle(tester);
    expect(find.text('al-Bukhari 2996'), findsOne);
    await tester.tap(find.text('Until I continue'));
    await settle(tester);
    expect((await app.services.zad.days()).isPaused(today), isTrue);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Paused. Your days stay as they are.'), findsOne);

    void go(String path) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
    go('/');
    await settle(tester);
    expect(find.text('Review Al-Mulk 1–5'), findsNothing);
    go('/zad/hifz');
    await settle(tester);
    expect(find.text('Start'), findsNothing);
    go('/quran');
    await settle(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.text('Review 5 verses'), findsOne);
    expect(find.text('3 days in a row'), findsOne);
    await close(tester);
  });

  testWidgets('the first day after a pause says how it starts', (tester) async {
    final app = newApp();
    await app.services.zad.save(verses(67, 5));
    await app.services.zad.pause(
      ZadPause(first: today.addDays(-9), last: today.addDays(-1)),
    );
    await open(tester, app, '/zad/hifz');
    expect(find.text('Welcome back. Today starts with 5 verses.'), findsOne);
    await close(tester);
  });

  testWidgets('a reminder is offered with the first verses only', (
    tester,
  ) async {
    final app = newApp();
    await open(tester, app, '/zad/hifz');
    await tester.tap(find.text('Choose what to learn'));
    await settle(tester);
    final remind = find.text('Remind me');
    expect(remind, findsOne);
    expect(find.text('Off'), findsOne);
    await tester.ensureVisible(remind);
    await settle(tester);
    await tester.tap(remind);
    await settle(tester);
    await tester.tap(find.text('After a prayer'));
    await settle(tester);
    expect(app.store.value.zad.reminder, const PrayerAnchor(Prayer.isha));
    await close(tester);

    final later = newApp();
    await later.services.zad.save(verses(67, 5));
    await open(tester, later, '/zad/hifz');
    await tester.ensureVisible(find.text('Add verses'));
    await tester.tap(find.text('Add verses'));
    await settle(tester);
    expect(find.text('Remind me'), findsNothing);
    await close(tester);
  });
}

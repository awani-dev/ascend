import 'dart:async';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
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

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// The Today card and the Zad page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();
  final today = CivilDate(2026, 3, 10);

  setUpAll(initializeDateFormatting);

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
    await tester.load();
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
    await tester.open(app, '/quran');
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
    await tester.load();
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
    await tester.leave(10);
  });

  testWidgets('a row that ended is not mentioned', (tester) async {
    final app = newApp();
    seedGoalDays(app, [6, 7, 8]);
    await tester.open(app, '/quran');
    expect(find.text('Carry on where you stopped.'), findsOne);
    expect(find.textContaining('in a row'), findsNothing);
    await tester.leave(10);
  });

  testWidgets('reading after midnight belongs to the evening', (tester) async {
    final app = newApp(hour: 2);
    await tester.open(app, '/quran');
    await read(tester, 1, 2);
    final days = await app.services.zad.days();
    expect(days.on(today.addDays(-1)), {ZadStep.read});
    expect(days.on(today), isEmpty);
    expect(find.text('1 day in a row'), findsOne);
    await tester.leave(10);
  });

  testWidgets('steps appear once they are used, and tick themselves off', (
    tester,
  ) async {
    final app = newApp(zad: const ZadSettings(withDhikr: true));
    await app.services.zad.save(verses(67, 5));
    await tester.open(app, '/quran');
    expect(find.text('Read 2 verses'), findsOne);
    expect(find.text('Review 5 verses'), findsOne);
    expect(find.text('One round of dhikr or your athkar'), findsOne);
    expect(find.bySemanticsLabel(RegExp('0 of 3 steps done today')), findsOne);

    final counter = container(tester).listen(tasbeehProvider, (_, _) {});
    await tester.load();
    final item = tasbeehList.firstWhere((t) => t.narratedTotal != null);
    final tasbeeh = container(tester).read(tasbeehProvider.notifier);
    for (var i = 1; i < item.narratedTotal!; i++) {
      tasbeeh.tap(item);
    }
    await tester.load();
    expect((await app.services.zad.days()).steps, isEmpty);
    tasbeeh.tap(item);
    await tester.load();
    counter.close();
    expect(find.bySemanticsLabel(RegExp('1 of 3 steps done today')), findsOne);
    expect(find.text('1 day in a row'), findsOne);
    await read(tester, 1, 2);
    expect(find.bySemanticsLabel(RegExp('2 of 3 steps done today')), findsOne);
    expect(find.text('Today'), findsOne);
    await tester.leave(10);
  });

  testWidgets('athkar that have a time are a step, once all are said', (
    tester,
  ) async {
    for (final (id, withDhikr) in [
      ('evening', false),
      ('evening', true),
      (AthkarCategory.afterPrayerId, true),
    ]) {
      final app = newApp(zad: ZadSettings(withDhikr: withDhikr));
      await tester.open(app, '/athkar/$id');
      final scope = container(tester);
      final session = scope.read(athkarSessionKeyProvider(id));
      final items = scope.read(athkarItemsProvider(id)).requireValue;
      // All but the last repetition of the last one.
      final progress = scope.read(athkarProgressProvider(session).notifier);
      for (final dhikr in items) {
        final isLast = dhikr == items.last;
        for (var i = 0; i < dhikr.repeat - (isLast ? 1 : 0); i++) {
          progress.count(dhikr);
        }
      }
      await tester.leave(10);
      await tester.open(app, '/athkar/$id');
      expect((await app.services.zad.days()).steps, isEmpty);
      await tester.tap(
        find.bySemanticsLabel(RegExp('Count one repetition')).last,
      );
      await tester.load();
      expect(
        (await app.services.zad.days()).on(today),
        withDhikr ? {ZadStep.dhikr} : isEmpty,
      );
      await tester.leave(10);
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
    await tester.open(app, '/zad');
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
    await tester.load();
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
    await tester.load();
    expect(find.textContaining('Stop reviewing'), findsOne);
    await tester.binding.handlePopRoute();
    await tester.load();
    await tester.tap(find.bySemanticsLabel(RegExp('^Aal-i-Imraan')));
    await tester.load();
    expect(find.text('Add verses'), findsWidgets);
    await tester.leave(10);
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
      await tester.open(app, '/quran');
      final target = find.text(row);
      expect(tester.getSize(target).height, greaterThan(0));
      await tester.tap(target);
      await tester.load();
      expect(page, findsOne, reason: row);
      await tester.leave(10);
    }
  });

  testWidgets('surahs can be shown by name, as they are with large text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.open(newApp(), '/zad', textScale: scale);
      final toggle = find.byTooltip(scale == 1 ? 'Show names' : 'Show stars');
      await tester.scrollUntilVisible(
        toggle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(toggle);
      await tester.load();
      if (scale == 1) {
        await tester.tap(toggle);
        await tester.load();
      }
      await tester.scrollUntilVisible(
        find.text('Al-Faatiha'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Not started · 0 of 7 verses'), findsOne);
      expect(tester.takeException(), isNull);
      await tester.leave(10);
    }
  });

  testWidgets('Zad can be hidden, and keeps what was done', (tester) async {
    final app = newApp(zad: const ZadSettings(isShown: false));
    seedGoalDays(app, [1, 2]);
    await app.services.zad.save(verses(67, 5));
    // High enough for all that comes and goes with the switch.
    await tester.open(app, '/quran', size: const Size(412, 1200));
    expect(find.byType(TodayCard), findsNothing);
    expect(find.text('Memorize'), findsNothing);
    await read(tester, 1, 2);
    await tester.go('/section/quran');
    final show = find.text('Show Zad');
    await tester.scrollUntilVisible(
      show,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Hidden everywhere. Your progress is kept.'), findsOne);
    expect(find.text('Daily goal'), findsNothing);
    await tester.tap(show);
    await tester.load();
    expect(find.text('Daily goal'), findsWidgets);
    await tester.go('/quran');
    expect(find.text('3 days in a row'), findsOne);
    await tester.leave(10);
  });

  testWidgets('without a goal the way to Zad stays', (tester) async {
    await tester.open(newApp(goal: 0), '/quran');
    expect(find.text('Zad'), findsOne);
    await tester.leave(10);
  });

  /// Everything that was ticked off, as the session leaves it.
  Future<void> finishReviews(WidgetTester tester) async {
    final hifz = container(tester).read(hifzProvider.notifier);
    for (final ayah in container(
      tester,
    ).read(hifzProvider).requireValue.byRef.keys) {
      unawaited(hifz.answer(ayah, Recall.known, seconds: 5));
      await tester.load();
    }
    unawaited(hifz.finishDay());
    await tester.load();
  }

  testWidgets('home names what is due, and says when it is done', (
    tester,
  ) async {
    final app = newApp();
    await app.services.zad.save(verses(67, 5));
    await tester.open(app, '/');
    Finder tile(String text) => find.descendant(
      of: find.byType(MemorizeTile),
      matching: find.text(text),
    );
    expect(tile('Al-Mulk 1–5'), findsOne);
    await tester.ensureVisible(find.byType(MemorizeTile));
    await tester.load();
    await tester.tap(find.byType(MemorizeTile));
    await tester.load();
    expect(find.byType(HifzSessionScreen), findsOne);
    await tester.binding.handlePopRoute();
    await tester.load();
    await finishReviews(tester);
    expect(tile('Al-Mulk 1–5'), findsNothing);
    expect(tile('Done today'), findsOne);
    await tester.leave(10);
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
      await tester.open(app, '/');
      expect(find.byType(ContinueReadingButton), findsOne);
      final tile = find.byType(MemorizeTile);
      expect(tile, count == 0 ? findsOne : findsNothing);
      if (count == 0) {
        expect(find.text('Start'), findsOne);
        await tester.ensureVisible(tile);
        await tester.load();
        await tester.tap(tile);
        await tester.load();
        expect(find.byType(HifzScreen), findsOne);
      }
      await tester.leave(10);
    }
  });

  testWidgets('a finished day takes its reminder along', (tester) async {
    final app = newApp(
      zad: const ZadSettings(reminder: PrayerAnchor(Prayer.isha)),
    );
    await app.services.zad.save(verses(67, 2));
    await tester.open(app, '/');
    bool isPlanned() =>
        app.scheduler.plans.last.reminders.any((r) => r.id == '$today|hifz');
    await tester.pump(const Duration(seconds: 1));
    await tester.load();
    expect(isPlanned(), isTrue);
    await finishReviews(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.load();
    expect(isPlanned(), isFalse);
    expect(app.scheduler.plans.last.reminders, isNotEmpty);
    await tester.leave(10);
  });

  testWidgets('a challenge shows what it rests on, and starts', (tester) async {
    final app = newApp();
    await tester.open(app, '/zad');
    final card = find.text('Challenge');
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(card);
    await tester.load();
    await tester.tap(card);
    await tester.load();
    // 10 March 2026 is in Ramadan, so it is offered.
    expect(find.text('The Quran in Ramadan'), findsOne);
    await tester.tap(find.text('Ten verses of al-Kahf'));
    await tester.load();
    expect(find.text('Narrated'), findsOne);
    expect(find.text('Muslim 809'), findsOne);
    expect(find.text('10 days'), findsOne);
    await tester.tap(find.text('Start'));
    await tester.load();
    expect(find.text('0 of 10'), findsOne);
    final run = (await app.services.zad.challenge())!;
    expect((run.challenge, run.days, run.first), (Challenge.kahf, 10, today));
    expect((await app.services.zad.hifz()).bySurah[18], hasLength(10));
    await tester.tap(find.text('Stop challenge'));
    await tester.load();
    expect(await app.services.zad.challenge(), isNull);
    // The verses stay.
    expect((await app.services.zad.hifz()).bySurah[18], hasLength(10));
    await tester.leave(10);
  });

  testWidgets('a shared link opens its challenge, or says it is unknown', (
    tester,
  ) async {
    // Weeks after Ramadan.
    final app = newApp(month: 6);
    await tester.open(app, '/zad/challenge/ramadan');
    expect(find.text('The Quran in Ramadan'), findsOne);
    expect(find.text('Your own goal'), findsOne);
    expect(find.text('It can be started in Ramadan.'), findsOne);
    expect(await app.services.zad.challenge(), isNull);
    await tester.go('/zad/challenge/later');
    expect(find.textContaining('not in your Ascend'), findsOne);
    await tester.leave(10);
  });

  testWidgets('milestones are written down with their day', (tester) async {
    final app = newApp();
    await tester.open(app, '/zad/milestones');
    expect(find.text('The first one comes with your first surah.'), findsOne);
    await tester.leave(10);
    final other = newApp();
    await other.services.zad.save(verses(112, 4, step: 4, due: 7));
    await tester.open(other, '/zad/milestones');
    expect(find.text('First surah by heart'), findsOne);
    expect(find.byIcon(Icons.share_outlined), findsOne);
    expect(await other.services.zad.milestones(), {'surahs:1': today});
    await tester.leave(10);
  });

  testWidgets('a pause asks for nothing and keeps the days', (tester) async {
    final app = newApp();
    seedGoalDays(app, [1, 2, 3]);
    await app.services.zad.save(verses(67, 5));
    await tester.open(app, '/zad');
    await tester.tap(find.byTooltip('Settings'));
    await tester.load();
    final pause = find.text('Pause');
    await tester.scrollUntilVisible(
      pause,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(pause);
    await tester.load();
    await tester.tap(pause);
    await tester.load();
    expect(find.text('al-Bukhari 2996'), findsOne);
    await tester.tap(find.text('Until I continue'));
    await tester.load();
    expect((await app.services.zad.days()).isPaused(today), isTrue);
    await tester.binding.handlePopRoute();
    await tester.load();
    expect(find.text('Paused. Your days stay as they are.'), findsOne);

    void go(String path) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
    go('/');
    await tester.load();
    expect(find.text('Review Al-Mulk 1–5'), findsNothing);
    go('/zad/hifz');
    await tester.load();
    expect(find.text('Start'), findsNothing);
    go('/quran');
    await tester.load();
    await tester.tap(find.text('Continue'));
    await tester.load();
    expect(find.text('Review 5 verses'), findsOne);
    expect(find.text('3 days in a row'), findsOne);
    await tester.leave(10);
  });

  testWidgets('the first day after a pause says how it starts', (tester) async {
    final app = newApp();
    await app.services.zad.save(verses(67, 5));
    await app.services.zad.pause(
      ZadPause(first: today.addDays(-9), last: today.addDays(-1)),
    );
    await tester.open(app, '/zad/hifz');
    expect(find.text('Welcome back. Today starts with 5 verses.'), findsOne);
    await tester.leave(10);
  });

  testWidgets('a reminder is offered with the first verses only', (
    tester,
  ) async {
    final app = newApp();
    await tester.open(app, '/zad/hifz');
    await tester.tap(find.text('Choose what to learn'));
    await tester.load();
    final remind = find.text('Remind me');
    expect(remind, findsOne);
    expect(find.text('Off'), findsOne);
    await tester.ensureVisible(remind);
    await tester.load();
    await tester.tap(remind);
    await tester.load();
    await tester.tap(find.text('After a prayer'));
    await tester.load();
    expect(app.store.value.zad.reminder, const PrayerAnchor(Prayer.isha));
    await tester.leave(10);

    final later = newApp();
    await later.services.zad.save(verses(67, 5));
    await tester.open(later, '/zad/hifz');
    await tester.ensureVisible(find.text('Add verses'));
    await tester.tap(find.text('Add verses'));
    await tester.load();
    expect(find.text('Remind me'), findsNothing);
    await tester.leave(10);
  });
}

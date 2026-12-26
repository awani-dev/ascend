import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/covered_ayahs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// Memorizing, with the Quran the app ships.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();
  final today = CivilDate(2026, 3, 10);

  setUpAll(initializeDateFormatting);

  TestApp newApp() => TestApp(
    now: local('Africa/Algiers', 2026, 3, 10, 13),
    quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
  );

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(target);
    await tester.load();
  }

  Memory memory(int step, {int due = 0}) =>
      Memory(step: step, due: today.addDays(due), last: today.addDays(-4));

  List<HifzAyah> mulk(int count, Memory? Function(int) memory) => [
    for (var i = 1; i <= count; i++)
      HifzAyah(ref: (surah: 67, ayah: i), place: i, memory: memory(i)),
  ];

  testWidgets('Al-Ikhlas is learned today and comes back tomorrow', (
    tester,
  ) async {
    final app = newApp();
    await tester.open(app, '/quran');
    await tap(tester, 'Memorize');
    expect(find.text('at-Tirmidhi 2914'), findsOne);
    await tap(tester, 'Choose what to learn');
    expect(find.textContaining('4 verses'), findsOne);
    await tap(tester, 'Add verses');
    expect(find.text('Learn 4 new verses'), findsOne);
    await tap(tester, 'Start');

    // Four words: read, every other word, the first word, by heart.
    expect(find.text('Verse 1 of 4'), findsOne);
    await tap(tester, 'Next');
    for (final hint in [
      'Every other word is covered. Say the whole verse.',
      'Only the first word shows.',
      'Now from memory.',
    ]) {
      expect(find.text(hint), findsOne);
      await tap(tester, 'Show the verse');
      await tap(tester, 'Next');
    }
    // The second verse has two words, and is joined to the first.
    expect(find.text('Verse 2 of 4'), findsOne);
    await tap(tester, 'Next');
    expect(find.text('Only the first word shows.'), findsOne);
    await tap(tester, 'Skip');
    await tap(tester, 'Skip');
    expect(find.text('Now together with the verse before it.'), findsOne);
    expect(
      tester.widget<CoveredAyahs>(find.byType(CoveredAyahs)).ayahs,
      hasLength(2),
    );
    await tap(tester, 'Skip');
    for (var i = 0; i < 12; i++) {
      if (find.text('Done for today').evaluate().isNotEmpty) break;
      await tap(tester, find.text('Skip').evaluate().isEmpty ? 'Next' : 'Skip');
    }
    expect(find.text('Done for today'), findsOne);
    expect(find.text('4 verses learned'), findsOne);
    expect(find.textContaining(', tomorrow'), findsOne);
    await tap(tester, 'Close');
    expect(find.text('4 verses are due tomorrow.'), findsOne);
    final days = await app.services.zad.days();
    expect(days.steps.keys, [today]);
    await tester.leave(10);

    app.clock.now = app.clock.now.add(const Duration(days: 1));
    await tester.open(app, '/quran');
    expect(find.text('Review 4 verses'), findsOne);
    await tester.open(app, '/zad/hifz');
    expect(find.textContaining('4 of 4 verses'), findsOne);
    await tester.open(app, '/zad/session');
    expect(find.text('Say the verse, then uncover it.'), findsOne);
    await tap(tester, 'Show the verse');
    await tap(tester, 'Knew it');
    final hifz = await app.services.zad.hifz();
    expect(hifz.byRef[(surah: 112, ayah: 1)]!.memory!.due, today.addDays(3));
    expect(find.text('Verse 2 of 4'), findsOne);
    await tester.leave(10);
  });

  testWidgets('verses known before are spread over the month', (tester) async {
    final app = newApp();
    await tester.open(app, '/zad/hifz');
    await tap(tester, 'Choose what to learn');
    await tap(tester, 'Juz');
    await tap(tester, 'I already know these');
    expect(find.text('Juz 30 · 564 verses'), findsOne);
    await tap(tester, 'Add verses');
    final hifz = await app.services.zad.hifz();
    expect(hifz.learnedCount, 564);
    expect(hifz.bySurah.keys, [for (var i = 78; i <= 114; i++) i]);
    final due = [for (final a in hifz.byRef.values) a.memory!.due];
    expect(due.every((day) => day.compareTo(today) > 0), isTrue);
    expect(find.textContaining('Nothing is due today'), findsOne);
    await tester.leave(10);
  });

  testWidgets('each answer decides when the verse comes back', (tester) async {
    final app = newApp();
    await app.services.zad.save(mulk(3, (_) => memory(2)));
    final readingBefore = (await app.services.quran.readings()).current.last;
    await tester.open(app, '/zad/session');
    // Two words needed help, so that answer is suggested.
    await tap(tester, 'Show the next word');
    await tester.tap(find.byType(CoveredAyahs));
    await tester.load();
    await tap(tester, 'Show the verse');
    expect(find.text('Comes back tomorrow'), findsOne);
    expect(find.text('Comes back in 7 days'), findsOne);
    app.clock.now = app.clock.now.add(const Duration(seconds: 25));
    await tap(tester, 'Needed help');
    await tap(tester, 'Show the verse');
    await tap(tester, 'Hesitated');
    await tap(tester, 'Show the verse');
    await tap(tester, 'Knew it');
    final hifz = await app.services.zad.hifz();
    int days(int ayah) => hifz.byRef[(surah: 67, ayah: ayah)]!.memory!.due
        .differenceInDays(today);
    expect([days(1), days(2), days(3)], [1, 2, 7]);
    expect(hifz.byRef[(surah: 67, ayah: 1)]!.slips, {0: 1, 1: 1});
    expect(hifz.byRef[(surah: 67, ayah: 3)]!.slips, isEmpty);
    final answers = await app.services.zad.answers();
    expect(answers.map((a) => a.seconds).toSet(), {0, 25});
    expect(find.text('3 verses reviewed'), findsOne);
    // None of this moves the place where the user reads.
    final reading = (await app.services.quran.readings()).current;
    expect(reading.last, readingBefore);
    await tester.leave(10);
  });

  testWidgets('the time in the background does not count', (tester) async {
    final app = newApp();
    await app.services.zad.save(mulk(1, (_) => memory(2)));
    await tester.open(app, '/zad/session');
    void wait(int seconds) =>
        app.clock.now = app.clock.now.add(Duration(seconds: seconds));
    wait(10);
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    wait(300);
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.load();
    wait(5);
    await tap(tester, 'Show the verse');
    await tap(tester, 'Knew it');
    expect((await app.services.zad.answers()).single.seconds, 15);
    await tester.leave(10);
  });

  testWidgets('leaving early keeps the answers', (tester) async {
    final app = newApp();
    await app.services.zad.save(mulk(3, (_) => memory(2)));
    await tester.open(app, '/zad/hifz');
    await tap(tester, 'Start');
    await tap(tester, 'Show the verse');
    await tap(tester, 'Knew it');
    await tester.tap(find.byTooltip('Close'));
    await tester.load();
    expect(find.text('Your answers so far are saved.'), findsOne);
    expect(find.text('Review 2 verses'), findsOne);
    expect(await app.services.zad.answers(), hasLength(1));
    expect((await app.services.zad.days()).steps, isEmpty);
    await tester.leave(10);
  });

  testWidgets('a screen reader does not say what is covered', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = newApp();
    await app.services.zad.save([
      HifzAyah(ref: (surah: 112, ayah: 1), place: 0, memory: memory(2)),
    ]);
    await tester.open(app, '/zad/session');
    String said() => tester
        .getSemantics(
          find
              .descendant(
                of: find.byType(CoveredAyahs),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .label;
    expect(said(), 'Verse 1, covered');
    await tap(tester, 'Show the next word');
    expect(said(), endsWith('Covered word.'));
    expect('Covered word'.allMatches(said()), hasLength(1));
    expect(said().split(' '), hasLength(3));
    await tap(tester, 'Show the verse');
    expect(said(), isNot(contains('Covered')));
    expect(said().split(' '), hasLength(4));
    semantics.dispose();
    await tester.leave(10);
  });

  testWidgets('a surah can be stopped, and that can be undone', (tester) async {
    final app = newApp();
    await app.services.zad.save(mulk(30, (_) => memory(5, due: 3)));
    await tester.open(app, '/zad/hifz');
    expect(find.text('Firm · 30 of 30 verses'), findsOne);
    await tap(tester, 'Al-Mulk');
    await tap(tester, 'Stop reviewing: Al-Mulk');
    expect(
      find.text('Stop reviewing Al-Mulk? Its progress is deleted.'),
      findsOne,
    );
    await tap(tester, 'Stop reviewing');
    expect((await app.services.zad.hifz()).byRef, isEmpty);
    await tap(tester, 'Undo');
    final hifz = await app.services.zad.hifz();
    expect(hifz.learnedCount, 30);
    expect(hifz.byRef.values.first.memory!.due, today.addDays(3));
    await tester.leave(10);
  });

  testWidgets('memorizing starts from the verse on screen', (tester) async {
    final app = newApp();
    await tester.open(app, '/read/67/3');
    await tester.tap(find.byTooltip('Memorize from here'));
    await tester.load();
    expect(find.text('Al-Mulk 3–7 · 5 verses'), findsOne);
    await tap(tester, 'Add verses');
    final hifz = await app.services.zad.hifz();
    expect(hifz.byRef.keys.map((ref) => ref.ayah), [3, 4, 5, 6, 7]);
    await tester.leave(10);
  });
}

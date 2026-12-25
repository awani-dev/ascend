import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:flutter_test/flutter_test.dart';

Surah _surah(int number, int ayahs) => Surah(
  number: number,
  nameArabic: '$number',
  nameLatin: '$number',
  meaning: '',
  ayahCount: ayahs,
  isMeccan: true,
);

void main() {
  final day = CivilDate(2026, 3, 10);
  final surahs = [_surah(1, 3), _surah(2, 2)];
  AyahRef at(int surah, int ayah) => (surah: surah, ayah: ayah);

  test('the goal is reached once a day, and repeats do not count', () {
    var (now, events) = ReadingProgress(
      goalDays: {day.addDays(-1), day.addDays(-2), day.addDays(-4)},
    ).after([at(1, 1)], day: day, goal: 2, surahs: surahs);
    expect(events, isEmpty);
    (now, events) = now.after([at(1, 1)], day: day, goal: 2, surahs: surahs);
    expect(events, isEmpty);
    (now, events) = now.after([at(1, 2)], day: day, goal: 2, surahs: surahs);
    expect(events.single, isA<GoalReached>());
    expect(now.goalDays, contains(day));
    (now, events) = now.after([at(2, 1)], day: day, goal: 2, surahs: surahs);
    expect(events, isEmpty);
  });

  test('without a goal nothing is reached', () {
    final (now, events) = ReadingProgress().after(
      [at(1, 1)],
      day: day,
      goal: 0,
      surahs: surahs,
    );
    expect(events, isEmpty);
    expect(now.goalDays, isEmpty);
  });

  test('finishing a surah, then the whole Quran, begins a new round', () {
    var (now, events) = ReadingProgress().after(
      [at(1, 1), at(1, 2), at(1, 3)],
      day: day,
      goal: 0,
      surahs: surahs,
    );
    expect((events.single as SurahFinished).surah, 1);
    expect(now.readIn(1), 3);
    (now, events) = now.after(
      [at(2, 1), at(2, 2)],
      day: day,
      goal: 0,
      surahs: surahs,
    );
    expect(events.single, isA<QuranFinished>());
    expect(now.round, 2);
    expect(now.read, isEmpty);
    expect(now.today, hasLength(5));
  });

  test('flicking past a verse is too quick to count', () {
    expect(timeToRead('Ø§Ù„Ù…').inMilliseconds, 1200);
    expect(timeToRead('Ø§' * 1000).inSeconds, 8);
  });

  test('progress is kept per round and per day', () async {
    final db = openInMemoryUserDatabase();
    addTearDown(db.close);
    final quran = SqliteQuranRepository(
      AssetDatabases(Directory.systemTemp),
      db,
    );
    const reading = Reading(id: 1);
    expect((await quran.progress(day, reading)).round, 1);
    await quran.saveRead(
      reading.copyWith(last: at(1, 2)),
      [at(1, 1), at(1, 2)],
      day: day,
      round: 1,
      reachedGoal: true,
    );
    final tomorrow = await quran.progress(day.addDays(1), reading);
    expect(tomorrow.today, isEmpty);
    expect(tomorrow.read, {at(1, 1), at(1, 2)});
    expect(tomorrow.goalDays, {day});
    final after = reading.copyWith(last: at(1, 3), round: 2);
    await quran.saveRead(
      after,
      [at(1, 3)],
      day: day,
      round: 1,
      reachedGoal: false,
    );
    final next = await quran.progress(day, after);
    expect(next.round, 2);
    expect(next.read, isEmpty);
    expect(next.today, hasLength(3));
    expect(await quran.versesRead(), 3);
    // The same verse on another day adds nothing, a new round does.
    for (final round in [1, 2]) {
      await quran.saveRead(
        after,
        [at(1, 3)],
        day: day.addDays(1),
        round: round,
        reachedGoal: false,
      );
    }
    expect(await quran.versesRead(), 4);
  });
}

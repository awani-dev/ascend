import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

Surah _surah(int number, int ayahs) => Surah(
  number: number,
  nameArabic: '$number',
  nameLatin: '$number',
  meaning: '',
  ayahCount: ayahs,
  isMeccan: true,
);

void main() {
  final order = AyahOrder([_surah(1, 7), _surah(2, 20), _surah(3, 5)]);

  test('verses keep their order across surahs', () {
    expect(order.total, 32);
    for (var i = 0; i < order.total; i++) {
      expect(order.indexOf(order.ayahAt(i)), i);
    }
    expect(order.ayahAt(7), (surah: 2, ayah: 1));
  });

  group('a reading', () {
    const fresh = Reading(id: 1);
    const at7 = Reading(id: 1, last: (surah: 1, ayah: 7));

    test('goes on verse by verse, into the next surah', () {
      expect(
        order.newAyahsIn(fresh, (surah: 1, ayah: 1), (surah: 1, ayah: 1)),
        [(surah: 1, ayah: 1)],
      );
      expect(order.newAyahsIn(at7, (surah: 2, ayah: 1), (surah: 2, ayah: 1)), [
        (surah: 2, ayah: 1),
      ]);
    });

    test('ignores verses elsewhere and those already read', () {
      for (final at in [
        (surah: 2, ayah: 10),
        (surah: 3, ayah: 1),
        (surah: 1, ayah: 7),
        (surah: 1, ayah: 2),
      ]) {
        expect(order.newAyahsIn(at7, at, at), isEmpty, reason: '$at');
      }
    });

    test('forgives three verses turned too quickly, and no more', () {
      const near = (surah: 2, ayah: 4);
      const far = (surah: 2, ayah: 5);
      expect(order.newAyahsIn(at7, near, near), hasLength(4));
      expect(order.newAyahsIn(at7, far, far), isEmpty);
      expect(order.isAway(at7, near, near), isFalse);
      expect(order.isAway(at7, far, far), isTrue);
    });

    test('counts only the new part of a page', () {
      const middle = Reading(id: 1, last: (surah: 2, ayah: 3));
      expect(
        order.newAyahsIn(middle, (surah: 2, ayah: 1), (surah: 2, ayah: 5)),
        [(surah: 2, ayah: 4), (surah: 2, ayah: 5)],
      );
    });

    test('begins again after the end', () {
      const end = Reading(id: 1, last: (surah: 3, ayah: 5));
      expect(order.next(end), (surah: 1, ayah: 1));
      expect(
        order.isAway(end, (surah: 3, ayah: 5), (surah: 3, ayah: 5)),
        isFalse,
      );
      expect(
        order.isAway(end, (surah: 1, ayah: 1), (surah: 1, ayah: 1)),
        isFalse,
      );
      expect(order.newAyahsIn(end, (surah: 1, ayah: 1), (surah: 1, ayah: 1)), [
        (surah: 1, ayah: 1),
      ]);
    });
  });

  group('storage', () {
    final day = CivilDate(2026, 12, 23);
    late Directory directory;
    setUp(() => directory = Directory.systemTemp.createTempSync('readings'));
    tearDown(() => directory.deleteSync(recursive: true));
    SqliteQuranRepository quran(Database db) =>
        SqliteQuranRepository(AssetDatabases(directory), db);

    test('what was read before becomes the first reading', () async {
      final path = p.join(directory.path, 'user.db');
      sqlite3.open(path)
        ..execute('''
          CREATE TABLE alarm(id TEXT PRIMARY KEY, json TEXT);
          CREATE TABLE value(key TEXT PRIMARY KEY, text TEXT);
          CREATE TABLE quran_read(round INTEGER, day TEXT, surah INTEGER,
            ayah INTEGER, PRIMARY KEY (round, surah, ayah, day));
          CREATE INDEX quran_read_day ON quran_read(day);
          CREATE TABLE quran_goal_day(day TEXT PRIMARY KEY);
          INSERT INTO value VALUES ('quran.lastRead', '18:32');
          INSERT INTO value VALUES ('quran.round', '2');
          INSERT INTO value VALUES ('other', '1');
          INSERT INTO quran_read VALUES (1, '2026-12-22', 18, 30);
          INSERT INTO quran_read VALUES (2, '2026-12-23', 18, 31);
          INSERT INTO quran_read VALUES (2, '2026-12-23', 18, 32);
          INSERT INTO quran_goal_day VALUES ('2026-12-22');
        ''')
        ..userVersion = 3
        ..close();
      for (var i = 0; i < 2; i++) {
        final db = openUserDatabase(path);
        final readings = await quran(db).readings();
        final reading = readings.all.single;
        expect(reading.last, (surah: 18, ayah: 32));
        expect(reading.round, 2);
        final progress = await quran(db).progress(day, reading);
        expect(progress.read, hasLength(2));
        expect(progress.today, hasLength(2));
        expect(progress.goalDays, {CivilDate(2026, 12, 22)});
        expect(await quran(db).readCounts(), {1: 2});
        expect(db.select('SELECT key FROM value').rows, [
          ['other'],
        ]);
        db.close();
      }
    });

    test('readings keep to themselves, and share the day', () async {
      final db = quran(openInMemoryUserDatabase());
      expect((await db.readings()).current.id, 1);
      await db.saveReading(
        const Reading(id: 2, name: 'B', start: (surah: 18, ayah: 1)),
      );
      await db.chooseReading(2);
      final second = (await db.readings()).current;
      expect(second.name, 'B');
      expect(second.last, isNull);
      await db.saveRead(
        second.copyWith(last: (surah: 18, ayah: 1)),
        [(surah: 18, ayah: 1)],
        day: day,
        round: 1,
        reachedGoal: true,
      );
      final readings = await db.readings();
      expect(readings.current.last, (surah: 18, ayah: 1));
      expect(readings.all.first.last, isNull);
      final first = await db.progress(day, readings.all.first);
      expect(first.read, isEmpty);
      expect(first.today, hasLength(1));
      expect(await db.readCounts(), {1: 0, 2: 1});

      // Without it, the day keeps its verse and its goal.
      await db.deleteReading(2);
      final left = await db.readings();
      expect(left.current.id, 1);
      final after = await db.progress(day, left.current);
      expect(after.today, hasLength(1));
      expect(after.goalDays, {day});
    });
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/zad/data/sqlite_zad_repository.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

const _settings = AppSettings(
  onboarded: true,
  place: algiers,
  zad: ZadSettings(minutes: 20, longestGap: 14),
);
final _day = CivilDate(2026, 12, 25);
const _ladder = ReviewLadder();
const _first = (surah: 112, ayah: 1);

const _zadTables = {
  ...{'hifz', 'hifz_answer', 'zad_day', 'zad_pause'},
  ...{'challenge', 'milestone'},
};

/// The tables exactly as version 4 of the app made them.
const _version4 = '''
  CREATE TABLE alarm(id TEXT PRIMARY KEY, json TEXT);
  CREATE TABLE bookmark(surah INTEGER, ayah INTEGER, created INTEGER,
    PRIMARY KEY (surah, ayah));
  CREATE TABLE athkar_progress(session TEXT, dhikr INTEGER, count INTEGER,
    PRIMARY KEY (session, dhikr));
  CREATE TABLE value(key TEXT PRIMARY KEY, text TEXT);
  CREATE TABLE quran_goal_day(day TEXT PRIMARY KEY);
  CREATE TABLE quran_reading(reading INTEGER PRIMARY KEY, json TEXT);
  CREATE TABLE quran_read(reading INTEGER, round INTEGER, day TEXT,
    surah INTEGER, ayah INTEGER,
    PRIMARY KEY (reading, round, surah, ayah, day));
  CREATE INDEX quran_read_day ON quran_read(day);
  INSERT INTO alarm VALUES ('a', '{}');
  INSERT INTO bookmark VALUES (2, 255, 1);
  INSERT INTO athkar_progress VALUES ('morning', 1, 1);
  INSERT INTO value VALUES ('quran.reading', '1');
  INSERT INTO quran_reading VALUES (1, '{"name":"","start":"1:1","round":1}');
  INSERT INTO quran_read VALUES (1, 1, '2026-12-24', 2, 255);
  INSERT INTO quran_goal_day VALUES ('2026-12-23');
  INSERT INTO quran_goal_day VALUES ('2026-12-24');
''';

Map<String, List<List<Object?>>> _contents(Database db) => {
  for (final table in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  ))
    table['name'] as String: db.select('SELECT * FROM ${table['name']}').rows,
};

void main() {
  test('an update keeps every row and adds empty tables', () async {
    final directory = Directory.systemTemp.createTempSync('zad');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = p.join(directory.path, 'user.db');
    final old = sqlite3.open(path)
      ..execute(_version4)
      ..userVersion = 4;
    final before = _contents(old);
    old.close();
    for (var i = 0; i < 2; i++) {
      final db = openUserDatabase(path);
      expect(db.userVersion, 5);
      expect(_contents(db), {
        ...before,
        for (final table in _zadTables) table: isEmpty,
      });
      // The days in a row go on.
      expect((await SqliteZadRepository(db).days()).streak(_day), 2);
      db.close();
    }
  });

  group('the repository', () {
    late Database db;
    late SqliteZadRepository zad;
    setUp(() {
      db = openInMemoryUserDatabase();
      zad = SqliteZadRepository(db);
    });

    test('keeps verses, their memory and their slips', () async {
      final ayahs = (await zad.hifz()).adding([
        for (var ayah = 1; ayah <= 4; ayah++) (surah: 112, ayah: ayah),
      ]);
      await zad.save(ayahs);
      final learned = ayahs.first.remembered(
        _ladder.after(null, Recall.learned, _day),
        slipped: [2],
      );
      await zad.saveAnswer(
        learned,
        HifzAnswer(day: _day, ref: _first, recall: Recall.learned, seconds: 40),
      );
      final hifz = await zad.hifz();
      expect(hifz.byRef, hasLength(4));
      expect(hifz.learnedCount, 1);
      final stored = hifz.byRef[_first]!;
      expect(stored.memory!.due, _day.addDays(1));
      expect(stored.slips, {2: 1});
      expect(hifz.byRef[(surah: 112, ayah: 4)]!.place, 3);

      final answer = (await zad.answers(day: _day)).single;
      expect((answer.recall, answer.seconds), (Recall.learned, 40));
      expect(await zad.answers(day: _day.addDays(1)), isEmpty);
      expect(await zad.answers(limit: 5), hasLength(1));

      // Taking it back brings everything with it.
      await zad.remove([_first]);
      expect((await zad.hifz()).byRef, hasLength(3));
      await zad.save([stored]);
      expect((await zad.hifz()).byRef[_first]!.slips, {2: 1});
    });

    test('keeps steps and pauses', () async {
      await zad.finish(ZadStep.review, _day.addDays(-3));
      await zad.finish(ZadStep.review, _day.addDays(-3));
      await zad.finish(ZadStep.dhikr, _day.addDays(-3));
      await zad.pause(ZadPause(first: _day.addDays(-2)));
      var days = await zad.days();
      expect(days.on(_day.addDays(-3)), {ZadStep.review, ZadStep.dhikr});
      expect(days.isPaused(_day.addDays(100)), isTrue);
      await zad.resume(_day);
      days = await zad.days();
      expect(days.isPaused(_day), isFalse);
      expect(days.isPaused(_day.addDays(-1)), isTrue);
      expect(days.streak(_day), 1);
      // A pause that ends on the day it began never was.
      await zad.pause(ZadPause(first: _day, last: _day.addDays(7)));
      await zad.resume(_day);
      expect((await zad.days()).isPaused(_day.addDays(1)), isFalse);
    });

    test('a damaged row costs only itself', () async {
      await zad.save((await zad.hifz()).adding([_first]));
      db.execute('''
        INSERT INTO hifz VALUES (112, 2, 1, 9, '2026-12-25', '2026-12-24', '{}');
        INSERT INTO hifz VALUES (112, 3, 2, 1, '2026-02-31', '2026-12-24', '{}');
        INSERT INTO hifz VALUES (112, 4, 3, 1, NULL, NULL, '{}');
        INSERT INTO hifz VALUES (113, 1, 4, NULL, NULL, NULL, '[1]');
        INSERT INTO hifz VALUES (115, 1, 5, NULL, NULL, NULL, '{}');
        INSERT INTO hifz_answer VALUES (1, 'x', 112, 1, 'known', 3);
        INSERT INTO hifz_answer VALUES (2, '2026-12-25', 112, 1, 'gone', 3);
        INSERT INTO zad_day VALUES ('2026-12-25', 'gone');
        INSERT INTO zad_pause VALUES ('2026-12-01', 'x');
        INSERT INTO quran_goal_day VALUES ('x');
      ''');
      expect((await zad.hifz()).byRef.keys, [_first]);
      expect(await zad.answers(), isEmpty);
      final days = await zad.days();
      expect(days.steps, isEmpty);
      expect(days.pauses, isEmpty);
    });
  });

  group('a backup', () {
    late Database db;
    setUp(() async {
      db = openInMemoryUserDatabase();
      final zad = SqliteZadRepository(db);
      final ayah = Hifz(const []).adding([_first]).single;
      await zad.save([ayah]);
      await zad.save(Hifz([ayah]).adding([(surah: 113, ayah: 1)]));
      await zad.saveAnswer(
        ayah.remembered(_ladder.after(null, Recall.learned, _day)),
        HifzAnswer(day: _day, ref: _first, recall: Recall.learned, seconds: 9),
      );
      await zad.finish(ZadStep.review, _day);
      await zad.pause(ZadPause(first: _day.addDays(3)));
      db
        ..execute("INSERT INTO challenge VALUES (1, '{}')")
        ..execute("INSERT INTO milestone VALUES ('x', '2026-12-25')");
    });

    test('brings Zad back, with its settings', () {
      final other = openInMemoryUserDatabase();
      final restored = UserBackup(other)
          .restore(UserBackup(db).write(_settings));
      expect(restored?.settings.zad.minutes, 20);
      expect(restored?.settings.zad.longestGap, 14);
      for (final table in _zadTables) {
        expect(_contents(db)[table], isNotEmpty, reason: table);
        expect(_contents(other)[table], _contents(db)[table], reason: table);
      }
    });

    test('from before Zad still works, and brings none', () {
      final file =
          jsonDecode(UserBackup(db).write(_settings)) as Map<String, Object?>;
      final data = {...file['data']! as Map<String, Object?>}
        ..removeWhere((table, _) => _zadTables.contains(table));
      final settings = {...file['settings']! as Map<String, Object?>}
        ..remove('zad');
      final old = {...file, 'data': data, 'settings': settings};
      final restored = UserBackup(db)
          .restore(jsonEncode({...old, 'version': 3}));
      expect(restored?.settings.zad.minutes, ZadSettings.defaultMinutes);
      expect(_contents(db)['hifz'], isEmpty);
      // A new file without them is damaged.
      expect(
        UserBackup(db).restore(jsonEncode({...old, 'version': 4})),
        isNull,
      );
    });

    test('with a damaged row changes nothing', () {
      final file =
          jsonDecode(UserBackup(db).write(_settings)) as Map<String, Object?>;
      final before = _contents(db);
      for (final (table, row) in <(String, List<Object?>)>[
        ('hifz', [112, 1, 0, 7, '2026-12-25', '2026-12-25', '{}']),
        ('hifz', [112, 1, 0, null, null, null, null]),
        ('hifz_answer', [1, '2026-12-25', 112, 1, 'gone', 1]),
        ('zad_day', ['2026-13-01', 'read']),
        ('zad_pause', [null, null]),
        ('challenge', [1, '{']),
        ('milestone', ['x', null]),
      ]) {
        final data = {
          ...file['data']! as Map<String, Object?>,
          table: [row],
        };
        expect(
          UserBackup(db).restore(jsonEncode({...file, 'data': data})),
          isNull,
          reason: '$table $row',
        );
        expect(_contents(db), before);
      }
    });
  });

  test('settings out of range are brought back into it', () {
    ZadSettings read(Map<String, Object?> json) => ZadSettings.fromJson(json);
    expect(read(const {}).toJson(), const ZadSettings().toJson());
    expect(read(const {'minutes': 900}).minutes, ZadSettings.maxMinutes);
    expect(read(const {'longestGap': 9}).longestGap, 30);
    expect(
      AppSettings.tryParse(_settings.toJson()).valueOrNull!.zad.toJson(),
      _settings.zad.toJson(),
    );
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/data/sqlite_tasbeeh_repository.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

const _settings = AppSettings(
  onboarded: true,
  place: algiers,
  display: DisplaySettings(language: AppLanguage.french),
);

void main() {
  late Database old;

  setUp(() async {
    old = openInMemoryUserDatabase();
    await SqliteAlarmRepository(old)
        .save(const Alarm(id: AlarmId('a'), label: 'Fajr'));
    await SqliteTasbeehRepository(old).save(
      TasbeehCounts(day: CivilDate(2026, 12, 23), counts: const {'x': 33}),
    );
    old
      ..execute('INSERT INTO bookmark VALUES (2, 255, 1)')
      ..execute("INSERT INTO value VALUES ('quran.reading', '1')")
      ..execute("INSERT INTO quran_read VALUES (1, 1, '2026-12-23', 2, 255)")
      ..execute("INSERT INTO quran_goal_day VALUES ('2026-12-23')")
      ..execute("INSERT INTO athkar_progress VALUES ('morning', 1, 1)");
  });

  test('a backup brings everything back on another phone', () async {
    final other = openInMemoryUserDatabase()
      ..execute('INSERT INTO bookmark VALUES (1, 1, 1)');
    final restored = UserBackup(other)
        .restore(UserBackup(old).write(_settings));
    expect(restored?.settings.toJson(), _settings.toJson());
    expect((await SqliteAlarmRepository(other).all()).single.label, 'Fajr');
    expect((await SqliteTasbeehRepository(other).load())?.counts, {'x': 33});
    for (final table in [
      ...['bookmark', 'value', 'quran_read', 'quran_goal_day'],
      ...['athkar_progress', 'quran_reading'],
    ]) {
      expect(
        other.select('SELECT * FROM $table').rows,
        old.select('SELECT * FROM $table').rows,
        reason: table,
      );
    }
  });

  test(
    'a backup from before there were several readings still works',
    () async {
      final file =
          jsonDecode(UserBackup(old).write(_settings)) as Map<String, Object?>;
      final data = {...file['data']! as Map<String, Object?>}
        ..remove('quran_reading')
        ..['value'] = [
          ['quran.lastRead', '2:255'],
          ['quran.round', '3'],
        ]
        ..['quran_read'] = [
          [3, '2026-12-23', 2, 255],
        ];
      String having(Map<String, Object?> data) =>
          jsonEncode({...file, 'version': 1, 'data': data});
      final other = openInMemoryUserDatabase();
      expect(UserBackup(other).restore(having(data)), isNotNull);
      final quran = SqliteQuranRepository(
        AssetDatabases(Directory.systemTemp),
        other,
      );
      final reading = (await quran.readings()).current;
      expect(reading.last, (surah: 2, ayah: 255));
      expect(reading.round, 3);
      final progress = await quran.progress(CivilDate(2026, 12, 23), reading);
      expect(progress.read, {(surah: 2, ayah: 255)});
      expect(progress.today, hasLength(1));
      data['value'] = [
        ['quran.lastRead', 'x'],
      ];
      expect(UserBackup(other).restore(having(data)), isNull);
    },
  );

  test('a file from before backups restores the settings only', () {
    final restored = UserBackup(old).restore(jsonEncode(_settings.toJson()));
    expect(restored?.settings.display.language, AppLanguage.french);
    expect(old.select('SELECT * FROM bookmark'), hasLength(1));
  });

  test('every table of the user is in the backup', () {
    final data =
        (jsonDecode(UserBackup(old).write(_settings))
                as Map<String, Object?>)['data']!
            as Map<String, Object?>;
    final tables = old.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite%'",
    );
    expect(data.keys.toSet(), {for (final row in tables) row['name']});
    for (final MapEntry(key: table, value: rows) in data.entries) {
      final columns = old.select('SELECT * FROM $table').columnNames;
      for (final row in rows! as List<Object?>) {
        expect(row, hasLength(columns.length), reason: table);
      }
    }
  });

  test('added sounds and the app icon come along', () async {
    final files = UserFiles(Directory.systemTemp.createTempSync());
    await files.writeSounds({
      'custom_1.mp3': Uint8List.fromList([1, 2, 3]),
      'custom_2.mp3': Uint8List(50),
    });
    final (:sounds, :tooLarge) = await files.readSounds([
      'custom_1.mp3',
      'custom_2.mp3',
      'custom_gone.mp3',
    ], maxBytes: 10);
    expect(tooLarge, ['custom_2.mp3']);
    final restored = UserBackup(old).restore(
      UserBackup(old).write(_settings, sounds: sounds, appIcon: 'star_navy'),
    );
    expect(restored?.sounds, {
      'custom_1.mp3': [1, 2, 3],
    });
    expect(restored?.appIcon, 'star_navy');
  });

  test('a file of the second version still works', () {
    final file =
        jsonDecode(UserBackup(old).write(_settings)) as Map<String, Object?>
          ..['version'] = 2
          ..remove('sounds')
          ..remove('appIcon');
    final restored = UserBackup(old).restore(jsonEncode(file));
    expect(restored?.sounds, isEmpty);
    expect(restored?.appIcon, isNull);
  });

  test('a damaged file changes nothing', () {
    final file =
        jsonDecode(UserBackup(old).write(_settings)) as Map<String, Object?>;
    Map<String, Object?> having(String table, Object? rows) => {
      ...file,
      'data': {...file['data']! as Map<String, Object?>, table: rows},
    };
    final before = UserBackup(old).write(_settings);
    for (final broken in <Object?>[
      'not json',
      jsonEncode([1]),
      jsonEncode({...file, 'version': 99}),
      jsonEncode({
        ...file,
        'sounds': {'custom_1.mp3': '%'},
      }),
      // A name that would leave the folder of the sounds.
      for (final id in ['custom_/../../x', r'custom_\..\x', 'x.mp3'])
        jsonEncode({
          ...file,
          'sounds': {id: 'AAAA'},
        }),
      jsonEncode(having('alarm', null)),
      jsonEncode(
        having('alarm', [
          ['a', '{}'],
        ]),
      ),
      jsonEncode(
        having('bookmark', [
          [1],
        ]),
      ),
      jsonEncode(
        having('bookmark', [
          ['1', 2, 3],
        ]),
      ),
      jsonEncode(
        having('value', [
          ['quran.reading', 'x'],
        ]),
      ),
      jsonEncode(
        having('quran_reading', [
          [1, '{"name": "", "start": "115:1", "round": 1}'],
        ]),
      ),
      // The same key twice fails while writing, after the old rows are gone.
      jsonEncode(
        having('bookmark', [
          [1, 1, 1],
          [1, 1, 1],
        ]),
      ),
    ]) {
      expect(UserBackup(old).restore('$broken'), isNull, reason: '$broken');
      expect(UserBackup(old).write(_settings), before);
    }
  });
}

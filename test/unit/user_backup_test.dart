import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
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
  });

  test('a backup brings everything back on another phone', () async {
    final other = openInMemoryUserDatabase();
    await SqliteAlarmRepository(other).save(const Alarm(id: AlarmId('b')));
    final restored = UserBackup(other)
        .restore(UserBackup(old).write(_settings));
    expect(restored?.settings.toJson(), _settings.toJson());
    expect((await SqliteAlarmRepository(other).all()).single.label, 'Fajr');
  });

  test(
    'the alarms of a backup with features that are gone come back',
    () async {
      final file =
          jsonDecode(UserBackup(old).write(_settings)) as Map<String, Object?>
            ..remove('fonts');
      final data = {
        ...file['data']! as Map<String, Object?>,
        'bookmark': [
          [2, 255, 1],
        ],
        'quran_reading': 'of any shape',
      };
      for (final version in [1, 2, 3, 4]) {
        final other = openInMemoryUserDatabase();
        final text = jsonEncode({...file, 'version': version, 'data': data});
        expect(UserBackup.summaryOf(text)?.alarms, 1);
        expect(UserBackup(other).restore(text)?.fonts, isEmpty);
        expect((await SqliteAlarmRepository(other).all()).single.label, 'Fajr');
      }
    },
  );

  test('a file from before backups restores the settings only', () {
    final restored = UserBackup(old).restore(jsonEncode(_settings.toJson()));
    expect(restored?.settings.display.language, AppLanguage.french);
    expect(old.select('SELECT * FROM alarm'), hasLength(1));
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

  test('added sounds and fonts and the app icon come along', () async {
    final files = UserFiles(Directory.systemTemp.createTempSync());
    await files.sounds.write({
      'custom_1.mp3': Uint8List.fromList([1, 2, 3]),
      'custom_2.mp3': Uint8List(50),
    });
    final (files: sounds, :tooLarge) = await files.sounds.read([
      'custom_1.mp3',
      'custom_2.mp3',
      'custom_gone.mp3',
    ], maxBytes: 10);
    expect(tooLarge, ['custom_2.mp3']);
    final restored = UserBackup(old).restore(
      UserBackup(old).write(
        _settings,
        sounds: sounds,
        fonts: {'custom_3.ttf': Uint8List(2)},
        appIcon: 'star_navy',
      ),
    );
    expect(restored?.sounds, {
      'custom_1.mp3': [1, 2, 3],
    });
    expect(restored?.fonts, {
      'custom_3.ttf': [0, 0],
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
        having('alarm', [
          ['a'],
        ]),
      ),
      // A row under the id of another alarm.
      jsonEncode(
        having('alarm', [
          ['b', jsonEncode(const Alarm(id: AlarmId('a')).toJson())],
        ]),
      ),
    ]) {
      expect(UserBackup(old).restore('$broken'), isNull, reason: '$broken');
      expect(UserBackup(old).write(_settings), before);
    }
  });
}

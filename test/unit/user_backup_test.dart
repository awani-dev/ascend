import 'dart:convert';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/data/user_repositories.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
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
        .save(const PrayerAlarm(id: AlarmId('a'), label: 'Fajr'));
    await SqliteTasbeehRepository(old).save(
      TasbeehCounts(day: CivilDate(2026, 12, 23), counts: const {'x': 33}),
    );
    old
      ..execute('INSERT INTO bookmark VALUES (2, 255, 1)')
      ..execute("INSERT INTO value VALUES ('quran.lastRead', '2:255')")
      ..execute("INSERT INTO quran_read VALUES (1, '2026-12-23', 2, 255)")
      ..execute("INSERT INTO quran_goal_day VALUES ('2026-12-23')")
      ..execute("INSERT INTO athkar_progress VALUES ('morning', 1, 1)");
  });

  test('a backup brings everything back on another phone', () async {
    final other = openInMemoryUserDatabase()
      ..execute('INSERT INTO bookmark VALUES (1, 1, 1)');
    final restored = UserBackup(other)
        .restore(UserBackup(old).write(_settings));
    expect(restored?.toJson(), _settings.toJson());
    expect((await SqliteAlarmRepository(other).all()).single.label, 'Fajr');
    expect((await SqliteTasbeehRepository(other).load())?.counts, {'x': 33});
    for (final table in [
      ...['bookmark', 'value', 'quran_read', 'quran_goal_day'],
      'athkar_progress',
    ]) {
      expect(
        other.select('SELECT * FROM $table').rows,
        old.select('SELECT * FROM $table').rows,
        reason: table,
      );
    }
  });

  test('a file from before backups restores the settings only', () {
    final restored = UserBackup(old).restore(jsonEncode(_settings.toJson()));
    expect(restored?.display.language, AppLanguage.french);
    expect(old.select('SELECT * FROM bookmark'), hasLength(1));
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
          ['quran.lastRead', 'x'],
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

import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

final class SqliteAlarmRepository implements AlarmRepository {
  const new(this._db);
  final Database _db;

  @override
  Future<List<PrayerAlarm>> all() async => [
    for (final row in _db.select('SELECT json FROM alarm ORDER BY rowid'))
      PrayerAlarm.fromJson(
        jsonDecode(row['json'] as String) as Map<String, Object?>,
      ),
  ];

  @override
  Future<void> save(PrayerAlarm alarm) async => _db.execute(
    'INSERT INTO alarm(id, json) VALUES (?1, ?2) '
    'ON CONFLICT(id) DO UPDATE SET json = ?2',
    [alarm.id.value, jsonEncode(alarm.toJson())],
  );

  @override
  Future<void> delete(AlarmId id) async =>
      _db.execute('DELETE FROM alarm WHERE id = ?', [id.value]);
}

/// One row in the shared key-value table: `2026-12-22|yes`.
final class SqliteFastingRepository implements FastingRepository {
  const new(this._db);
  final Database _db;

  static const _key = 'fasting.latest';

  @override
  Future<FastingAnswer?> latest() async {
    final row = _db.select('SELECT text FROM value WHERE key = ?', [
      _key,
    ]).firstOrNull;
    if (row == null) return null;
    final parts = (row['text'] as String).split('|');
    return (day: CivilDate.parse(parts.first), fasting: parts.last == 'yes');
  }

  @override
  Future<void> save(FastingAnswer answer) async => _db.execute(
    'INSERT OR REPLACE INTO value VALUES (?, ?)',
    [_key, '${answer.day}|${answer.fasting ? 'yes' : 'no'}'],
  );
}

/// Today's tasbeeh counts and the user's goals, as one JSON row.
final class SqliteTasbeehRepository implements TasbeehRepository {
  const new(this._db);
  final Database _db;

  static const _key = 'tasbeeh';

  @override
  Future<TasbeehCounts?> load() async {
    final row = _db.select('SELECT text FROM value WHERE key = ?', [
      _key,
    ]).firstOrNull;
    if (row == null) return null;
    final json = jsonDecode(row['text'] as String) as Map<String, Object?>;
    return TasbeehCounts(
      day: CivilDate.parse(json['day']! as String),
      counts: (json['counts']! as Map<String, Object?>).cast(),
      goals: (json['goals']! as Map<String, Object?>).cast(),
      last: json['last'] as String?,
    );
  }

  @override
  Future<void> save(TasbeehCounts counts) async =>
      _db.execute('INSERT OR REPLACE INTO value VALUES (?, ?)', [
        _key,
        jsonEncode({
          'day': '${counts.day}',
          'counts': counts.counts,
          'goals': counts.goals,
          'last': counts.last,
        }),
      ]);
}

/// Settings as one versioned JSON document.
final class PreferencesSettingsRepository implements SettingsRepository {
  new(this._preferences);

  static const _key = 'settings';
  final SharedPreferencesAsync _preferences;

  @override
  Future<AppSettings> load() async {
    final text = await _preferences.getString(_key);
    if (text == null) return const AppSettings();
    return AppSettings.tryParse(jsonDecode(text)).valueOrNull ??
        const AppSettings();
  }

  @override
  Future<void> save(AppSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}

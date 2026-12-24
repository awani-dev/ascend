import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

/// Null when [json] is not an alarm.
PrayerAlarm? tryReadAlarm(Object? json) {
  try {
    return PrayerAlarm.fromJson(
      jsonDecode(json! as String) as Map<String, Object?>,
    );
  } on Object {
    return null;
  }
}

final class SqliteAlarmRepository implements AlarmRepository {
  const new(this._db);
  final Database _db;

  @override
  Future<List<PrayerAlarm>> all() async => [
    for (final row in _db.select('SELECT json FROM alarm ORDER BY rowid'))
      ?tryReadAlarm(row['json']),
  ];

  @override
  Future<List<AlarmId>> damaged() async => [
    for (final row in _db.select('SELECT id, json FROM alarm'))
      if (tryReadAlarm(row['json']) == null) AlarmId('${row['id']}'),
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
    try {
      final [day, answer] = (row['text'] as String).split('|');
      return (day: CivilDate.parse(day), fasting: answer == 'yes');
    } on Object {
      // Alarms are planned with this. An answer for one day is not worth them.
      return null;
    }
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
    try {
      final json = jsonDecode(row['text'] as String) as Map<String, Object?>;
      return TasbeehCounts(
        day: CivilDate.parse(json['day']! as String),
        counts: Map<String, int>.from(json['counts']! as Map<String, Object?>),
        goals: Map<String, int>.from(json['goals']! as Map<String, Object?>),
        last: json['last'] as String?,
      );
    } on Object {
      // Counting has to go on, from the beginning.
      return null;
    }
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

  /// What was saved, word for word, when it could not be read.
  static const _damagedKey = 'settings.damaged';
  static const _lostKey = 'settings.lost';
  final SharedPreferencesAsync _preferences;

  @override
  Future<AppSettings> load() async {
    final text = await _preferences.getString(_key);
    if (text == null) return const AppSettings();
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      // Stays null, which is not a settings file either.
    }
    if (AppSettings.tryParse(json).valueOrNull case final settings?) {
      return settings;
    }
    // The next change writes over it.
    await _preferences.setString(_damagedKey, text);
    final (:settings, :lost) = AppSettings.recover(json);
    await _preferences.setStringList(_lostKey, [...lost]);
    return settings;
  }

  @override
  Future<Set<String>> lostParts() async => {
    ...?await _preferences.getStringList(_lostKey),
  };

  @override
  Future<void> acknowledgeLoss() async =>
      await _preferences.setStringList(_lostKey, [
        if ((await lostParts()).contains(AppSettings.placePart))
          AppSettings.placePart,
      ]);

  @override
  Future<void> save(AppSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}

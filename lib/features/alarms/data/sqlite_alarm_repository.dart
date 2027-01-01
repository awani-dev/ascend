import 'dart:convert';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:sqlite3/sqlite3.dart';

/// Null when [json] is not an alarm.
Alarm? tryReadAlarm(Object? json) {
  try {
    return Alarm.fromJson(jsonDecode(json! as String) as Map<String, Object?>);
  } on Object {
    return null;
  }
}

final class SqliteAlarmRepository implements AlarmRepository {
  const new(this._db);
  final Database _db;

  @override
  Future<List<Alarm>> all() async => [
    for (final row in _db.select('SELECT json FROM alarm ORDER BY rowid'))
      ?tryReadAlarm(row['json']),
  ];

  @override
  Future<List<AlarmId>> damaged() async => [
    for (final row in _db.select('SELECT id, json FROM alarm'))
      if (tryReadAlarm(row['json']) == null) AlarmId('${row['id']}'),
  ];

  @override
  Future<void> save(Alarm alarm) async => _save(alarm);

  void _save(Alarm alarm) => _db.execute(
    'INSERT INTO alarm(id, json) VALUES (?1, ?2) '
    'ON CONFLICT(id) DO UPDATE SET json = ?2',
    [alarm.id.value, jsonEncode(alarm.toJson())],
  );

  @override
  Future<void> replace(Alarm old, Alarm alarm) async => transaction(_db, () {
    final rows = _db.select('SELECT json FROM alarm WHERE id = ?', [
      old.id.value,
    ]);
    // Read first, as earlier versions wrote the same alarm in other words.
    final saved = tryReadAlarm(rows.firstOrNull?['json']);
    if (jsonEncode(saved?.toJson()) == jsonEncode(old.toJson())) _save(alarm);
  });

  @override
  Future<void> delete(AlarmId id) async =>
      _db.execute('DELETE FROM alarm WHERE id = ?', [id.value]);
}

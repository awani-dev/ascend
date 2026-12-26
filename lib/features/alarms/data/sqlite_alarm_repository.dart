import 'dart:convert';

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
  Future<void> save(Alarm alarm) async => _db.execute(
    'INSERT INTO alarm(id, json) VALUES (?1, ?2) '
    'ON CONFLICT(id) DO UPDATE SET json = ?2',
    [alarm.id.value, jsonEncode(alarm.toJson())],
  );

  @override
  Future<void> delete(AlarmId id) async =>
      _db.execute('DELETE FROM alarm WHERE id = ?', [id.value]);
}

import 'dart:convert';

import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:sqlite3/sqlite3.dart';

/// Everything the user set or entered, as one readable file. Audio files are
/// left out, since they stay on the device they were added on.
final class UserBackup {
  const new(this._db);
  final Database _db;

  static const _version = 2;

  /// The tables of the user database with their columns.
  static const _tables = {
    'alarm': ['id', 'json'],
    'bookmark': ['surah', 'ayah', 'created'],
    'athkar_progress': ['session', 'dhikr', 'count'],
    'value': ['key', 'text'],
    'quran_reading': ['reading', 'json'],
    'quran_read': ['reading', 'round', 'day', 'surah', 'ayah'],
    'quran_goal_day': ['day'],
  };

  String write(AppSettings settings) =>
      const JsonEncoder.withIndent(' ').convert({
        'app': 'ascend',
        'version': _version,
        'settings': settings.toJson(),
        'data': {
          for (final MapEntry(key: table, value: columns) in _tables.entries)
            table: [
              for (final row in _db.select(
                'SELECT ${columns.join(', ')} FROM $table',
              ))
                row.values,
            ],
        },
      });

  /// Puts back what [text] holds and returns its settings, or null when it is
  /// not a backup, and then nothing has changed. Files from before backups
  /// had settings only, and they leave the rest alone.
  AppSettings? restore(String text) {
    final Object? file;
    try {
      file = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (file case {
      'app': 'ascend',
      'version': final int version && >= 1 && <= _version,
      'settings': final Object settings,
      'data': final Map<String, Object?> data,
    }) {
      final parsed = AppSettings.tryParse(settings).valueOrNull;
      final rows = version == 1 ? _withReadings(data) : data;
      return parsed != null && rows != null && _replace(rows) ? parsed : null;
    }
    return AppSettings.tryParse(file).valueOrNull;
  }

  /// Files of the first version know one reading, whose place is a value.
  /// Null when it cannot be read.
  static Map<String, Object?>? _withReadings(Map<String, Object?> data) {
    if (data case {
      'value': final List<Object?> values,
      'quran_read': final List<Object?> read,
    }) {
      final kept = <Object?>[];
      final old = <String, String>{};
      for (final row in values) {
        if (row case [
          final String key && ('quran.lastRead' || 'quran.round'),
          final String text,
        ]) {
          old[key] = text;
        } else {
          kept.add(row);
        }
      }
      try {
        final first = Reading.fromSinglePlace(
          last: old['quran.lastRead'],
          round: old['quran.round'],
        );
        return {
          ...data,
          'value': kept,
          'quran_reading': [
            [1, jsonEncode(first.toJson())],
          ],
          'quran_read': [
            for (final row in read)
              if (row is List<Object?>) [1, ...row] else row,
          ],
        };
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  bool _replace(Map<String, Object?> data) {
    if (!_isValid(data)) return false;
    _db.execute('BEGIN IMMEDIATE');
    try {
      for (final MapEntry(key: table, value: columns) in _tables.entries) {
        _db.execute('DELETE FROM $table');
        final insert = _db.prepare(
          'INSERT INTO $table(${columns.join(', ')}) '
          'VALUES (${List.filled(columns.length, '?').join(', ')})',
        );
        try {
          (data[table]! as List<Object?>).cast<List<Object?>>().forEach(
            insert.execute,
          );
        } finally {
          insert.close();
        }
      }
      _db.execute('COMMIT');
      return true;
    } on SqliteException {
      _db.execute('ROLLBACK');
      return false;
    }
  }

  /// Whether every row has the shape the app reads back later.
  static bool _isValid(Map<String, Object?> data) {
    for (final MapEntry(key: table, value: columns) in _tables.entries) {
      final rows = data[table];
      if (rows is! List<Object?>) return false;
      for (final row in rows) {
        if (row is! List<Object?> || row.length != columns.length) return false;
        for (final (index, cell) in row.indexed) {
          final isText = const {
            ...{'id', 'json', 'session', 'key', 'text', 'day'},
          }.contains(columns[index]);
          if (isText ? cell is! String : cell is! int) return false;
        }
        if (table == 'alarm' && !_isAlarm(row.last! as String)) return false;
        if (table == 'quran_reading' &&
            !_isReading(row.first! as int, row.last! as String)) {
          return false;
        }
        if (table == 'value' &&
            !_isValue(row.first! as String, row.last! as String)) {
          return false;
        }
      }
    }
    return true;
  }

  static bool _isAlarm(String json) {
    try {
      PrayerAlarm.fromJson(jsonDecode(json) as Map<String, Object?>);
      return true;
    } on Object {
      return false;
    }
  }

  static bool _isReading(int id, String json) {
    try {
      Reading.fromJson(id, jsonDecode(json) as Map<String, Object?>);
      return true;
    } on Object {
      return false;
    }
  }

  /// What the shared values look like. The rest is JSON.
  static final _shapes = {
    'fasting.latest': RegExp(r'^\d{4}-\d\d-\d\d\|(yes|no)$'),
    'quran.reading': RegExp(r'^\d+$'),
  };

  static bool _isValue(String key, String text) {
    if (_shapes[key] case final shape?) return shape.hasMatch(text);
    try {
      jsonDecode(text);
      return true;
    } on FormatException {
      return false;
    }
  }
}

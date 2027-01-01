import 'dart:convert';
import 'dart:typed_data';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:sqlite3/sqlite3.dart';

/// What a backup held besides the tables, which are already back in place.
typedef RestoredBackup = ({
  AppSettings settings,

  /// Audio files by the id they are saved under.
  Map<String, Uint8List> sounds,
  Map<String, Uint8List> fonts,

  /// Null in files that do not know it.
  String? appIcon,
});

/// What a backup holds, to tell the user before it replaces anything.
typedef BackupSummary = ({
  /// Null in files that do not know it.
  DateTime? savedAt,

  /// How many there are, or null in files from before backups had them.
  int? alarms,
});

typedef _BackupFile = ({
  RestoredBackup rest,

  /// The rows, or null when the file has settings only.
  List<List<Object?>>? alarms,
  DateTime? savedAt,
});

/// Everything the user set or entered, as one readable file.
final class UserBackup {
  const new(this._db);
  final Database _db;

  static const _version = 5;

  /// [sounds] and [appIcon] are kept outside of the database, by the phone.
  String write(
    AppSettings settings, {
    Map<String, Uint8List> sounds = const {},
    Map<String, Uint8List> fonts = const {},
    String? appIcon,
    DateTime? savedAt,
  }) => const JsonEncoder.withIndent(' ').convert({
    'app': 'ascend',
    'version': _version,
    'saved': savedAt?.toUtc().toIso8601String(),
    'settings': settings.toJson(),
    'appIcon': appIcon,
    'data': {
      'alarm': [
        for (final row in _db.select('SELECT id, json FROM alarm'))
          // One damaged row would make the whole file useless.
          if (_isAlarm(row.values)) row.values,
      ],
    },
    'sounds': _encoded(sounds),
    'fonts': _encoded(fonts),
  });

  static Map<String, String> _encoded(Map<String, Uint8List> files) => {
    for (final MapEntry(:key, :value) in files.entries)
      key: base64Encode(value),
  };

  /// Puts back the alarms of [text] and returns the rest, or null when it is
  /// not a backup, and then nothing has changed. Files from before backups
  /// had settings only, and they leave the alarms alone.
  RestoredBackup? restore(String text) {
    final file = _read(text);
    if (file == null) return null;
    if (file.alarms case final alarms?) _replace(alarms);
    return file.rest;
  }

  /// What [text] holds, or null when [restore] would not take it.
  static BackupSummary? summaryOf(String text) {
    final file = _read(text);
    if (file == null) return null;
    return (savedAt: file.savedAt, alarms: file.alarms?.length);
  }

  static _BackupFile? _read(String text) {
    final Object? file;
    try {
      file = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (file case {
      'app': 'ascend',
      'version': int() && >= 1 && <= _version,
      'settings': final Object settings,
      'data': final Map<String, Object?> data,
    }) {
      final parsed = AppSettings.tryParse(settings).valueOrNull;
      final sounds = _files(file['sounds']);
      final fonts = _files(file['fonts']);
      // Earlier versions had more tables, of features that were removed.
      final alarms = data['alarm'];
      if (parsed == null ||
          sounds == null ||
          fonts == null ||
          alarms is! List<Object?> ||
          !alarms.every(_isAlarm)) {
        return null;
      }
      return (
        rest: (
          settings: parsed,
          sounds: sounds,
          fonts: fonts,
          appIcon: switch (file['appIcon']) {
            final String name => name,
            _ => null,
          },
        ),
        alarms: alarms.cast<List<Object?>>(),
        savedAt: switch (file['saved']) {
          final String date => DateTime.tryParse(date),
          _ => null,
        },
      );
    }
    final settings = AppSettings.tryParse(file).valueOrNull;
    return settings == null
        ? null
        : (
            rest: (
              settings: settings,
              sounds: const {},
              fonts: const {},
              appIcon: null,
            ),
            alarms: null,
            savedAt: null,
          );
  }

  /// Null when they are damaged. Files of earlier versions have none.
  static Map<String, Uint8List>? _files(Object? json) {
    if (json == null) return const {};
    if (json is! Map<String, Object?>) return null;
    final files = <String, Uint8List>{};
    for (final MapEntry(:key, :value) in json.entries) {
      // The id becomes a file name, so it must not lead anywhere else.
      if (value is! String || !UserFolder.isId(key)) return null;
      try {
        files[key] = base64Decode(value);
      } on FormatException {
        return null;
      }
    }
    return files;
  }

  void _replace(List<List<Object?>> alarms) => transaction(_db, () {
    _db.execute('DELETE FROM alarm');
    for (final row in alarms) {
      _db.execute('INSERT OR REPLACE INTO alarm VALUES (?, ?)', row);
    }
  });

  /// Whether a row has the shape the app reads back later.
  static bool _isAlarm(Object? row) => switch (row) {
    // The app finds an alarm again by the id of its row.
    [final String id, final String json] => tryReadAlarm(json)?.id.value == id,
    _ => false,
  };
}

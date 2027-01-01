import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Opens read-only databases shipped as assets.
final class AssetDatabases {
  new(this._directory);

  /// Raise after rebuilding any asset so installed copies are replaced.
  static const _version = 8;

  final Directory _directory;
  final Map<String, Future<Database>> _open = {};

  Future<Database> open(String name) =>
      _open.putIfAbsent(name, () => _openOrForget(name));

  /// Whatever went wrong, such as a full phone, may be over at the next try.
  Future<Database> _openOrForget(String name) async {
    try {
      return await _copyAndOpen(name);
    } on Object {
      _open.remove(name)?.ignore();
      rethrow;
    }
  }

  Future<Database> _copyAndOpen(String name) async {
    final target = File(p.join(_directory.path, 'v$_version-$name'));
    if (!target.existsSync()) {
      await _directory.create(recursive: true);
      final bytes = await rootBundle.load('assets/data/$name');
      // Write aside and rename, so an interrupted copy is never opened.
      final partial = File('${target.path}.part');
      await partial.writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        flush: true,
      );
      await partial.rename(target.path);
    }
    return sqlite3.open(target.path, mode: OpenMode.readOnly);
  }

  /// Those of earlier versions of the app, also of data that is no longer part
  /// of it. They only take up space.
  Future<void> deleteOldCopies() async {
    if (!_directory.existsSync()) return;
    final copy = RegExp(r'^v(\d+)-');
    await for (final file in _directory.list()) {
      final match = copy.firstMatch(p.basename(file.path));
      if (file is! File || match == null) continue;
      if (int.parse(match[1]!) >= _version) continue;
      try {
        await file.delete();
      } on FileSystemException {
        // It stays until the next update.
      }
    }
  }
}

/// The user's own data: the alarms.
Database openUserDatabase(String path) {
  final db = sqlite3.open(path);
  return upgradeUserDatabase(db);
}

Database openInMemoryUserDatabase() =>
    upgradeUserDatabase(sqlite3.openInMemory());

/// Brings [db] to the current version, or leaves it as it was.
Database upgradeUserDatabase(Database db) {
  // The background isolate can hold a second connection.
  db
    ..execute('PRAGMA journal_mode = WAL')
    // Enough with this journal, and saving never waits for the disk.
    ..execute('PRAGMA synchronous = NORMAL')
    ..execute('PRAGMA busy_timeout = 4000');
  if (db.userVersion < _userVersion) {
    transaction(db, () => _upgrade(db));
  }
  return db;
}

/// Runs all of [action] on [db], or none of it.
void transaction(Database db, void Function() action) {
  db.execute('BEGIN IMMEDIATE');
  try {
    action();
    db.execute('COMMIT');
  } on Object {
    db.execute('ROLLBACK');
    rethrow;
  }
}

const _userVersion = 6;

/// Runs in one transaction, so an interrupted upgrade begins again.
void _upgrade(Database db) {
  db.execute(
    'CREATE TABLE IF NOT EXISTS alarm(id TEXT PRIMARY KEY, json TEXT)',
  );
  // What earlier versions stored for features that were removed.
  for (final table in const [
    'prayed',
    'bookmark',
    'athkar_progress',
    'value',
    'quran_read',
    'quran_goal_day',
    'quran_reading',
    'hifz',
    'hifz_answer',
    'zad_day',
    'zad_pause',
    'challenge',
    'milestone',
  ]) {
    db.execute('DROP TABLE IF EXISTS $table');
  }
  db.userVersion = _userVersion;
}

/// Escapes LIKE wildcards; use together with `ESCAPE '\'`.
String likePattern(String input) =>
    '%${input.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';

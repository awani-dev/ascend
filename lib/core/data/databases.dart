import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Opens read-only databases shipped as assets.
final class AssetDatabases {
  new(this._directory);

  /// Raise after rebuilding any asset so installed copies are replaced.
  static const _version = 2;

  final Directory _directory;
  final Map<String, Future<Database>> _open = {};

  Future<Database> open(String name) =>
      _open.putIfAbsent(name, () => _copyAndOpen(name));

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
}

/// The user's own data: alarms, bookmarks, counters, reading and fasts.
Database openUserDatabase(String path) {
  final db = sqlite3.open(path);
  return _migrate(db);
}

Database openInMemoryUserDatabase() => _migrate(sqlite3.openInMemory());

Database _migrate(Database db) {
  // The background isolate can hold a second connection.
  db
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA busy_timeout = 4000');
  if (db.userVersion < 1) {
    db
      ..execute('''
        CREATE TABLE IF NOT EXISTS alarm(id TEXT PRIMARY KEY, json TEXT);
        CREATE TABLE IF NOT EXISTS bookmark(surah INTEGER, ayah INTEGER,
          created INTEGER, PRIMARY KEY (surah, ayah));
        CREATE TABLE IF NOT EXISTS athkar_progress(session TEXT,
          dhikr INTEGER, count INTEGER, PRIMARY KEY (session, dhikr));
        CREATE TABLE IF NOT EXISTS value(key TEXT PRIMARY KEY, text TEXT);
      ''')
      ..userVersion = 1;
  }
  if (db.userVersion < 2) {
    // Prayer tracking was removed, along with what it stored.
    db
      ..execute('DROP TABLE IF EXISTS prayed')
      ..userVersion = 2;
  }
  if (db.userVersion < 3) {
    db
      ..execute('''
        CREATE TABLE IF NOT EXISTS quran_read(round INTEGER, day TEXT,
          surah INTEGER, ayah INTEGER, PRIMARY KEY (round, surah, ayah, day));
        CREATE INDEX IF NOT EXISTS quran_read_day ON quran_read(day);
        CREATE TABLE IF NOT EXISTS quran_goal_day(day TEXT PRIMARY KEY);
      ''')
      ..userVersion = 3;
  }
  return db;
}

/// Escapes LIKE wildcards; use together with `ESCAPE '\'`.
String likePattern(String input) =>
    '%${input.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';

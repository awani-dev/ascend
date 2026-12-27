import 'dart:convert';
import 'dart:io';

import 'package:ascend/features/quran/domain/reading.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Opens read-only databases shipped as assets.
final class AssetDatabases {
  new(this._directory);

  /// Raise after rebuilding any asset so installed copies are replaced.
  static const _version = 6;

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
      await _deleteOldCopies(name);
    }
    return sqlite3.open(target.path, mode: OpenMode.readOnly);
  }

  /// Those of earlier versions of the app. They only take up space.
  Future<void> _deleteOldCopies(String name) async {
    final copy = RegExp(r'^v(\d+)-(.+)$');
    await for (final file in _directory.list()) {
      final match = copy.firstMatch(p.basename(file.path));
      if (file is! File || match == null || match[2] != name) continue;
      if (int.parse(match[1]!) >= _version) continue;
      try {
        await file.delete();
      } on FileSystemException {
        // It stays until the next update.
      }
    }
  }
}

/// The user's own data: alarms, bookmarks, counters, reading, fasts and what
/// is memorized.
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
    // The versions are read again: the other connection may have been first.
    db.transaction(() => _upgrade(db));
  }
  return db;
}

/// What several repositories do with the user's database.
extension UserDatabase on Database {
  /// Runs all of [action], or none of it.
  void transaction(void Function() action) {
    execute('BEGIN IMMEDIATE');
    try {
      action();
      execute('COMMIT');
    } on Object {
      execute('ROLLBACK');
      rethrow;
    }
  }

  /// A single value that needs no table of its own.
  String? value(String key) =>
      select('SELECT text FROM value WHERE key = ?', [key]).firstOrNull?['text']
          as String?;

  void setValue(String key, String text) =>
      execute('INSERT OR REPLACE INTO value VALUES (?, ?)', [key, text]);
}

const _userVersion = 5;

/// Runs in one transaction, so an interrupted upgrade begins again.
void _upgrade(Database db) {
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
  if (db.userVersion < 4) _addReadings(db);
  if (db.userVersion < 5) {
    // Only new tables.
    db
      ..execute('''
        CREATE TABLE hifz(surah INTEGER, ayah INTEGER, place INTEGER,
          step INTEGER, due TEXT, last TEXT, slips TEXT,
          PRIMARY KEY (surah, ayah));
        CREATE TABLE hifz_answer(id INTEGER PRIMARY KEY, day TEXT,
          surah INTEGER, ayah INTEGER, recall TEXT, seconds INTEGER);
        CREATE INDEX hifz_answer_day ON hifz_answer(day);
        CREATE TABLE zad_day(day TEXT, step TEXT, PRIMARY KEY (day, step));
        CREATE TABLE zad_pause(first TEXT PRIMARY KEY, last TEXT);
        CREATE TABLE challenge(id INTEGER PRIMARY KEY, json TEXT);
        CREATE TABLE milestone(name TEXT PRIMARY KEY, day TEXT);
      ''')
      ..userVersion = 5;
  }
}

/// There can be several readings of the Quran. What was read before belongs to
/// the first.
void _addReadings(Database db) {
  final first = Reading.fromSinglePlace(
    last: db.value('quran.lastRead'),
    round: db.value('quran.round'),
  );
  db
    ..execute('''
      CREATE TABLE quran_reading(reading INTEGER PRIMARY KEY, json TEXT);
      DROP INDEX quran_read_day;
      ALTER TABLE quran_read RENAME TO quran_read_old;
      CREATE TABLE quran_read(reading INTEGER, round INTEGER, day TEXT,
        surah INTEGER, ayah INTEGER,
        PRIMARY KEY (reading, round, surah, ayah, day));
      CREATE INDEX quran_read_day ON quran_read(day);
      INSERT INTO quran_read
        SELECT 1, round, day, surah, ayah FROM quran_read_old;
      DROP TABLE quran_read_old;
      DELETE FROM value WHERE key IN ('quran.lastRead', 'quran.round');
    ''')
    ..execute('INSERT INTO quran_reading VALUES (1, ?)', [
      jsonEncode(first.toJson()),
    ])
    ..userVersion = 4;
}

/// Escapes LIKE wildcards; use together with `ESCAPE '\'`.
String likePattern(String input) =>
    '%${input.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')}%';

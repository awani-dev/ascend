import 'dart:convert';

import 'package:ascend/core/arabic.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:sqlite3/sqlite3.dart';

final class SqliteQuranRepository implements QuranRepository {
  const new(this._databases, this._user);

  final AssetDatabases _databases;
  final Database _user;

  Future<Database> get _quran => _databases.open('quran.db');

  @override
  Future<List<Surah>> surahs() async => [
    for (final row in (await _quran).select(
      'SELECT * FROM surah ORDER BY number',
    ))
      Surah(
        number: row['number'] as int,
        nameArabic: row['ar'] as String,
        nameLatin: row['latin'] as String,
        meaning: row['meaning'] as String,
        ayahCount: row['ayahs'] as int,
        isMeccan: row['meccan'] == 1,
      ),
  ];

  @override
  Future<List<QuranSegment>> segments() async => [
    for (final row in (await _quran).select(
      'SELECT surah, page, MIN(ayah) AS first, MAX(ayah) AS last '
      'FROM ayah GROUP BY surah, page ORDER BY surah, page',
    ))
      (
        surah: row['surah'] as int,
        page: row['page'] as int,
        firstAyah: row['first'] as int,
        lastAyah: row['last'] as int,
      ),
  ];

  @override
  Future<List<Ayah>> ayahs(QuranSegment segment) async => [
    for (final row in (await _quran).select(
      'SELECT * FROM ayah WHERE surah = ? AND ayah BETWEEN ? AND ? '
      'ORDER BY ayah',
      [segment.surah, segment.firstAyah, segment.lastAyah],
    ))
      _ayah(row),
  ];

  @override
  Future<List<QuranDivision>> quarters() async => [
    for (final row in (await _quran).select(
      'SELECT * FROM quarter ORDER BY number',
    ))
      (
        quarter: row['number'] as int,
        start: (surah: row['surah'] as int, ayah: row['ayah'] as int),
        page: row['page'] as int,
      ),
  ];

  @override
  Future<List<Ayah>> search(String query, {int limit = 100}) async {
    final folded = foldArabic(query);
    if (folded.length < 2) return const [];
    return [
      for (final row in (await _quran).select(
        r"SELECT * FROM ayah WHERE search LIKE ? ESCAPE '\' "
        'ORDER BY id LIMIT ?',
        [likePattern(folded), limit],
      ))
        _ayah(row),
    ];
  }

  @override
  Future<Map<AyahRef, int>> letterCounts() async => {
    for (final row in (await _quran).select(
      "SELECT surah, ayah, length(replace(search, ' ', '')) AS n FROM ayah",
    ))
      (surah: row['surah'] as int, ayah: row['ayah'] as int): row['n'] as int,
  };

  static Ayah _ayah(Row row) => Ayah(
    ref: (surah: row['surah'] as int, ayah: row['ayah'] as int),
    text: row['text'] as String,
    page: row['page'] as int,
    juz: ((row['quarter'] as int) - 1) ~/ 8 + 1,
  );

  @override
  Future<List<QuranBookmark>> bookmarks() async => [
    for (final row in _user.select(
      'SELECT * FROM bookmark ORDER BY created DESC',
    ))
      QuranBookmark(
        ref: (surah: row['surah'] as int, ayah: row['ayah'] as int),
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created'] as int,
          isUtc: true,
        ),
      ),
  ];

  @override
  Future<void> addBookmark(QuranBookmark bookmark) async =>
      _user.execute('INSERT OR REPLACE INTO bookmark VALUES (?, ?, ?)', [
        bookmark.ref.surah,
        bookmark.ref.ayah,
        bookmark.createdAt.millisecondsSinceEpoch,
      ]);

  @override
  Future<void> removeBookmark(AyahRef ref) async => _user.execute(
    'DELETE FROM bookmark WHERE surah = ? AND ayah = ?',
    [ref.surah, ref.ayah],
  );

  @override
  Future<Readings> readings() async {
    final current = _user.select(
      "SELECT text FROM value WHERE key = 'quran.reading'",
    );
    return Readings(
      [
        for (final row in _user.select(
          'SELECT * FROM quran_reading ORDER BY reading',
        ))
          Reading.fromJson(
            row['reading'] as int,
            jsonDecode(row['json'] as String) as Map<String, Object?>,
          ),
      ],
      currentId: current.isEmpty
          ? null
          : int.parse(current.first['text'] as String),
    );
  }

  @override
  Future<void> saveReading(Reading reading) async => _store(reading);

  void _store(Reading reading) => _user.execute(
    'INSERT OR REPLACE INTO quran_reading VALUES (?, ?)',
    [reading.id, jsonEncode(reading.toJson())],
  );

  @override
  Future<void> chooseReading(int id) async => _user.execute(
    "INSERT OR REPLACE INTO value VALUES ('quran.reading', ?)",
    ['$id'],
  );

  @override
  Future<void> deleteReading(int id) async => _transaction(() {
    _user
      ..execute('DELETE FROM quran_reading WHERE reading = ?', [id])
      // Nothing has the id 0, but the day still counts its verses.
      ..execute(
        'UPDATE OR REPLACE quran_read SET reading = 0 WHERE reading = ?',
        [id],
      );
  });

  @override
  Future<Map<int, int>> readCounts() async => {
    for (final reading in (await readings()).all)
      reading.id:
          _user.select(
                'SELECT COUNT(*) AS n FROM (SELECT DISTINCT surah, ayah '
                'FROM quran_read WHERE reading = ? AND round = ?)',
                [reading.id, reading.round],
              ).first['n']
              as int,
  };

  @override
  Future<int> versesRead() async =>
      _user
              .select(
                'SELECT COUNT(*) AS n FROM (SELECT DISTINCT reading, round, '
                'surah, ayah FROM quran_read)',
              )
              .first['n']
          as int;

  @override
  Future<int> versesReadSince(CivilDate day) async =>
      _user.select(
            'SELECT COUNT(*) AS n FROM (SELECT DISTINCT surah, ayah '
            'FROM quran_read WHERE day >= ?)',
            ['$day'],
          ).first['n']
          as int;

  @override
  Future<ReadingProgress> progress(CivilDate day, Reading reading) async {
    Set<AyahRef> refs(String where, List<Object> values) => {
      for (final row in _user.select(
        'SELECT DISTINCT surah, ayah FROM quran_read WHERE $where',
        values,
      ))
        (surah: row['surah'] as int, ayah: row['ayah'] as int),
    };
    return ReadingProgress(
      round: reading.round,
      read: refs('reading = ? AND round = ?', [reading.id, reading.round]),
      today: refs('day = ?', ['$day']),
      goalDays: {
        for (final row in _user.select('SELECT day FROM quran_goal_day'))
          CivilDate.parse(row['day'] as String),
      },
    );
  }

  @override
  Future<void> saveRead(
    Reading reading,
    Iterable<AyahRef> refs, {
    required CivilDate day,
    required int round,
    required bool reachedGoal,
  }) async => _transaction(() {
    for (final ref in refs) {
      _user.execute('INSERT OR IGNORE INTO quran_read VALUES (?, ?, ?, ?, ?)', [
        reading.id,
        round,
        '$day',
        ref.surah,
        ref.ayah,
      ]);
    }
    if (reachedGoal) {
      _user.execute('INSERT OR IGNORE INTO quran_goal_day VALUES (?)', [
        '$day',
      ]);
    }
    _store(reading);
  });

  /// Runs all of [action], or none of it.
  void _transaction(void Function() action) {
    _user.execute('BEGIN IMMEDIATE');
    try {
      action();
      _user.execute('COMMIT');
    } on Object {
      _user.execute('ROLLBACK');
      rethrow;
    }
  }
}

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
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
  Future<AyahRef?> lastRead() async {
    final rows = _user.select(
      "SELECT text FROM value WHERE key = 'quran.lastRead'",
    );
    if (rows.isEmpty) return null;
    final [surah, ayah] = (rows.first['text'] as String)
        .split(':')
        .map(int.parse)
        .toList();
    return (surah: surah, ayah: ayah);
  }

  @override
  Future<void> saveLastRead(AyahRef ref) async => _user.execute(
    "INSERT OR REPLACE INTO value VALUES ('quran.lastRead', ?)",
    ['${ref.surah}:${ref.ayah}'],
  );

  @override
  Future<ReadingProgress> progress(CivilDate day) async {
    Set<AyahRef> refs(String where, Object value) => {
      for (final row in _user.select(
        'SELECT DISTINCT surah, ayah FROM quran_read WHERE $where = ?',
        [value],
      ))
        (surah: row['surah'] as int, ayah: row['ayah'] as int),
    };
    final rows = _user.select(
      "SELECT text FROM value WHERE key = 'quran.round'",
    );
    final round = rows.isEmpty ? 1 : int.parse(rows.first['text'] as String);
    return ReadingProgress(
      round: round,
      read: refs('round', round),
      today: refs('day', '$day'),
      goalDays: {
        for (final row in _user.select('SELECT day FROM quran_goal_day'))
          CivilDate.parse(row['day'] as String),
      },
    );
  }

  @override
  Future<void> saveRead(
    Iterable<AyahRef> refs, {
    required CivilDate day,
    required int round,
    required bool reachedGoal,
    required int nextRound,
  }) async {
    _user.execute('BEGIN IMMEDIATE');
    try {
      for (final ref in refs) {
        _user.execute('INSERT OR IGNORE INTO quran_read VALUES (?, ?, ?, ?)', [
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
      if (nextRound != round) {
        _user.execute(
          "INSERT OR REPLACE INTO value VALUES ('quran.round', ?)",
          ['$nextRound'],
        );
      }
      _user.execute('COMMIT');
    } on Object {
      _user.execute('ROLLBACK');
      rethrow;
    }
  }
}

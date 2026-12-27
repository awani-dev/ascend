import 'dart:convert';

import 'package:ascend/core/arabic.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:sqlite3/sqlite3.dart';

final class SqliteAthkarRepository implements AthkarRepository {
  const new(this._databases, this._user);

  final AssetDatabases _databases;
  final Database _user;

  static const _savedKey = 'athkar.saved';

  Future<Database> get _athkar => _databases.open('athkar.db');

  static const _categoryColumns =
      'c.id AS cid, c.ar AS car, c.en AS cen, '
      '(SELECT COUNT(*) FROM dhikr x WHERE x.category = c.id) AS total';

  @override
  Future<List<AthkarCategory>> categories() async => [
    for (final row in (await _athkar).select(
      'SELECT $_categoryColumns FROM category c ORDER BY c.position',
    ))
      _category(row),
  ];

  @override
  Future<List<Dhikr>> items(String categoryId) async => [
    for (final row in (await _athkar).select(
      'SELECT * FROM dhikr WHERE category = ? ORDER BY position',
      [categoryId],
    ))
      _dhikr(row),
  ];

  @override
  Future<List<DhikrSearchResult>> search(String query) async {
    final folded = foldArabic(query);
    if (folded.length < 2) return const [];
    final pattern = likePattern(folded);
    return [
      for (final row in (await _athkar).select(
        'SELECT d.*, $_categoryColumns FROM dhikr d '
        'JOIN category c ON c.id = d.category '
        r"WHERE d.search LIKE ?1 ESCAPE '\' "
        r"OR d.translation LIKE ?1 ESCAPE '\' "
        r"OR c.en LIKE ?1 ESCAPE '\' "
        'ORDER BY c.position, d.position LIMIT 100',
        [pattern],
      ))
        (category: _category(row), dhikr: _dhikr(row)),
    ];
  }

  static AthkarCategory _category(Row row) => AthkarCategory(
    id: row['cid'] as String,
    titleArabic: row['car'] as String,
    titleEnglish: row['cen'] as String,
    count: row['total'] as int,
  );

  static Dhikr _dhikr(Row row) => Dhikr(
    id: row['id'] as int,
    arabic: row['ar'] as String,
    repeat: row['repeat'] as int,
    source: row['source'] as String,
    sourceEnglish: row['source_en'] as String?,
    translation: row['translation'] as String?,
    transliteration: row['transliteration'] as String?,
    virtue: row['virtue'] as String?,
    virtueEnglish: row['virtue_en'] as String?,
    virtueIsNote: row['virtue_is_note'] == 1,
    prayers: {
      if (row['prayers'] case final String names)
        for (final name in names.split(' ')) Prayer.values.byName(name),
    },
    reference: switch (row['link']) {
      final String link => HadithReference(
        link,
        grade: HadithGrade.values.byName(row['grade'] as String),
        by: HadithScholar.values.byName(row['graded_by'] as String),
        isCompanion: row['companion'] == 1,
      ),
      _ => null,
    },
    verse: switch ((row['verse'] as String?)?.split(':')) {
      [final surah, final ayah] => (
        surah: int.parse(surah),
        ayah: int.parse(ayah),
      ),
      _ => null,
    },
  );

  @override
  Future<Map<int, int>> progress(String sessionKey) async => {
    for (final row in _user.select(
      'SELECT dhikr, count FROM athkar_progress WHERE session = ?',
      [sessionKey],
    ))
      row['dhikr'] as int: row['count'] as int,
  };

  @override
  Future<void> saveProgress(String sessionKey, int dhikrId, int count) async {
    final category = sessionKey.split('|').first;
    _user
      ..execute('INSERT OR REPLACE INTO athkar_progress VALUES (?, ?, ?)', [
        sessionKey,
        dhikrId,
        count,
      ])
      // Earlier days of the same set are finished with.
      ..execute(
        r"DELETE FROM athkar_progress WHERE session LIKE ? ESCAPE '\' "
        'AND session <> ?',
        [likePattern('$category|').substring(1), sessionKey],
      );
  }

  @override
  Future<List<String>> savedCategories() async {
    final ids = _user.value(_savedKey);
    return ids == null ? const [] : (jsonDecode(ids) as List<Object?>).cast();
  }

  @override
  Future<void> saveCategories(List<String> ids) async =>
      _user.setValue(_savedKey, jsonEncode(ids));

  @override
  Future<void> clearProgress(String sessionKey) async => _user.execute(
    'DELETE FROM athkar_progress WHERE session = ?',
    [sessionKey],
  );
}

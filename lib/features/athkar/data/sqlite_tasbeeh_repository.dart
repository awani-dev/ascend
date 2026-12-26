import 'dart:convert';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:sqlite3/sqlite3.dart';

/// Today's tasbeeh counts and the user's goals, as one JSON row.
final class SqliteTasbeehRepository implements TasbeehRepository {
  const new(this._db);
  final Database _db;

  static const _key = 'tasbeeh';

  @override
  Future<TasbeehCounts?> load() async {
    final text = _db.value(_key);
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return TasbeehCounts(
        day: CivilDate.parse(json['day']! as String),
        counts: Map<String, int>.from(json['counts']! as Map<String, Object?>),
        goals: Map<String, int>.from(json['goals']! as Map<String, Object?>),
        last: json['last'] as String?,
      );
    } on Object {
      // Counting has to go on, from the beginning.
      return null;
    }
  }

  @override
  Future<void> save(TasbeehCounts counts) async => _db.setValue(
    _key,
    jsonEncode({
      'day': '${counts.day}',
      'counts': counts.counts,
      'goals': counts.goals,
      'last': counts.last,
    }),
  );
}

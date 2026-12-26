import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:sqlite3/sqlite3.dart';

/// One row in the shared key-value table: `2026-12-22|yes`.
final class SqliteFastingRepository implements FastingRepository {
  const new(this._db);
  final Database _db;

  static const _key = 'fasting.latest';

  @override
  Future<FastingAnswer?> latest() async {
    final row = _db.select('SELECT text FROM value WHERE key = ?', [
      _key,
    ]).firstOrNull;
    if (row == null) return null;
    try {
      final [day, answer] = (row['text'] as String).split('|');
      return (day: CivilDate.parse(day), fasting: answer == 'yes');
    } on Object {
      // Alarms are planned with this. An answer for one day is not worth them.
      return null;
    }
  }

  @override
  Future<void> save(FastingAnswer answer) async => _db.execute(
    'INSERT OR REPLACE INTO value VALUES (?, ?)',
    [_key, '${answer.day}|${answer.fasting ? 'yes' : 'no'}'],
  );
}

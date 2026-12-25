import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/data/zad_rows.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_repository.dart';
import 'package:sqlite3/sqlite3.dart';

final class SqliteZadRepository implements ZadRepository {
  const new(this._db);
  final Database _db;

  @override
  Future<Hifz> hifz() async => Hifz([
    for (final row in _db.select(
      'SELECT surah, ayah, place, step, due, last, slips FROM hifz',
    ))
      ?tryReadHifz(row.values),
  ]);

  @override
  Future<void> save(Iterable<HifzAyah> ayahs) async =>
      _transaction(() => ayahs.forEach(_store));

  void _store(HifzAyah ayah) => _db.execute(
    'INSERT OR REPLACE INTO hifz(surah, ayah, place, step, due, last, slips) '
    'VALUES (?, ?, ?, ?, ?, ?, ?)',
    writeHifz(ayah),
  );

  @override
  Future<void> remove(Iterable<AyahRef> refs) async => _transaction(() {
    for (final ref in refs) {
      _db.execute('DELETE FROM hifz WHERE surah = ? AND ayah = ?', [
        ref.surah,
        ref.ayah,
      ]);
    }
  });

  @override
  Future<void> saveAnswer(HifzAyah after, HifzAnswer answer) async =>
      _transaction(() {
        _store(after);
        _db.execute(
          'INSERT INTO hifz_answer(day, surah, ayah, recall, seconds) '
          'VALUES (?, ?, ?, ?, ?)',
          [
            '${answer.day}',
            answer.ref.surah,
            answer.ref.ayah,
            answer.recall.name,
            answer.seconds,
          ],
        );
      });

  @override
  Future<List<HifzAnswer>> answers({CivilDate? day, int limit = 200}) async => [
    for (final row
        in day == null
            ? _db.select(
                'SELECT id, day, surah, ayah, recall, seconds '
                'FROM hifz_answer ORDER BY id DESC LIMIT ?',
                [limit],
              )
            : _db.select(
                'SELECT id, day, surah, ayah, recall, seconds '
                'FROM hifz_answer WHERE day = ? ORDER BY id DESC',
                ['$day'],
              ))
      ?tryReadAnswer(row.values),
  ];

  @override
  Future<ZadDays> days() async {
    final steps = <CivilDate, Set<ZadStep>>{};
    for (final row in _db.select('SELECT day, step FROM zad_day')) {
      if (tryReadStep(row.values) case (:final day, :final step)?) {
        (steps[day] ??= {}).add(step);
      }
    }
    return ZadDays(
      steps: steps,
      goalDays: {
        for (final row in _db.select('SELECT day FROM quran_goal_day'))
          ?tryReadDate(row['day']),
      },
      pauses: [
        for (final row in _db.select(
          'SELECT first, last FROM zad_pause ORDER BY first',
        ))
          ?tryReadPause(row.values),
      ],
    );
  }

  @override
  Future<void> finish(ZadStep step, CivilDate day) async => _db.execute(
    'INSERT OR IGNORE INTO zad_day(day, step) VALUES (?, ?)',
    ['$day', step.name],
  );

  @override
  Future<void> pause(ZadPause pause) async => _db.execute(
    'INSERT OR REPLACE INTO zad_pause(first, last) VALUES (?, ?)',
    ['${pause.first}', pause.last?.toString()],
  );

  @override
  Future<void> resume(CivilDate day) async => _transaction(
    () => _db
      ..execute('DELETE FROM zad_pause WHERE first = ?', ['$day'])
      ..execute(
        'UPDATE zad_pause SET last = ? '
        'WHERE first < ? AND (last IS NULL OR last >= ?)',
        ['${day.addDays(-1)}', '$day', '$day'],
      ),
  );

  /// Runs all of [action], or none of it.
  void _transaction(void Function() action) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      action();
      _db.execute('COMMIT');
    } on Object {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/data/sqlite_tasbeeh_repository.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('tasbeeh', () {
    test('the ring has a part for each phrase', () {
      final prayer = tasbeehList.first;
      List<double> after(int count) =>
          TasbeehCounts(day: CivilDate(2026, 3, 10))
              .withCount(prayer, count)
              .phraseFractions(prayer);
      expect(after(0), [0, 0, 0, 0]);
      expect(after(33), [1, 0, 0, 0]);
      expect(after(66 + 11), [1, 1, closeTo(1 / 3, 0.001), 0]);
      expect(after(100), [1, 1, 1, 1]);
      expect(after(101), [closeTo(1 / 33, 0.001), 0, 0, 0]);
      final free = tasbeehList.firstWhere((t) => t.narratedTotal == null);
      final counts = TasbeehCounts(day: CivilDate(2026, 3, 10));
      expect(counts.withCount(free, 7).phraseFractions(free), isEmpty);
      expect(
        counts.withCount(free, 5).withGoal(free, 10).phraseFractions(free),
        [0.5],
      );
    });

    Tasbeeh item(String id) => tasbeehList.firstWhere((t) => t.id == id);

    test('every text names al-Bukhari or Muslim', () {
      expect(
        tasbeehList.map((t) => t.id).toSet(),
        hasLength(tasbeehList.length),
      );
      for (final t in tasbeehList) {
        expect(t.source.en, matches('Bukhari|Muslim'), reason: t.id);
        // The same narration numbers in each language.
        List<String> numbers(String s) =>
            RegExp(r'\d+').allMatches(s).map((m) => m[0]!).toList();
        expect(numbers(t.source.ar), numbers(t.source.en), reason: t.id);
        expect(numbers(t.source.fr), numbers(t.source.en), reason: t.id);
      }
    });

    test('after prayer it moves through 33, 33, 33 and one', () {
      final after = item('afterPrayer');
      expect(after.narratedTotal, 100);
      expect(after.at(32).step, after.steps[0]);
      expect(after.at(33), (step: after.steps[1], done: 0));
      expect(after.at(99), (step: after.steps[3], done: 0));
      expect(after.at(100), (step: after.steps[3], done: 1));
      expect(item('beforeSleep').narratedTotal, 100);
    });

    test('counts are kept for the day, goals for longer', () async {
      final repository = SqliteTasbeehRepository(openInMemoryUserDatabase());
      expect(await repository.load(), isNull);
      final day = CivilDate(2026, 3, 10);
      final free = item('hawqala');
      await repository.save(
        TasbeehCounts(day: day).withCount(free, 12).withGoal(free, 50),
      );
      final stored = (await repository.load())!;
      expect(stored.on(day).of(free), 12);
      expect(stored.on(day.addDays(1)).of(free), 0);
      expect(stored.on(day.addDays(1)).roundOf(free), 50);
      expect(stored.withGoal(free, null).roundOf(free), isNull);
      expect(stored.withCount(free, -1).of(free), 0);
    });
  });

  test('texts left out by the audit are not in the app', () {
    List<Object?> list(String name) =>
        jsonDecode(File('tool/sources/athkar/$name').readAsStringSync())
            as List<Object?>;
    final audit = jsonDecode(
      File('tool/sources/athkar/authenticity.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final removed = (audit['remove']! as Map<String, Object?>).keys.toSet();
    final texts = {
      for (final item in list('seen-ar.json').cast<Map<String, Object?>>())
        'seen/${item['order']}': (item['content']! as String).trim(),
      for (final chapter in list('hisn.json').cast<Map<String, Object?>>())
        for (final item
            in (chapter['items']! as List<Object?>)
                .cast<Map<String, Object?>>())
          '${chapter['id']}/${item['id']}': (item['ar']! as String).trim(),
    };
    expect(texts.keys, containsAll(removed));
    final db = sqlite3.open('assets/data/athkar.db', mode: OpenMode.readOnly);
    addTearDown(db.close);
    final shipped = {
      for (final row in db.select('SELECT ar FROM dhikr')) row['ar'] as String,
    };
    for (final key in removed) {
      expect(shipped, isNot(contains(texts[key])), reason: key);
    }
  });
}

import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<String> words(String text) => [
    for (final word in wordsOf(text)) text.substring(word.start, word.end),
  ];

  test('signs stay with their word', () {
    expect(words('قُلْ هُوَ ٱللَّهُ أَحَدٌ'), hasLength(4));
    // A pause belongs to the word before, a new quarter to the one after.
    expect(words('رَيْبَ ۛ فِيهِ'), ['رَيْبَ ۛ', 'فِيهِ']);
    expect(words('۞ إِنَّ ٱللَّهَ'), ['۞ إِنَّ', 'ٱللَّهَ']);
    expect(words('صٓ ۚ وَٱلْقُرْءَانِ'), ['صٓ ۚ', 'وَٱلْقُرْءَانِ']);
  });

  test('the words of every verse are its whole text', () async {
    final directory = Directory.systemTemp.createTempSync('ascend_words');
    final assets = AssetDatabases(directory);
    final user = openInMemoryUserDatabase();
    final quran = SqliteQuranRepository(assets, user);
    var verses = 0;
    for (final segment in await quran.segments()) {
      for (final ayah in await quran.ayahs(segment)) {
        final body = ayah.layoutParts.body;
        final found = wordsOf(body);
        expect(found, isNotEmpty, reason: '${ayah.ref}');
        expect(found.first.start, 0, reason: '${ayah.ref}');
        expect(found.last.end, body.length, reason: '${ayah.ref}');
        for (var i = 1; i < found.length; i++) {
          expect(
            body.substring(found[i - 1].end, found[i].start),
            ' ',
            reason: '${ayah.ref}',
          );
        }
        verses++;
      }
    }
    expect(verses, 6236);
    user.close();
    (await assets.open('quran.db')).close();
    directory.deleteSync(recursive: true);
  });

  test('short verses are learned in fewer steps', () {
    expect(LearnStage.of(9, joins: true), LearnStage.values);
    expect(
      LearnStage.of(9, joins: false),
      LearnStage.values.where((stage) => stage != LearnStage.joined),
    );
    expect(LearnStage.of(2, joins: false), [
      LearnStage.read,
      LearnStage.firstWord,
      LearnStage.memory,
    ]);
    expect(LearnStage.of(1, joins: true), [
      LearnStage.read,
      LearnStage.memory,
      LearnStage.joined,
    ]);
  });

  test('each step covers more', () {
    expect(LearnStage.read.covers(5), isEmpty);
    expect(LearnStage.everyOther.covers(5), {1, 3});
    expect(LearnStage.firstWord.covers(5), {1, 2, 3, 4});
    expect(LearnStage.memory.covers(3), {0, 1, 2});
    expect(LearnStage.joined.covers(3), {0, 1, 2});
  });

  test('verses that follow each other are one range', () {
    expect(
      rangesOf([
        (surah: 67, ayah: 3),
        (surah: 67, ayah: 1),
        (surah: 67, ayah: 2),
        (surah: 67, ayah: 9),
        (surah: 66, ayah: 12),
      ]),
      [
        (surah: 66, first: 12, last: 12),
        (surah: 67, first: 1, last: 3),
        (surah: 67, first: 9, last: 9),
      ],
    );
    expect(rangesOf([]), isEmpty);
  });
}

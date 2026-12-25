import 'package:ascend/features/quran/domain/quran.dart';

/// Where a word lies in a text, with the marks that belong to it.
typedef WordRange = ({int start, int end});

/// The sign of a new quarter stands before the word it belongs to. Every other
/// sign that stands alone, such as a pause, comes after its word.
const _quarterSign = '\u06DE';

bool _hasLetter(String text) => text.runes.any(
  (rune) =>
      (rune >= 0x0621 && rune <= 0x064A && rune != 0x0640) || rune == 0x0671,
);

/// The words of [text]. Between two of them is only a space.
List<WordRange> wordsOf(String text) {
  final words = <WordRange>[];
  int? signAt;
  var start = 0;
  for (final part in text.split(' ')) {
    final end = start + part.length;
    if (_hasLetter(part)) {
      words.add((start: signAt ?? start, end: end));
      signAt = null;
    } else if (part == _quarterSign || words.isEmpty) {
      signAt ??= start;
    } else {
      words.last = (start: words.last.start, end: end);
    }
    start = end + 1;
  }
  return words;
}

/// The steps in which a new verse is learned.
enum LearnStage {
  read,
  everyOther,
  firstWord,
  memory,

  /// Together with the verse before it, as joining them is the hard part.
  joined;

  /// The steps for a verse of [words] words. The shortest ones have fewer,
  /// because some steps would be the same.
  static List<LearnStage> of(int words, {required bool joins}) => [
    read,
    if (words > 2) everyOther,
    if (words > 1) firstWord,
    memory,
    if (joins) joined,
  ];

  /// The numbers of the words to cover, out of [words].
  Set<int> covers(int words) => {
    for (var word = 0; word < words; word++)
      if (switch (this) {
        read => false,
        everyOther => word.isOdd,
        firstWord => word > 0,
        memory || joined => true,
      })
        word,
  };
}

/// Verses that follow each other in one surah.
typedef AyahRange = ({int surah, int first, int last});

/// [refs] without gaps in as few ranges as possible, in the order of the Quran.
List<AyahRange> rangesOf(Iterable<AyahRef> refs) {
  final ranges = <AyahRange>[];
  for (final ref in refs.toList()..sort(compareAyahs)) {
    final last = ranges.lastOrNull;
    if (last != null && last.surah == ref.surah && last.last >= ref.ayah - 1) {
      ranges.last = (surah: ref.surah, first: last.first, last: ref.ayah);
    } else {
      ranges.add((surah: ref.surah, first: ref.ayah, last: ref.ayah));
    }
  }
  return ranges;
}

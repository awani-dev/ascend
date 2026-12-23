import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:ascend/features/settings/domain/fonts.dart';

final class Surah {
  const new({
    required this.number,
    required this.nameArabic,
    required this.nameLatin,
    required this.meaning,
    required this.ayahCount,
    required this.isMeccan,
  });

  final int number;
  final String nameArabic;
  final String nameLatin;
  final String meaning;
  final int ayahCount;
  final bool isMeccan;
}

typedef AyahRef = ({int surah, int ayah});

/// Verse text exactly as published by Tanzil. Never modify [text].
final class Ayah {
  const new({
    required this.ref,
    required this.text,
    required this.page,
    required this.juz,
  });

  final AyahRef ref;
  final String text;
  final int page;
  final int juz;

  static const _noBasmala = {1, 9};

  /// Tanzil prefixes the basmala to the first verse of most surahs. This
  /// splits it off for layout only; the two parts rejoin to [text].
  ({String? basmala, String body}) get layoutParts {
    if (ref.ayah != 1 || _noBasmala.contains(ref.surah)) {
      return (basmala: null, body: text);
    }
    var cut = -1;
    for (var word = 0; word < 4; word++) {
      cut = text.indexOf(' ', cut + 1);
      if (cut < 0) return (basmala: null, body: text);
    }
    return (basmala: text.substring(0, cut), body: text.substring(cut + 1));
  }
}

/// A run of verses from one surah on one page: the lazy-loading unit.
typedef QuranSegment = ({int surah, int page, int firstAyah, int lastAyah});

/// The start of a juz (every eighth quarter) or of a hizb quarter.
typedef QuranDivision = ({int quarter, AyahRef start, int page});

final class QuranBookmark {
  const new({required this.ref, required this.createdAt});
  final AyahRef ref;
  final DateTime createdAt;
}

extension QuranPages on List<QuranSegment> {
  int indexOfAyah(AyahRef ref) => indexWhere(
    (s) =>
        s.surah == ref.surah &&
        s.firstAyah <= ref.ayah &&
        s.lastAyah >= ref.ayah,
  );

  int pageOf(AyahRef ref) => this[indexOfAyah(ref)].page;
}

extension QuranJuz on List<QuranDivision> {
  /// The juz that [ref] is in, from 1 to 30.
  int juzOf(AyahRef ref) {
    final next = indexWhere(
      (q) =>
          q.start.surah > ref.surah ||
          (q.start.surah == ref.surah && q.start.ayah > ref.ayah),
    );
    return ((next < 0 ? length : next) - 1) ~/ 8 + 1;
  }
}

abstract interface class QuranRepository {
  Future<List<Surah>> surahs();
  Future<List<QuranSegment>> segments();
  Future<List<Ayah>> ayahs(QuranSegment segment);

  /// All 240 hizb quarters. Quarter 1, 9, 17… begins a juz.
  Future<List<QuranDivision>> quarters();
  Future<List<Ayah>> search(String query, {int limit = 100});

  Future<List<QuranBookmark>> bookmarks();
  Future<void> addBookmark(QuranBookmark bookmark);
  Future<void> removeBookmark(AyahRef ref);

  Future<Readings> readings();

  /// Adds [reading], or replaces the one with its id.
  Future<void> saveReading(Reading reading);

  /// Makes [id] the reading that goes on next time.
  Future<void> chooseReading(int id);

  /// The verses read in it still belong to their days.
  Future<void> deleteReading(int id);

  /// How many verses were read in the current round of every reading, by id.
  Future<Map<int, int>> readCounts();

  /// What was read in the current round of [reading], and on [day] in all.
  Future<ReadingProgress> progress(CivilDate day, Reading reading);

  /// Records [refs] as read on [day] in [round], and stores [reading] as it is
  /// afterwards.
  Future<void> saveRead(
    Reading reading,
    Iterable<AyahRef> refs, {
    required CivilDate day,
    required int round,
    required bool reachedGoal,
  });
}

/// One verse to a page, running text, or verses below each other.
enum QuranLayout { ayah, flowing, verses }

/// The colours of the reading page.
enum QuranPage { app, sepia, night }

final class QuranSettings {
  const new({
    this.fontSize = defaultFontSize,
    this.font = QuranFont.amiriQuran,
    this.keepAwake = true,
    this.resume = true,
    this.layout = QuranLayout.ayah,
    this.page = QuranPage.app,
    this.dailyGoal = defaultDailyGoal,
  });

  factory fromJson(Map<String, Object?> json) => QuranSettings(
    fontSize: (json['fontSize']! as num).toDouble().clamp(
      minFontSize,
      maxFontSize,
    ),
    font: QuranFont.values.byName(json['font']! as String),
    keepAwake: json['keepAwake']! as bool,
    resume: json['resume']! as bool,
    // Saved as layout before verse by verse existed. That value is left
    // behind, so everyone starts with the new way of reading.
    layout: QuranLayout.values.byName(json['view'] as String? ?? 'ayah'),
    page: QuranPage.values.byName(json['page'] as String? ?? 'app'),
    dailyGoal: (json['dailyGoal'] as int? ?? defaultDailyGoal).clamp(
      0,
      maxDailyGoal,
    ),
  );

  static const double minFontSize = 20;
  static const double maxFontSize = 52;
  static const double defaultFontSize = 28;
  static const defaultDailyGoal = 10;
  static const maxDailyGoal = 200;

  final double fontSize;
  final QuranFont font;
  final bool keepAwake;
  final bool resume;
  final QuranLayout layout;
  final QuranPage page;

  /// Verses to read each day. 0 is no goal.
  final int dailyGoal;

  QuranSettings copyWith({
    double? fontSize,
    QuranFont? font,
    bool? keepAwake,
    bool? resume,
    QuranLayout? layout,
    QuranPage? page,
    int? dailyGoal,
  }) => QuranSettings(
    fontSize: fontSize ?? this.fontSize,
    font: font ?? this.font,
    keepAwake: keepAwake ?? this.keepAwake,
    resume: resume ?? this.resume,
    layout: layout ?? this.layout,
    page: page ?? this.page,
    dailyGoal: dailyGoal ?? this.dailyGoal,
  );

  Map<String, Object?> toJson() => {
    'fontSize': fontSize,
    'font': font.name,
    'keepAwake': keepAwake,
    'resume': resume,
    'view': layout.name,
    'page': page.name,
    'dailyGoal': dailyGoal,
  };
}

/// Folds Arabic text for search only. The result is never displayed.
String foldArabic(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final folded = switch (rune) {
      // Harakat, Quranic annotation marks, dagger alef and tatweel.
      >= 0x0610 && <= 0x061A ||
      >= 0x064B && <= 0x065F ||
      >= 0x06D6 && <= 0x06ED ||
      0x0670 ||
      0x0640 => null,
      0x0622 || 0x0623 || 0x0625 || 0x0671 => 0x0627, // Alef forms.
      0x0649 => 0x064A, // Alef maksura.
      0x0629 => 0x0647, // Ta marbuta.
      0x0624 => 0x0648,
      0x0626 => 0x064A,
      _ => rune,
    };
    if (folded != null) buffer.writeCharCode(folded);
  }
  return buffer.toString().trim().toLowerCase();
}

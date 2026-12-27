import 'package:ascend/features/settings/domain/appearance_settings.dart';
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

extension AyahTotal on List<Surah> {
  int get ayahTotal => fold(0, (sum, surah) => sum + surah.ayahCount);
}

typedef AyahRef = ({int surah, int ayah});

/// In the order of the Quran.
int compareAyahs(AyahRef a, AyahRef b) =>
    a.surah != b.surah ? a.surah - b.surah : a.ayah - b.ayah;

/// Verse text exactly as published by Tanzil. Never modify [text].
final class Ayah {
  const new({
    required this.ref,
    required this.text,
    required this.page,
    required this.juz,
    required this.meanings,
    required this.footnotes,
  });

  final AyahRef ref;
  final String text;
  final int page;
  final int juz;

  /// Exactly as published, too.
  final Map<QuranMeaning, String> meanings;

  /// Those of the English. Empty for most verses.
  final String footnotes;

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
  /// The first verse of each juz, or none while the quarters are not there.
  List<AyahRef> get juzStarts => length == 240
      ? [for (var i = 0; i < 30; i++) this[i * 8].start]
      : const [];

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

/// What a verse means: two short commentaries in Arabic, and English. All are
/// from QuranEnc.com, which asks for the publisher and the version.
enum QuranMeaning {
  english('Noor International Center', 'مركز نور إنترناشونال', '1.1.2'),
  muyassar(
    'King Fahd Quran Complex',
    'مجمع الملك فهد لطباعة المصحف الشريف',
    '1.0.1',
  ),
  mukhtasar(
    'Tafsir Center for Quranic Studies',
    'مركز تفسير للدراسات القرآنية',
    '1.0.0',
  );

  new(this.publisher, this.publisherArabic, this.version);

  final String publisher;
  final String publisherArabic;
  final String version;
}

/// One verse to a page, running text, or verses below each other.
enum QuranLayout { ayah, flowing, verses }

/// The colours of the reading page.
enum QuranPage { app, sepia, night }

final class QuranSettings {
  const new({
    this.fontSize = defaultFontSize,
    this.belowSize = AppearanceSettings.defaultBelowSize,
    this.font = QuranFont.amiriQuran,
    this.keepAwake = true,
    this.resume = true,
    this.layout = QuranLayout.ayah,
    this.page = QuranPage.app,
    this.dailyGoal = defaultDailyGoal,
    this.meaning,
  });

  factory fromJson(Map<String, Object?> json) => QuranSettings(
    fontSize: (json['fontSize']! as num).toDouble().clamp(
      minFontSize,
      maxFontSize,
    ),
    belowSize: AppearanceSettings.belowSizeFrom(json),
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
    meaning: QuranMeaning.values.asNameMap()[json['meaning']],
  );

  static const double minFontSize = 20;
  static const double maxFontSize = 52;
  static const double defaultFontSize = 28;
  static const defaultDailyGoal = 10;
  static const maxDailyGoal = 200;

  final double fontSize;

  /// Percent of the normal size of the translation and the commentaries.
  final int belowSize;
  final QuranFont font;
  final bool keepAwake;
  final bool resume;
  final QuranLayout layout;
  final QuranPage page;

  /// Verses to read each day. 0 is no goal.
  final int dailyGoal;

  /// The one read last. Null until one was picked.
  final QuranMeaning? meaning;

  QuranSettings copyWith({
    double? fontSize,
    int? belowSize,
    QuranFont? font,
    bool? keepAwake,
    bool? resume,
    QuranLayout? layout,
    QuranPage? page,
    int? dailyGoal,
    QuranMeaning? meaning,
  }) => QuranSettings(
    fontSize: fontSize ?? this.fontSize,
    belowSize: belowSize ?? this.belowSize,
    font: font ?? this.font,
    keepAwake: keepAwake ?? this.keepAwake,
    resume: resume ?? this.resume,
    layout: layout ?? this.layout,
    page: page ?? this.page,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    meaning: meaning ?? this.meaning,
  );

  Map<String, Object?> toJson() => {
    'fontSize': fontSize,
    'belowSize': belowSize,
    'font': font.name,
    'keepAwake': keepAwake,
    'resume': resume,
    'view': layout.name,
    'page': page.name,
    'dailyGoal': dailyGoal,
    'meaning': meaning?.name,
  };
}

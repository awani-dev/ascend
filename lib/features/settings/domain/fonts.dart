/// Fonts that come with the app. All are under the SIL Open Font License.
///
/// A test checks that each one has every character of the texts it is offered
/// for, so a new font must pass it before it is added here.
library;

/// A font the user can pick.
abstract interface class AppFont {
  /// The family declared in the pubspec, or null for the phone's own font.
  String? get family;

  /// The font's own name, the same in every language.
  String? get label;

  /// Makes fonts look the same size: some draw smaller letters than others.
  double get scale;
}

/// Signs of the Uthmani text, quoted in some athkar and commentaries, that
/// several fonts cannot draw.
const _quranSigns = '\u06D6\u06D7\u06DA\u06DD\u06DF\u06E1\u06E2\u06E5\u06E6';

/// For athkar and other Arabic texts apart from the Quran.
enum ArabicFont implements AppFont {
  amiri('Amiri', 'Amiri'),
  scheherazade('ScheherazadeNew', 'Scheherazade New'),
  notoNaskh('NotoNaskhArabic', 'Noto Naskh Arabic', scale: 0.94),
  lateef('Lateef', 'Lateef', scale: 1.22),
  harmattan('Harmattan', 'Harmattan', scale: 1.06),
  cairo('Cairo', 'Cairo', scale: 0.88, lacks: _quranSigns),
  markazi('MarkaziText', 'Markazi Text', scale: 1.1, lacks: _quranSigns),
  notoKufi('NotoKufiArabic', 'Noto Kufi Arabic', scale: 0.84),
  plex('IBMPlexSansArabic', 'IBM Plex Sans Arabic', scale: 0.9),
  tajawal('Tajawal', 'Tajawal', scale: 0.94, lacks: '$_quranSigns\u0671\u06F1'),
  arefRuqaa('ArefRuqaa', 'Aref Ruqaa', lacks: _quranSigns);

  new(this.family, this.label, {this.scale = 1, this.lacks = ''});

  @override
  final String family;
  @override
  final String label;
  @override
  final double scale;

  /// What this font cannot draw.
  final String lacks;

  /// This font, or the default for a text this one cannot draw completely.
  /// Letters from two fonts would not join.
  ArabicFont forText(String text) =>
      lacks.runes.any(text.runes.contains) ? amiri : this;
}

/// For the Quran. Only fonts with every sign of the Uthmani text.
enum QuranFont implements AppFont {
  amiriQuran('AmiriQuran', 'Amiri Quran'),
  scheherazade('ScheherazadeNew', 'Scheherazade New'),
  notoNaskh('NotoNaskhArabic', 'Noto Naskh Arabic', scale: 0.94);

  new(this.family, this.label, {this.scale = 1});

  @override
  final String family;
  @override
  final String label;
  @override
  final double scale;
}

/// For menus, translations and everything else.
enum InterfaceFont implements AppFont {
  system(null, null),
  figtree('Figtree', 'Figtree'),
  atkinson('AtkinsonHyperlegible', 'Atkinson Hyperlegible', hasTurkish: false),
  lora('Lora', 'Lora'),
  cairo('Cairo', 'Cairo'),
  inter('Inter', 'Inter'),
  nunito('Nunito', 'Nunito'),
  lexend('Lexend', 'Lexend'),
  tajawal('Tajawal', 'Tajawal', hasTurkish: false),
  notoKufi('NotoKufiArabic', 'Noto Kufi Arabic');

  new(this.family, this.label, {this.hasTurkish = true});

  @override
  final String? family;
  @override
  final String? label;
  @override
  double get scale => 1;

  /// Whether it has ğ, ş and İ.
  final bool hasTurkish;

  /// This font, or the phone's own for a language with letters it lacks. Two
  /// fonts within one word look like a mistake.
  InterfaceFont forLanguage(String code) =>
      hasTurkish || code != 'tr' ? this : system;

  /// This font, or the phone's own if it lacks letters such as ḥ and ʿ, which
  /// the translation of the Quran has.
  InterfaceFont get forTranslation => switch (this) {
    inter || nunito || lexend => this,
    _ => system,
  };
}

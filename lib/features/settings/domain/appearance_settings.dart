import 'package:ascend/features/settings/domain/fonts.dart';

enum AppThemeMode { system, light, dark }

/// What can stand under the Arabic of a text.
enum Words {
  translation,
  transliteration,
  reward;

  /// The Quran has only the first.
  List<TextPlace> get places =>
      this == translation ? TextPlace.values : TextPlace.ofAthkar;
}

enum TextPlace {
  quran,
  athkar,
  counter;

  static const ofAthkar = [athkar, counter];
}

final class AppearanceSettings {
  const new({
    this.themeMode = AppThemeMode.system,
    this.pureBlack = true,
    this.dynamicColor = true,
    this.seedColor = defaultSeed,
    this.athkarFontSize = defaultAthkarFont,
    this.words = const {},
    this.belowSize = defaultBelowSize,
    this.arabicFont = ArabicFont.amiri,
    this.interfaceFont = InterfaceFont.system,
    this.animationSpeed = 100,
    this.progressThickness = 100,
  });

  factory fromJson(Map<String, Object?> json) => AppearanceSettings(
    themeMode: AppThemeMode.values.byName(json['themeMode']! as String),
    pureBlack: json['pureBlack']! as bool,
    dynamicColor: json['dynamicColor']! as bool,
    seedColor: json['seedColor']! as int,
    athkarFontSize: (json['athkarFontSize']! as num).toDouble().clamp(
      minAthkarFont,
      maxAthkarFont,
    ),
    words: _wordsFrom(json),
    belowSize: belowSizeFrom(json),
    arabicFont: ArabicFont.values.byName(json['arabicFont']! as String),
    interfaceFont: InterfaceFont.values.byName(
      json['interfaceFont']! as String,
    ),
    animationSpeed: (json['animationSpeed']! as int).clamp(
      minAnimationSpeed,
      maxAnimationSpeed,
    ),
    progressThickness: (json['progressThickness']! as int).clamp(
      minThickness,
      maxThickness,
    ),
  );

  /// Missing in settings saved before it could be chosen.
  static int belowSizeFrom(Map<String, Object?> json) =>
      (json['belowSize'] as int? ?? defaultBelowSize).clamp(
        minBelowSize,
        maxBelowSize,
      );

  static Map<(Words, TextPlace), bool> _wordsFrom(Map<String, Object?> json) {
    final saved = json['words'] as Map<String, Object?>? ?? const {};
    // Before there were places, one choice counted for the whole app.
    final before = {
      Words.translation: json['showsTranslation'],
      Words.transliteration: json['showsTransliteration'],
    };
    return {
      for (final words in Words.values)
        for (final place in words.places)
          if (saved['${words.name}.${place.name}'] ?? before[words]
              case final bool isShown)
            (words, place): isShown,
    };
  }

  static const defaultSeed = 0xFF2C6E63;

  /// The accent without a hue: black on light pages, white on dark ones.
  static const monochromeSeed = 0xFF000000;
  static const double minAthkarFont = 18;
  static const double maxAthkarFont = 44;
  static const double defaultAthkarFont = 26;
  static const minBelowSize = 80;
  static const maxBelowSize = 200;
  static const defaultBelowSize = 100;
  static const minAnimationSpeed = 50;
  static const maxAnimationSpeed = 200;
  static const minThickness = 50;
  static const maxThickness = 160;

  final AppThemeMode themeMode;
  final bool pureBlack;
  final bool dynamicColor;

  /// ARGB value; the domain does not know about UI colour types.
  final int seedColor;

  final double athkarFontSize;

  /// What the user chose to see under the Arabic or not. What is missing here
  /// depends on the language.
  final Map<(Words, TextPlace), bool> words;

  /// Percent of the normal size of [words] under athkar and counters. The
  /// Quran has its own.
  final int belowSize;
  final ArabicFont arabicFont;
  final InterfaceFont interfaceFont;

  /// Percent of the normal speed; higher is faster.
  final int animationSpeed;

  /// Percent of the normal thickness of progress rings and bars.
  final int progressThickness;

  AppearanceSettings copyWith({
    AppThemeMode? themeMode,
    bool? pureBlack,
    bool? dynamicColor,
    int? seedColor,
    double? athkarFontSize,
    Map<(Words, TextPlace), bool>? words,
    int? belowSize,
    ArabicFont? arabicFont,
    InterfaceFont? interfaceFont,
    int? animationSpeed,
    int? progressThickness,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    pureBlack: pureBlack ?? this.pureBlack,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    seedColor: seedColor ?? this.seedColor,
    athkarFontSize: athkarFontSize ?? this.athkarFontSize,
    words: words ?? this.words,
    belowSize: belowSize ?? this.belowSize,
    arabicFont: arabicFont ?? this.arabicFont,
    interfaceFont: interfaceFont ?? this.interfaceFont,
    animationSpeed: animationSpeed ?? this.animationSpeed,
    progressThickness: progressThickness ?? this.progressThickness,
  );

  /// With [words] shown or hidden at [places].
  AppearanceSettings show(
    Words words,
    List<TextPlace> places, {
    required bool isShown,
  }) => copyWith(
    words: {...this.words, for (final place in places) (words, place): isShown},
  );

  /// With the words that [other] has at [place].
  AppearanceSettings withWordsOf(AppearanceSettings other, TextPlace place) =>
      copyWith(
        words: {
          for (final MapEntry(:key, :value) in words.entries)
            if (key.$2 != place) key: value,
          for (final MapEntry(:key, :value) in other.words.entries)
            if (key.$2 == place) key: value,
        },
      );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'pureBlack': pureBlack,
    'dynamicColor': dynamicColor,
    'seedColor': seedColor,
    'athkarFontSize': athkarFontSize,
    'words': {
      for (final MapEntry(key: (words, place), value: isShown) in words.entries)
        '${words.name}.${place.name}': isShown,
    },
    'belowSize': belowSize,
    'arabicFont': arabicFont.name,
    'interfaceFont': interfaceFont.name,
    'animationSpeed': animationSpeed,
    'progressThickness': progressThickness,
  };
}

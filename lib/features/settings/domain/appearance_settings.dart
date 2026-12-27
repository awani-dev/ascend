import 'package:ascend/features/settings/domain/fonts.dart';

enum AppThemeMode { system, light, dark }

final class AppearanceSettings {
  const new({
    this.themeMode = AppThemeMode.system,
    this.pureBlack = true,
    this.dynamicColor = true,
    this.seedColor = defaultSeed,
    this.athkarFontSize = defaultAthkarFont,
    this.showsTranslation,
    this.showsTransliteration,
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
    showsTranslation: json['showsTranslation'] as bool?,
    showsTransliteration: json['showsTransliteration'] as bool?,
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

  static const defaultSeed = 0xFF2C6E63;

  /// The accent without a hue: black on light pages, white on dark ones.
  static const monochromeSeed = 0xFF000000;
  static const double minAthkarFont = 18;
  static const double maxAthkarFont = 44;
  static const double defaultAthkarFont = 26;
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

  /// What stands under Arabic, in the whole app. Null until the user decides:
  /// it depends on the language then.
  final bool? showsTranslation;
  final bool? showsTransliteration;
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
    bool? showsTranslation,
    bool? showsTransliteration,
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
    showsTranslation: showsTranslation ?? this.showsTranslation,
    showsTransliteration: showsTransliteration ?? this.showsTransliteration,
    arabicFont: arabicFont ?? this.arabicFont,
    interfaceFont: interfaceFont ?? this.interfaceFont,
    animationSpeed: animationSpeed ?? this.animationSpeed,
    progressThickness: progressThickness ?? this.progressThickness,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'pureBlack': pureBlack,
    'dynamicColor': dynamicColor,
    'seedColor': seedColor,
    'athkarFontSize': athkarFontSize,
    'showsTranslation': showsTranslation,
    'showsTransliteration': showsTransliteration,
    'arabicFont': arabicFont.name,
    'interfaceFont': interfaceFont.name,
    'animationSpeed': animationSpeed,
    'progressThickness': progressThickness,
  };
}

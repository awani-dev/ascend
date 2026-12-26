import 'package:ascend/features/settings/domain/fonts.dart';

enum AppThemeMode { system, light, dark }

final class AppearanceSettings {
  const new({
    this.themeMode = AppThemeMode.system,
    this.pureBlack = true,
    this.dynamicColor = true,
    this.seedColor = defaultSeed,
    this.followsDay = false,
    this.athkarFontSize = defaultAthkarFont,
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
    followsDay: json['followsDay']! as bool,
    athkarFontSize: (json['athkarFontSize']! as num).toDouble().clamp(
      minAthkarFont,
      maxAthkarFont,
    ),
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

  /// Whether the time of day sets the accent instead of [seedColor].
  final bool followsDay;
  final double athkarFontSize;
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
    bool? followsDay,
    double? athkarFontSize,
    ArabicFont? arabicFont,
    InterfaceFont? interfaceFont,
    int? animationSpeed,
    int? progressThickness,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    pureBlack: pureBlack ?? this.pureBlack,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    seedColor: seedColor ?? this.seedColor,
    followsDay: followsDay ?? this.followsDay,
    athkarFontSize: athkarFontSize ?? this.athkarFontSize,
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
    'followsDay': followsDay,
    'athkarFontSize': athkarFontSize,
    'arabicFont': arabicFont.name,
    'interfaceFont': interfaceFont.name,
    'animationSpeed': animationSpeed,
    'progressThickness': progressThickness,
  };
}

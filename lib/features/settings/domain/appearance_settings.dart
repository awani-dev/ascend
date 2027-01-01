enum AppThemeMode { system, light, dark }

final class AppearanceSettings {
  const new({
    this.themeMode = AppThemeMode.system,
    this.pureBlack = true,
    this.dynamicColor = true,
    this.seedColor = defaultSeed,
    this.font,
    this.animationSpeed = 100,
  });

  factory fromJson(Map<String, Object?> json) => AppearanceSettings(
    themeMode: AppThemeMode.values.byName(json['themeMode']! as String),
    pureBlack: json['pureBlack']! as bool,
    dynamicColor: json['dynamicColor']! as bool,
    seedColor: json['seedColor']! as int,
    // Missing in settings saved before there were fonts of the user.
    font: json['font'] as String?,
    animationSpeed: (json['animationSpeed']! as int).clamp(
      minAnimationSpeed,
      maxAnimationSpeed,
    ),
  );

  static const defaultSeed = 0xFF2C6E63;

  /// The accent without a hue: black on light pages, white on dark ones.
  static const monochromeSeed = 0xFF000000;
  static const minAnimationSpeed = 50;
  static const maxAnimationSpeed = 200;

  final AppThemeMode themeMode;
  final bool pureBlack;
  final bool dynamicColor;

  /// ARGB value; the domain does not know about UI colour types.
  final int seedColor;

  /// The id of a font the user added, or null for the one of the app.
  final String? font;

  /// Percent of the normal speed; higher is faster.
  final int animationSpeed;

  AppearanceSettings copyWith({
    AppThemeMode? themeMode,
    bool? pureBlack,
    bool? dynamicColor,
    int? seedColor,
    String? Function()? font,
    int? animationSpeed,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    pureBlack: pureBlack ?? this.pureBlack,
    dynamicColor: dynamicColor ?? this.dynamicColor,
    seedColor: seedColor ?? this.seedColor,
    font: font == null ? this.font : font(),
    animationSpeed: animationSpeed ?? this.animationSpeed,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'pureBlack': pureBlack,
    'dynamicColor': dynamicColor,
    'seedColor': seedColor,
    'font': font,
    'animationSpeed': animationSpeed,
  };
}

/// Limits of the text size in the home screen widget, in sp.
abstract final class SurfaceText {
  static const min = 12;
  static const max = 26;
}

enum WidgetTheme { dark, light, accent }

/// How the home screen widget looks and what it shows.
final class WidgetSettings {
  const new({
    this.theme = WidgetTheme.dark,
    this.opacity = defaultOpacity,
    this.textSize = defaultTextSize,
    this.showCountdown = true,
    this.showHijri = true,
    this.showPlace = true,
    this.showPrayers = false,
  });

  factory fromJson(Map<String, Object?> json) => WidgetSettings(
    theme: WidgetTheme.values.byName(json['theme']! as String),
    opacity: (json['opacity']! as int).clamp(0, 100),
    textSize: (json['textSize']! as int).clamp(
      SurfaceText.min,
      SurfaceText.max,
    ),
    showCountdown: json['countdown']! as bool,
    showHijri: json['hijri']! as bool,
    showPlace: json['place']! as bool,
    showPrayers: json['prayers']! as bool,
  );

  static const defaultTextSize = 16;
  static const defaultOpacity = 95;

  final WidgetTheme theme;

  /// Background opacity in percent.
  final int opacity;
  final int textSize;
  final bool showCountdown;
  final bool showHijri;
  final bool showPlace;
  final bool showPrayers;

  WidgetSettings copyWith({
    WidgetTheme? theme,
    int? opacity,
    int? textSize,
    bool? showCountdown,
    bool? showHijri,
    bool? showPlace,
    bool? showPrayers,
  }) => WidgetSettings(
    theme: theme ?? this.theme,
    opacity: opacity ?? this.opacity,
    textSize: textSize ?? this.textSize,
    showCountdown: showCountdown ?? this.showCountdown,
    showHijri: showHijri ?? this.showHijri,
    showPlace: showPlace ?? this.showPlace,
    showPrayers: showPrayers ?? this.showPrayers,
  );

  Map<String, Object?> toJson() => {
    'theme': theme.name,
    'opacity': opacity,
    'textSize': textSize,
    'countdown': showCountdown,
    'hijri': showHijri,
    'place': showPlace,
    'prayers': showPrayers,
  };
}

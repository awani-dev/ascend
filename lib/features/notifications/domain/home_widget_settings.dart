/// The widgets that Ascend offers for the home screen.
enum HomeWidget { next, day }

/// [system] follows the light or dark mode and the colours of the phone.
enum HomeWidgetTheme { system, dark, light, accent }

/// How the home screen widgets look and what they show.
final class HomeWidgetSettings {
  const new({
    this.theme = HomeWidgetTheme.system,
    this.opacity = defaultOpacity,
    this.textSize = defaultTextSize,
    this.showCountdown = true,
    this.showHijri = true,
    this.showPlace = true,
    this.showPrayers = false,
  });

  factory fromJson(Map<String, Object?> json) => HomeWidgetSettings(
    theme: HomeWidgetTheme.values.byName(json['theme']! as String),
    opacity: (json['opacity']! as int).clamp(0, 100),
    textSize: (json['textSize']! as int).clamp(minTextSize, maxTextSize),
    showCountdown: json['countdown']! as bool,
    showHijri: json['hijri']! as bool,
    showPlace: json['place']! as bool,
    showPrayers: json['prayers']! as bool,
  );

  static const minTextSize = 12;
  static const maxTextSize = 26;
  static const defaultTextSize = 16;
  static const defaultOpacity = 95;

  final HomeWidgetTheme theme;

  /// Background opacity in percent.
  final int opacity;
  final int textSize;
  final bool showCountdown;
  final bool showHijri;
  final bool showPlace;
  final bool showPrayers;

  HomeWidgetSettings copyWith({
    HomeWidgetTheme? theme,
    int? opacity,
    int? textSize,
    bool? showCountdown,
    bool? showHijri,
    bool? showPlace,
    bool? showPrayers,
  }) => HomeWidgetSettings(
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

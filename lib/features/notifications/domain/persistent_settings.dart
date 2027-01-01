final class PersistentSettings {
  const new({
    this.enabled = true,
    this.expanded = true,
    this.showOnLockScreen = true,
    this.showHijri = true,
    this.showPlace = true,
    this.showSunrise = true,
    this.showCountdown = true,
    this.showMoon = true,
  });

  factory fromJson(Map<String, Object?> json) => PersistentSettings(
    enabled: json['enabled']! as bool,
    expanded: json['expanded']! as bool,
    showOnLockScreen: json['lockScreen']! as bool,
    // Missing in settings saved by earlier versions.
    showHijri: json['hijri'] as bool? ?? true,
    showPlace: json['place'] as bool? ?? true,
    showSunrise: json['sunrise'] as bool? ?? true,
    showCountdown: json['countdown'] as bool? ?? true,
    showMoon: json['moon'] as bool? ?? true,
  );

  final bool enabled;
  final bool expanded;
  final bool showOnLockScreen;
  final bool showHijri;
  final bool showPlace;
  final bool showSunrise;

  /// The time left, live. Without it only the time of the prayer shows.
  final bool showCountdown;

  /// Tonight's moon beside the Hijri date.
  final bool showMoon;

  PersistentSettings copyWith({
    bool? enabled,
    bool? expanded,
    bool? showOnLockScreen,
    bool? showHijri,
    bool? showPlace,
    bool? showSunrise,
    bool? showCountdown,
    bool? showMoon,
  }) => PersistentSettings(
    enabled: enabled ?? this.enabled,
    expanded: expanded ?? this.expanded,
    showOnLockScreen: showOnLockScreen ?? this.showOnLockScreen,
    showHijri: showHijri ?? this.showHijri,
    showPlace: showPlace ?? this.showPlace,
    showSunrise: showSunrise ?? this.showSunrise,
    showCountdown: showCountdown ?? this.showCountdown,
    showMoon: showMoon ?? this.showMoon,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'expanded': expanded,
    'lockScreen': showOnLockScreen,
    'hijri': showHijri,
    'place': showPlace,
    'sunrise': showSunrise,
    'countdown': showCountdown,
    'moon': showMoon,
  };
}

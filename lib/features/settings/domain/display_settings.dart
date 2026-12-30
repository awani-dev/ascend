enum AppLanguage {
  arabic('ar', 'العربية', isRightToLeft: true),
  english('en', 'English'),
  french('fr', 'Français'),
  spanish('es', 'Español'),
  portuguese('pt', 'Português'),
  german('de', 'Deutsch'),
  turkish('tr', 'Türkçe'),
  indonesian('id', 'Bahasa Indonesia'),
  russian('ru', 'Русский'),
  urdu('ur', 'اردو', isRightToLeft: true),
  bengali('bn', 'বাংলা'),
  hindi('hi', 'हिन्दी'),
  chinese('zh', '简体中文');

  new(this.code, this.nativeName, {this.isRightToLeft = false});
  final String code;
  final String nativeName;
  final bool isRightToLeft;

  static AppLanguage fromCode(String code) =>
      values.firstWhere((l) => l.code == code, orElse: () => english);
}

/// How times of day are written: as on the phone, 3:30 PM or 15:30.
enum ClockFormat { system, twelveHours, twentyFourHours }

final class DisplaySettings {
  const new({
    this.language = AppLanguage.english,
    this.clock = ClockFormat.system,
    this.arabicDigits = false,
    this.firstWeekday = DateTime.saturday,
    this.showsOtherTimes = true,
    this.showsAllTimesInSky = true,
  });

  factory fromJson(Map<String, Object?> json) => DisplaySettings(
    language: AppLanguage.values.byName(json['language']! as String),
    clock: ClockFormat.values.byName(json['clock']! as String),
    arabicDigits: json['arabicDigits']! as bool,
    firstWeekday: (json['firstWeekday']! as int).clamp(1, 7),
    // Missing in settings saved before they could be hidden.
    showsOtherTimes: json['showsOtherTimes'] as bool? ?? true,
    // Missing before it was on by default, with fewer times.
    showsAllTimesInSky: json['allTimesInSky'] as bool? ?? true,
  );

  final AppLanguage language;
  final ClockFormat clock;
  final bool arabicDigits;
  final int firstWeekday;

  /// Whether the page of the day has sunrise, Duha, midnight and the last
  /// third.
  final bool showsOtherTimes;

  /// On the way of the sun on home, beside the five prayers.
  final bool showsAllTimesInSky;

  /// The seven days in the order of the user's week.
  List<int> get weekdays => [
    for (var i = 0; i < 7; i++) (firstWeekday - 1 + i) % 7 + 1,
  ];

  DisplaySettings copyWith({
    AppLanguage? language,
    ClockFormat? clock,
    bool? arabicDigits,
    int? firstWeekday,
    bool? showsOtherTimes,
    bool? showsAllTimesInSky,
  }) => DisplaySettings(
    language: language ?? this.language,
    clock: clock ?? this.clock,
    arabicDigits: arabicDigits ?? this.arabicDigits,
    firstWeekday: firstWeekday ?? this.firstWeekday,
    showsOtherTimes: showsOtherTimes ?? this.showsOtherTimes,
    showsAllTimesInSky: showsAllTimesInSky ?? this.showsAllTimesInSky,
  );

  Map<String, Object?> toJson() => {
    'language': language.name,
    'clock': clock.name,
    'arabicDigits': arabicDigits,
    'firstWeekday': firstWeekday,
    'showsOtherTimes': showsOtherTimes,
    'allTimesInSky': showsAllTimesInSky,
  };
}

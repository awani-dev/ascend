import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/domain/settings_migration.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';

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

enum AppThemeMode { system, light, dark }

/// How times of day are written: as on the phone, 3:30 PM or 15:30.
enum ClockFormat { system, twelveHours, twentyFourHours }

final class DisplaySettings {
  const new({
    this.language = AppLanguage.english,
    this.clock = ClockFormat.system,
    this.arabicDigits = false,
    this.firstWeekday = DateTime.saturday,
  });

  factory fromJson(Map<String, Object?> json) => DisplaySettings(
    language: AppLanguage.values.byName(json['language']! as String),
    clock: ClockFormat.values.byName(json['clock']! as String),
    arabicDigits: json['arabicDigits']! as bool,
    firstWeekday: (json['firstWeekday']! as int).clamp(1, 7),
  );

  final AppLanguage language;
  final ClockFormat clock;
  final bool arabicDigits;
  final int firstWeekday;

  /// The seven days in the order of the user's week.
  List<int> get weekdays => [
    for (var i = 0; i < 7; i++) (firstWeekday - 1 + i) % 7 + 1,
  ];

  DisplaySettings copyWith({
    AppLanguage? language,
    ClockFormat? clock,
    bool? arabicDigits,
    int? firstWeekday,
  }) => DisplaySettings(
    language: language ?? this.language,
    clock: clock ?? this.clock,
    arabicDigits: arabicDigits ?? this.arabicDigits,
    firstWeekday: firstWeekday ?? this.firstWeekday,
  );

  Map<String, Object?> toJson() => {
    'language': language.name,
    'clock': clock.name,
    'arabicDigits': arabicDigits,
    'firstWeekday': firstWeekday,
  };
}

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

/// Values given to newly created alarms, plus the shared volume settings.
final class AlarmDefaults {
  const new({
    this.soundId = 'dawn',
    this.snooze = const Minutes(9),
    this.challenge = DismissChallenge.none,
    this.rampSeconds = 30,
    this.volume = 100,
  });

  factory fromJson(Map<String, Object?> json) => AlarmDefaults(
    soundId: json['sound']! as String,
    snooze: Minutes((json['snooze']! as int).clamp(1, 60)),
    challenge: DismissChallenge.values.byName(json['challenge']! as String),
    rampSeconds: (json['ramp']! as int).clamp(0, 120),
    volume: (json['volume']! as int).clamp(minVolume, 100),
  );

  /// An alarm must never be set too quiet to hear.
  static const minVolume = 20;

  final String soundId;
  final Minutes snooze;
  final DismissChallenge challenge;
  final int rampSeconds;

  /// Percent of the phone's own alarm volume.
  final int volume;

  AlarmDefaults copyWith({
    String? soundId,
    Minutes? snooze,
    DismissChallenge? challenge,
    int? rampSeconds,
    int? volume,
  }) => AlarmDefaults(
    soundId: soundId ?? this.soundId,
    snooze: snooze ?? this.snooze,
    challenge: challenge ?? this.challenge,
    rampSeconds: rampSeconds ?? this.rampSeconds,
    volume: volume ?? this.volume,
  );

  Map<String, Object?> toJson() => {
    'sound': soundId,
    'snooze': snooze.value,
    'challenge': challenge.name,
    'ramp': rampSeconds,
    'volume': volume,
  };
}

/// The complete, immutable user configuration.
final class AppSettings {
  const new({
    this.onboarded = false,
    this.place,
    this.autoUpdateLocation = false,
    this.calculation = const CalculationSettings(),
    this.display = const DisplaySettings(),
    this.appearance = const AppearanceSettings(),
    this.notifications = const NotificationSettings(),
    this.alarmDefaults = const AlarmDefaults(),
    this.alarmOrder = const AlarmOrder(),
    this.athkar = const AthkarSettings(),
    this.quran = const QuranSettings(),
    this.zad = const ZadSettings(),
    this.hijri = const HijriSettings(),
    this.fasting = const FastingSettings(),
    this.widget = const HomeWidgetSettings(),
    this.doNotDisturb = const DoNotDisturbSettings(),
    this.customSounds = const {},
  });

  /// Throws on malformed input; use [tryParse] for untrusted files.
  factory fromJson(Map<String, Object?> json) =>
      AppSettings._parts(json, <T>(_, read, _) => read());

  /// Reads each part with [part], which decides what happens when it cannot be
  /// read: its name, how to read it, and what to use in its place.
  factory _parts(
    Map<String, Object?> json,
    T Function<T>(String name, T Function() read, T fallback) part,
  ) {
    T section<T>(
      String name,
      T Function(Map<String, Object?>) read,
      T fallback, {
      bool isNew = false,
    }) =>
        // Missing in settings saved by earlier versions.
        isNew && !json.containsKey(name)
        ? fallback
        : part(name, () => read(json[name]! as Map<String, Object?>), fallback);
    return AppSettings(
      // Someone who has settings has been through the welcome pages.
      onboarded: part('onboarded', () => json['onboarded']! as bool, true),
      place: part(
        placePart,
        () => switch (json[placePart]) {
          final Map<String, Object?> place => Place.fromJson(place),
          _ => null,
        },
        null,
      ),
      autoUpdateLocation: part(
        'autoUpdateLocation',
        () => json['autoUpdateLocation']! as bool,
        false,
      ),
      calculation: section(
        'calculation',
        CalculationSettings.fromJson,
        const CalculationSettings(),
      ),
      display: section(
        'display',
        DisplaySettings.fromJson,
        const DisplaySettings(),
      ),
      appearance: section(
        'appearance',
        AppearanceSettings.fromJson,
        const AppearanceSettings(),
      ),
      notifications: section(
        'notifications',
        NotificationSettings.fromJson,
        const NotificationSettings(),
      ),
      alarmDefaults: section(
        'alarmDefaults',
        AlarmDefaults.fromJson,
        const AlarmDefaults(),
      ),
      athkar: section(
        'athkar',
        AthkarSettings.fromJson,
        const AthkarSettings(),
      ),
      quran: section('quran', QuranSettings.fromJson, const QuranSettings()),
      zad: section(
        'zad',
        ZadSettings.fromJson,
        const ZadSettings(),
        isNew: true,
      ),
      hijri: section('hijri', HijriSettings.fromJson, const HijriSettings()),
      alarmOrder: section(
        'alarmOrder',
        AlarmOrder.fromJson,
        const AlarmOrder(),
        isNew: true,
      ),
      fasting: section(
        'fasting',
        FastingSettings.fromJson,
        const FastingSettings(),
        isNew: true,
      ),
      widget: section(
        'widget',
        HomeWidgetSettings.fromJson,
        const HomeWidgetSettings(),
        isNew: true,
      ),
      doNotDisturb: section(
        'doNotDisturb',
        DoNotDisturbSettings.fromJson,
        const DoNotDisturbSettings(),
        isNew: true,
      ),
      customSounds: section(
        'customSounds',
        (sounds) => {
          for (final MapEntry(:key, :value) in sounds.entries)
            key: value! as String,
        },
        const {},
      ),
    );
  }

  static const schemaVersion = 6;

  /// The place in the saved settings. Without it nothing can be planned.
  static const placePart = 'place';

  /// Reads settings of this and every earlier version.
  static Result<AppSettings> tryParse(Object? json) {
    try {
      final current = migrateSettings(json! as Map<String, Object?>);
      if (current case {'schema': schemaVersion}) {
        return Ok(AppSettings.fromJson(current));
      }
    } on Object {
      // Casts and enum lookups fail with Errors on foreign files.
    }
    return const Err(InvalidSettingsFile());
  }

  /// Reads what it can when [tryParse] fails: one bad value costs its part and
  /// not the others. `lost` has the names of the parts that are back to their
  /// defaults, or only [placePart] and `all` when nothing could be read.
  static ({AppSettings settings, Set<String> lost}) recover(Object? json) {
    if (json is! Map<String, Object?>) {
      return (settings: const AppSettings(), lost: const {'all', placePart});
    }
    var current = json;
    try {
      current = migrateSettings(json);
    } on Object {
      // Its parts are then read as they are.
    }
    final lost = <String>{};
    final settings = AppSettings._parts(current, <T>(name, read, fallback) {
      try {
        return read();
      } on Object {
        lost.add(name);
        return fallback;
      }
    });
    return (settings: settings, lost: lost);
  }

  final bool onboarded;
  final Place? place;
  final bool autoUpdateLocation;
  final CalculationSettings calculation;
  final DisplaySettings display;
  final AppearanceSettings appearance;
  final NotificationSettings notifications;
  final AlarmDefaults alarmDefaults;
  final AlarmOrder alarmOrder;
  final AthkarSettings athkar;
  final QuranSettings quran;
  final ZadSettings zad;
  final HijriSettings hijri;
  final FastingSettings fasting;
  final HomeWidgetSettings widget;
  final DoNotDisturbSettings doNotDisturb;

  /// User-picked audio: sound id to display name.
  final Map<String, String> customSounds;

  /// Whether the full adhan is offered: there is a recording of the user's
  /// own, or it was chosen before one was needed.
  bool get offersAdhan =>
      customSounds.isNotEmpty ||
      [
        notifications.defaults,
        ...notifications.overrides.values,
      ].any((rule) => rule.delivery == ReminderDelivery.adhan);

  AppSettings copyWith({
    bool? onboarded,
    Place? place,
    bool? autoUpdateLocation,
    CalculationSettings? calculation,
    DisplaySettings? display,
    AppearanceSettings? appearance,
    NotificationSettings? notifications,
    AlarmDefaults? alarmDefaults,
    AlarmOrder? alarmOrder,
    AthkarSettings? athkar,
    QuranSettings? quran,
    ZadSettings? zad,
    HijriSettings? hijri,
    FastingSettings? fasting,
    HomeWidgetSettings? widget,
    DoNotDisturbSettings? doNotDisturb,
    Map<String, String>? customSounds,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    place: place ?? this.place,
    autoUpdateLocation: autoUpdateLocation ?? this.autoUpdateLocation,
    calculation: calculation ?? this.calculation,
    display: display ?? this.display,
    appearance: appearance ?? this.appearance,
    notifications: notifications ?? this.notifications,
    alarmDefaults: alarmDefaults ?? this.alarmDefaults,
    alarmOrder: alarmOrder ?? this.alarmOrder,
    athkar: athkar ?? this.athkar,
    quran: quran ?? this.quran,
    zad: zad ?? this.zad,
    hijri: hijri ?? this.hijri,
    fasting: fasting ?? this.fasting,
    widget: widget ?? this.widget,
    doNotDisturb: doNotDisturb ?? this.doNotDisturb,
    customSounds: customSounds ?? this.customSounds,
  );

  Map<String, Object?> toJson() => {
    'schema': schemaVersion,
    'onboarded': onboarded,
    'place': place?.toJson(),
    'autoUpdateLocation': autoUpdateLocation,
    'calculation': calculation.toJson(),
    'display': display.toJson(),
    'appearance': appearance.toJson(),
    'notifications': notifications.toJson(),
    'alarmDefaults': alarmDefaults.toJson(),
    'alarmOrder': alarmOrder.toJson(),
    'athkar': athkar.toJson(),
    'quran': quran.toJson(),
    'zad': zad.toJson(),
    'hijri': hijri.toJson(),
    'fasting': fasting.toJson(),
    'widget': widget.toJson(),
    'doNotDisturb': doNotDisturb.toJson(),
    'customSounds': customSounds,
  };
}

abstract interface class SettingsRepository {
  /// Never fails on damaged settings. See [lostParts].
  Future<AppSettings> load();

  /// The parts of the settings that could not be read, by the names of
  /// [AppSettings.recover], until [acknowledgeLoss].
  Future<Set<String>> lostParts();

  /// The user knows. A lost place stays on record, as the alarms that were
  /// planned for it must not be cancelled.
  Future<void> acknowledgeLoss();
  Future<void> save(AppSettings settings);
}

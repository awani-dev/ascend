import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/surfaces.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/domain/settings_migration.dart';

enum AppLanguage {
  arabic('ar', 'العربية', isRightToLeft: true),
  english('en', 'English'),
  french('fr', 'Français'),
  spanish('es', 'Español'),
  portuguese('pt', 'Português'),
  german('de', 'Deutsch'),
  turkish('tr', 'Türkçe'),
  indonesian('id', 'Bahasa Indonesia'),
  russian('ru', 'Русский', hasTitleFont: false),
  urdu('ur', 'اردو', isRightToLeft: true),
  bengali('bn', 'বাংলা', hasTitleFont: false),
  hindi('hi', 'हिन्दी', hasTitleFont: false),
  chinese('zh', '简体中文', hasTitleFont: false);

  new(
    this.code,
    this.nativeName, {
    this.isRightToLeft = false,
    this.hasTitleFont = true,
  });
  final String code;
  final String nativeName;
  final bool isRightToLeft;

  /// Whether the font of the titles has the letters of this language.
  final bool hasTitleFont;

  static AppLanguage fromCode(String code) =>
      values.firstWhere((l) => l.code == code, orElse: () => english);
}

enum AppThemeMode { system, light, dark }

final class DisplaySettings {
  const new({
    this.language = AppLanguage.english,
    this.use24Hour = true,
    this.arabicDigits = false,
    this.firstWeekday = DateTime.saturday,
  });

  factory fromJson(Map<String, Object?> json) => DisplaySettings(
    language: AppLanguage.values.byName(json['language']! as String),
    use24Hour: json['use24Hour']! as bool,
    arabicDigits: json['arabicDigits']! as bool,
    firstWeekday: (json['firstWeekday']! as int).clamp(1, 7),
  );

  final AppLanguage language;
  final bool use24Hour;
  final bool arabicDigits;
  final int firstWeekday;

  DisplaySettings copyWith({
    AppLanguage? language,
    bool? use24Hour,
    bool? arabicDigits,
    int? firstWeekday,
  }) => DisplaySettings(
    language: language ?? this.language,
    use24Hour: use24Hour ?? this.use24Hour,
    arabicDigits: arabicDigits ?? this.arabicDigits,
    firstWeekday: firstWeekday ?? this.firstWeekday,
  );

  Map<String, Object?> toJson() => {
    'language': language.name,
    'use24Hour': use24Hour,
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
    this.hijri = const HijriSettings(),
    this.fasting = const FastingSettings(),
    this.widget = const WidgetSettings(),
    this.doNotDisturb = const DoNotDisturbSettings(),
    this.customSounds = const {},
  });

  /// Throws on malformed input; use [tryParse] for untrusted files.
  factory fromJson(Map<String, Object?> json) {
    Map<String, Object?> section(String key) =>
        json[key]! as Map<String, Object?>;
    return AppSettings(
      onboarded: json['onboarded']! as bool,
      place: switch (json['place']) {
        final Map<String, Object?> place => Place.fromJson(place),
        _ => null,
      },
      autoUpdateLocation: json['autoUpdateLocation']! as bool,
      calculation: CalculationSettings.fromJson(section('calculation')),
      display: DisplaySettings.fromJson(section('display')),
      appearance: AppearanceSettings.fromJson(section('appearance')),
      notifications: NotificationSettings.fromJson(section('notifications')),
      alarmDefaults: AlarmDefaults.fromJson(section('alarmDefaults')),
      athkar: AthkarSettings.fromJson(section('athkar')),
      quran: QuranSettings.fromJson(section('quran')),
      hijri: HijriSettings.fromJson(section('hijri')),
      // Missing in settings saved by earlier versions.
      alarmOrder: json.containsKey('alarmOrder')
          ? AlarmOrder.fromJson(section('alarmOrder'))
          : const AlarmOrder(),
      fasting: json.containsKey('fasting')
          ? FastingSettings.fromJson(section('fasting'))
          : const FastingSettings(),
      widget: json.containsKey('widget')
          ? WidgetSettings.fromJson(section('widget'))
          : const WidgetSettings(),
      doNotDisturb: json.containsKey('doNotDisturb')
          ? DoNotDisturbSettings.fromJson(section('doNotDisturb'))
          : const DoNotDisturbSettings(),
      customSounds: {
        for (final MapEntry(:key, :value) in section('customSounds').entries)
          key: value! as String,
      },
    );
  }

  static const schemaVersion = 4;

  /// Reads settings of this and every earlier version.
  static Result<AppSettings> tryParse(Object? json) {
    try {
      final current = migrateSettings(json! as Map<String, Object?>);
      if (current case {'schema': schemaVersion}) {
        return Ok(AppSettings.fromJson(current));
      }
      // Casts and enum lookups fail with Errors on foreign files.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {}
    return const Err(InvalidSettingsFile());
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
  final HijriSettings hijri;
  final FastingSettings fasting;
  final WidgetSettings widget;
  final DoNotDisturbSettings doNotDisturb;

  /// User-picked audio: sound id to display name.
  final Map<String, String> customSounds;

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
    HijriSettings? hijri,
    FastingSettings? fasting,
    WidgetSettings? widget,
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
    'hijri': hijri.toJson(),
    'fasting': fasting.toJson(),
    'widget': widget.toJson(),
    'doNotDisturb': doNotDisturb.toJson(),
    'customSounds': customSounds,
  };
}

abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

import 'package:ascend/core/result.dart';
import 'package:ascend/features/alarms/domain/alarm_defaults.dart';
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
import 'package:ascend/features/prayer_times/domain/home_layout.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/domain/settings_migration.dart';
import 'package:ascend/features/support/domain/support_ask.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';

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
    this.home = const HomeLayout(),
    this.athkar = const AthkarSettings(),
    this.quran = const QuranSettings(),
    this.zad = const ZadSettings(),
    this.hijri = const HijriSettings(),
    this.fasting = const FastingSettings(),
    this.widget = const HomeWidgetSettings(),
    this.doNotDisturb = const DoNotDisturbSettings(),
    this.support = const SupportAsk(),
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
      home: section(
        'home',
        HomeLayout.fromJson,
        const HomeLayout(),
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
      support: section(
        'support',
        SupportAsk.fromJson,
        const SupportAsk(),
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
  final HomeLayout home;
  final AthkarSettings athkar;
  final QuranSettings quran;
  final ZadSettings zad;
  final HijriSettings hijri;
  final FastingSettings fasting;
  final HomeWidgetSettings widget;
  final DoNotDisturbSettings doNotDisturb;
  final SupportAsk support;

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
    HomeLayout? home,
    AthkarSettings? athkar,
    QuranSettings? quran,
    ZadSettings? zad,
    HijriSettings? hijri,
    FastingSettings? fasting,
    HomeWidgetSettings? widget,
    DoNotDisturbSettings? doNotDisturb,
    SupportAsk? support,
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
    home: home ?? this.home,
    athkar: athkar ?? this.athkar,
    quran: quran ?? this.quran,
    zad: zad ?? this.zad,
    hijri: hijri ?? this.hijri,
    fasting: fasting ?? this.fasting,
    widget: widget ?? this.widget,
    doNotDisturb: doNotDisturb ?? this.doNotDisturb,
    support: support ?? this.support,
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
    'home': home.toJson(),
    'athkar': athkar.toJson(),
    'quran': quran.toJson(),
    'zad': zad.toJson(),
    'hijri': hijri.toJson(),
    'fasting': fasting.toJson(),
    'widget': widget.toJson(),
    'doNotDisturb': doNotDisturb.toJson(),
    'support': support.toJson(),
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

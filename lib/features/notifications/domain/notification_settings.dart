import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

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

final class NotificationSettings {
  const new({
    this.enabled = true,
    this.persistent = const PersistentSettings(),
    this.defaults = const ReminderRule(),
    this.overrides = const {},
    this.extras = const {},
    this.quietHours,
    this.silenceAdhan = false,
    this.vibrateOnly = false,
    this.bells = const {},
    this.iqamaOffsets = const {},
    this.iqamaTimes = const {},
    this.hasJumuah = true,
    this.jumuahRule,
    this.jumuahAt,
    this.icon = NotificationIcon.moon,
    this.color = NotificationColor.amber,
    this.look = const ReminderLook(),
    this.adhanVolume = 100,
  });

  factory fromJson(Map<String, Object?> json) {
    final settings = NotificationSettings._read(json);
    final dhuhrAt = _minute(json['dhuhrAt']);
    if (dhuhrAt == null) return settings;
    // Only Dhuhr could have a fixed iqama once, and its reminders in advance
    // were counted to it. Those of Friday were not.
    final rule = settings.ruleFor(Prayer.dhuhr);
    return settings.copyWith(
      iqamaTimes: {Prayer.dhuhr: dhuhrAt},
      overrides: {
        ...settings.overrides,
        Prayer.dhuhr: rule.copyWith(before: const {}, beforeIqama: rule.before),
      },
      jumuahRule: () => settings.jumuahRule ?? rule,
    );
  }

  factory _read(Map<String, Object?> json) => NotificationSettings(
    enabled: json['enabled']! as bool,
    persistent: PersistentSettings.fromJson(
      json['persistent']! as Map<String, Object?>,
    ),
    defaults: ReminderRule.fromJson(json['defaults']! as Map<String, Object?>),
    overrides: {
      for (final MapEntry(:key, :value)
          in (json['overrides']! as Map<String, Object?>).entries)
        Prayer.values.byName(key): ReminderRule.fromJson(
          value! as Map<String, Object?>,
        ),
    },
    // Missing in settings saved by earlier versions.
    extras: {
      for (final MapEntry(:key, :value)
          in ((json['extras'] ?? const <String, Object?>{})
                  as Map<String, Object?>)
              .entries)
        ExtraTime.values.byName(key): ReminderRule.fromJson(
          value! as Map<String, Object?>,
        ),
    },
    quietHours: switch (json['quietHours']) {
      [final int start, final int end] => (
        start: MinuteOfDay(start),
        end: MinuteOfDay(end),
      ),
      _ => null,
    },
    silenceAdhan: json['silenceAdhan']! as bool,
    // Missing in settings saved by earlier versions.
    vibrateOnly: json['vibrateOnly'] as bool? ?? false,
    bells: {
      // Earlier versions could only mute.
      for (final key in json['mutes'] as List<Object?>? ?? const [])
        key! as String: BellMode.silent,
      for (final MapEntry(:key, :value)
          in (json['bells'] as Map<String, Object?>? ?? const {}).entries)
        key: BellMode.values.byName(value! as String),
    },
    iqamaOffsets: {
      for (final MapEntry(:key, :value)
          in (json['iqama']! as Map<String, Object?>).entries)
        Prayer.values.byName(key): value! as int,
    },
    // Missing in settings saved by earlier versions.
    iqamaTimes: {
      for (final MapEntry(:key, :value)
          in (json['iqamaAt'] as Map<String, Object?>? ?? const {}).entries)
        Prayer.values.byName(key): ?_minute(value),
    },
    // Missing in settings saved by earlier versions.
    hasJumuah: json['hasJumuah'] as bool? ?? true,
    jumuahRule: switch (json['jumuah']) {
      final Map<String, Object?> rule => ReminderRule.fromJson(rule),
      _ => null,
    },
    jumuahAt: _minute(json['jumuahAt']),
    icon: switch (json['icon']) {
      // Its name when the app icon was an arch.
      'arch' => NotificationIcon.app,
      final name => NotificationIcon.values.byName(name as String? ?? 'moon'),
    },
    color: NotificationColor.values.byName(json['color'] as String? ?? 'amber'),
    look: switch (json['look']) {
      final Map<String, Object?> look => ReminderLook.fromJson(look),
      _ => const ReminderLook(),
    },
    adhanVolume: (json['adhanVolume']! as int).clamp(minAdhanVolume, 100),
  );

  static MinuteOfDay? _minute(Object? json) =>
      json is int ? MinuteOfDay(json.clamp(0, 24 * 60 - 1)) : null;

  static const minAdhanVolume = 10;

  final bool enabled;
  final PersistentSettings persistent;
  final ReminderRule defaults;
  final Map<Prayer, ReminderRule> overrides;

  /// Rules for times that are not prayers. Missing means off.
  final Map<ExtraTime, ReminderRule> extras;
  final QuietHours? quietHours;

  /// Global "do not disturb": adhan reminders arrive silently.
  final bool silenceAdhan;

  /// Every reminder that would play a sound vibrates instead. The chosen
  /// sounds are kept for when it is turned off. Android only.
  final bool vibrateOnly;

  /// Bells that were changed for one day, by `yyyy-MM-dd|prayer`.
  final Map<String, BellMode> bells;

  /// When the prayer begins in the user's mosque: minutes from the adhan, or a
  /// time of the clock. Missing in both means that it is not known.
  final Map<Prayer, int> iqamaOffsets;
  final Map<Prayer, MinuteOfDay> iqamaTimes;

  /// Whether Dhuhr is Jumu'ah on Fridays. Off for whoever prays at home.
  final bool hasJumuah;

  /// Null while Jumu'ah has the reminders of Dhuhr.
  final ReminderRule? jumuahRule;

  /// The sermon on Friday.
  final MinuteOfDay? jumuahAt;

  /// Both for every notification. Android only.
  final NotificationIcon icon;
  final NotificationColor color;
  final ReminderLook look;

  /// Percent of the phone's own ringtone volume. Android only.
  final int adhanVolume;

  bool isJumuah(Prayer prayer, CivilDate day) =>
      hasJumuah && prayer.isJumuahOn(day.weekday);

  bool hasIqama(Prayer prayer) =>
      iqamaOffsets.containsKey(prayer) || iqamaTimes.containsKey(prayer);

  /// Sets when [prayer] begins in the mosque. Null in both forgets it.
  NotificationSettings withIqama(
    Prayer prayer, {
    int? offset,
    MinuteOfDay? time,
  }) => copyWith(
    iqamaOffsets: {
      ...{...iqamaOffsets}..remove(prayer),
      prayer: ?offset,
    },
    iqamaTimes: {
      ...{...iqamaTimes}..remove(prayer),
      prayer: ?time,
    },
  );

  /// When [prayer] begins in the mosque: the sermon on Friday, else the iqama.
  /// Null where it is not known.
  DateTime? congregation(
    Prayer prayer,
    PrayerDay day,
    PrayerSchedule schedule,
  ) {
    if (isJumuah(prayer, day.date)) {
      // Some mosques begin the sermon before midday.
      return switch (jumuahAt) {
        final minute? => schedule.instantAt(day.date, minute),
        null => null,
      };
    }
    return _iqamaByClock(prayer, day, schedule) ??
        switch (iqamaOffsets[prayer]) {
          final minutes? => day[prayer].add(Duration(minutes: minutes)),
          null => null,
        };
  }

  /// A fixed time counts only while the time of [prayer] lasts. The sun moves
  /// away from it over the year.
  DateTime? _iqamaByClock(
    Prayer prayer,
    PrayerDay day,
    PrayerSchedule schedule,
  ) {
    final minute = iqamaTimes[prayer];
    if (minute == null) return null;
    final start = day[prayer];
    final end = prayer == Prayer.isha
        ? start.add(const Duration(hours: 6))
        : day[Prayer.values[prayer.index + 1]];
    // Isha can begin before midnight and its iqama after it.
    for (final date in [day.date, day.date.addDays(1)]) {
      final at = schedule.instantAt(date, minute);
      if (!at.isBefore(start) && at.isBefore(end)) return at;
    }
    return null;
  }

  ReminderRule ruleFor(Prayer prayer) => overrides[prayer] ?? defaults;

  ReminderRule get _jumuahRule => jumuahRule ?? ruleFor(Prayer.dhuhr);

  /// The usual rule of [prayer] on [day], before any change of its bell.
  ReminderRule usualRule(CivilDate day, Prayer prayer) =>
      isJumuah(prayer, day) ? _jumuahRule : ruleFor(prayer);

  ReminderRule extraRule(ExtraTime time) =>
      extras[time] ?? const ReminderRule(enabled: false, before: {});

  /// Whether [time] has at least one reminder.
  bool hasReminder(ExtraTime time) => extraRule(time).triggers.isNotEmpty;

  BellMode extraBell(ExtraTime time) =>
      hasReminder(time) ? _bellModeOf(extraRule(time)) : BellMode.silent;

  /// Sets the bell of [time] for every day. Silent turns its reminders off.
  NotificationSettings withExtraBell(ExtraTime time, BellMode mode) {
    final rule = extraRule(time);
    final on = mode != BellMode.silent;
    final changed = rule.copyWith(
      enabled: on,
      delivery: on ? _deliveryFor(mode, rule.delivery) : null,
    );
    return copyWith(
      extras: {
        ...extras,
        // Turning it on must give a reminder, even if all were unticked.
        time: on && changed.triggers.isEmpty
            ? changed.copyWith(atTime: true)
            : changed,
      },
    );
  }

  static String _bellKey(CivilDate date, Prayer prayer) =>
      '$date|${prayer.name}';

  /// What the bell of [prayer] was changed to on [date], or null when it
  /// follows the settings.
  BellMode? changedBell(CivilDate date, Prayer prayer) =>
      bells[_bellKey(date, prayer)];

  BellMode bell(CivilDate date, Prayer prayer) =>
      changedBell(date, prayer) ?? _usualBell(date, prayer);

  BellMode _usualBell(CivilDate date, Prayer prayer) {
    final rule = usualRule(date, prayer);
    return _reminds(rule, date, prayer) ? _bellModeOf(rule) : BellMode.silent;
  }

  /// Sets the bell on [date] and forgets changes from before [today].
  NotificationSettings withBell(
    CivilDate date,
    Prayer prayer,
    BellMode mode, {
    required CivilDate today,
  }) => copyWith(
    bells:
        {
          for (final MapEntry(:key, :value) in bells.entries)
            if (key.split('|').first.compareTo('$today') >= 0) key: value,
          _bellKey(date, prayer): mode,
        }..removeWhere(
          // What the settings say anyway is no change, and follows them later.
          (key, mode) =>
              key == _bellKey(date, prayer) && mode == _usualBell(date, prayer),
        ),
  );

  /// The rule of [prayer] on [date], with its bell applied.
  ReminderRule ruleOn(CivilDate date, Prayer prayer) {
    final rule = usualRule(date, prayer);
    final mode = changedBell(date, prayer);
    if (mode == null) return rule;
    final changed = rule.copyWith(delivery: _deliveryFor(mode, rule.delivery));
    if (mode == BellMode.silent) return changed;
    // A bell that is turned on must bring a reminder.
    final on = changed.copyWith(enabled: true);
    return _reminds(on, date, prayer) ? on : on.copyWith(atTime: true);
  }

  /// Whether [rule] brings any reminder for [prayer] on [date]. Those before
  /// the iqama need one, and Friday has the sermon in its place.
  bool _reminds(ReminderRule rule, CivilDate date, Prayer prayer) =>
      rule.triggers.any(
        (trigger) =>
            trigger is! BeforeIqama ||
            hasIqama(prayer) && !isJumuah(prayer, date),
      );

  BellMode _bellModeOf(ReminderRule rule) =>
      BellMode.of(applied(rule.delivery));

  /// How [wanted] arrives once the switches for all reminders are applied. A
  /// bell that was [isChosen] for one day goes before the one for vibrating.
  ReminderDelivery applied(ReminderDelivery wanted, {bool isChosen = false}) =>
      switch (wanted) {
        ReminderDelivery.silent => wanted,
        ReminderDelivery.adhan when silenceAdhan => ReminderDelivery.silent,
        _ when vibrateOnly && !isChosen => ReminderDelivery.vibrate,
        _ => wanted,
      };

  /// The adhan stays the adhan while the bell is set to sound.
  ReminderDelivery _deliveryFor(BellMode mode, ReminderDelivery usual) =>
      switch (mode) {
        BellMode.silent => ReminderDelivery.silent,
        BellMode.vibrate => ReminderDelivery.vibrate,
        BellMode.sound when BellMode.of(usual) != BellMode.sound =>
          ReminderDelivery.standard,
        BellMode.sound when silenceAdhan => ReminderDelivery.standard,
        BellMode.sound => usual,
      };

  NotificationSettings copyWith({
    bool? enabled,
    PersistentSettings? persistent,
    ReminderRule? defaults,
    Map<Prayer, ReminderRule>? overrides,
    Map<ExtraTime, ReminderRule>? extras,
    QuietHours? Function()? quietHours,
    bool? silenceAdhan,
    bool? vibrateOnly,
    Map<String, BellMode>? bells,
    Map<Prayer, int>? iqamaOffsets,
    Map<Prayer, MinuteOfDay>? iqamaTimes,
    bool? hasJumuah,
    ReminderRule? Function()? jumuahRule,
    MinuteOfDay? Function()? jumuahAt,
    NotificationIcon? icon,
    NotificationColor? color,
    ReminderLook? look,
    int? adhanVolume,
  }) => NotificationSettings(
    enabled: enabled ?? this.enabled,
    persistent: persistent ?? this.persistent,
    defaults: defaults ?? this.defaults,
    overrides: overrides ?? this.overrides,
    extras: extras ?? this.extras,
    quietHours: quietHours == null ? this.quietHours : quietHours(),
    silenceAdhan: silenceAdhan ?? this.silenceAdhan,
    vibrateOnly: vibrateOnly ?? this.vibrateOnly,
    bells: bells ?? this.bells,
    iqamaOffsets: iqamaOffsets ?? this.iqamaOffsets,
    iqamaTimes: iqamaTimes ?? this.iqamaTimes,
    hasJumuah: hasJumuah ?? this.hasJumuah,
    jumuahRule: jumuahRule == null ? this.jumuahRule : jumuahRule(),
    jumuahAt: jumuahAt == null ? this.jumuahAt : jumuahAt(),
    icon: icon ?? this.icon,
    color: color ?? this.color,
    look: look ?? this.look,
    adhanVolume: adhanVolume ?? this.adhanVolume,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'persistent': persistent.toJson(),
    'defaults': defaults.toJson(),
    'overrides': {
      for (final MapEntry(:key, :value) in overrides.entries)
        key.name: value.toJson(),
    },
    'extras': {
      for (final MapEntry(:key, :value) in extras.entries)
        key.name: value.toJson(),
    },
    'quietHours': switch (quietHours) {
      (:final start, :final end) => [start.value, end.value],
      null => null,
    },
    'silenceAdhan': silenceAdhan,
    'vibrateOnly': vibrateOnly,
    'bells': {
      for (final MapEntry(:key, :value) in bells.entries) key: value.name,
    },
    'iqama': {
      for (final MapEntry(:key, :value) in iqamaOffsets.entries)
        key.name: value,
    },
    'iqamaAt': {
      for (final MapEntry(:key, :value) in iqamaTimes.entries)
        key.name: value.value,
    },
    'hasJumuah': hasJumuah,
    'jumuah': jumuahRule?.toJson(),
    'jumuahAt': jumuahAt?.value,
    'icon': icon.name,
    'color': color.name,
    'look': look.toJson(),
    'adhanVolume': adhanVolume,
  };
}

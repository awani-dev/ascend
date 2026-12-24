import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';

/// When a reminder fires relative to its prayer.
sealed class ReminderTrigger {
  const new();

  /// Stable text used to build unique schedule ids.
  String get key;
  DateTime resolve(DateTime prayerTime);

  @override
  bool operator ==(Object other) =>
      other is ReminderTrigger && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

final class BeforePrayer extends ReminderTrigger {
  const new(this.offset);
  final Minutes offset;

  @override
  String get key => 'b${offset.value}';

  @override
  DateTime resolve(DateTime prayerTime) => prayerTime.subtract(offset.duration);
}

final class AtPrayer extends ReminderTrigger {
  const new();

  @override
  String get key => 'at';

  @override
  DateTime resolve(DateTime prayerTime) => prayerTime;
}

final class AfterPrayer extends ReminderTrigger {
  const new(this.offset);
  final Minutes offset;

  @override
  String get key => 'a${offset.value}';

  @override
  DateTime resolve(DateTime prayerTime) => prayerTime.add(offset.duration);
}

enum ReminderDelivery { silent, vibrate, standard, adhan }

/// What the bell beside a time is set to.
enum BellMode {
  sound,
  vibrate,
  silent;

  static BellMode of(ReminderDelivery delivery) => switch (delivery) {
    ReminderDelivery.silent => silent,
    ReminderDelivery.vibrate => vibrate,
    ReminderDelivery.standard || ReminderDelivery.adhan => sound,
  };
}

/// How the phone vibrates for a reminder. Android only.
enum ReminderVibration {
  off,
  brief,
  normal,
  long,
  pulsing;

  /// A reminder that only vibrates cannot have it off.
  ReminderVibration get orNormal => this == off ? normal : this;
}

/// What one prayer's reminders look like.
final class ReminderRule {
  const new({
    this.enabled = true,
    this.before = const {15},
    this.atTime = true,
    this.after = const {},
    this.delivery = ReminderDelivery.standard,
    this.vibration = ReminderVibration.normal,
    this.soundId = 'chime',
  });

  factory fromJson(Map<String, Object?> json) => ReminderRule(
    enabled: json['enabled']! as bool,
    before: _offsets(json['before']),
    atTime: json['atTime']! as bool,
    after: _offsets(json['after']),
    delivery: ReminderDelivery.values.byName(json['delivery']! as String),
    // Missing in settings saved by earlier versions.
    vibration: ReminderVibration.values.byName(
      json['vibration'] as String? ?? 'normal',
    ),
    soundId: json['sound']! as String,
  );

  static Set<int> _offsets(Object? json) => {
    ...(json! as List<Object?>).cast<int>().where(
      (m) => m > 0 && m <= maxOffset,
    ),
  };

  static const maxOffset = 180;

  final bool enabled;

  /// Minutes before and after the prayer; several of each are allowed.
  final Set<int> before;
  final bool atTime;
  final Set<int> after;
  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;

  Iterable<ReminderTrigger> get triggers => [
    if (enabled) ...[
      for (final m in before) BeforePrayer(Minutes(m)),
      if (atTime) const AtPrayer(),
      for (final m in after) AfterPrayer(Minutes(m)),
    ],
  ];

  ReminderRule copyWith({
    bool? enabled,
    Set<int>? before,
    bool? atTime,
    Set<int>? after,
    ReminderDelivery? delivery,
    ReminderVibration? vibration,
    String? soundId,
  }) => ReminderRule(
    enabled: enabled ?? this.enabled,
    before: before ?? this.before,
    atTime: atTime ?? this.atTime,
    after: after ?? this.after,
    delivery: delivery ?? this.delivery,
    vibration: vibration ?? this.vibration,
    soundId: soundId ?? this.soundId,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'before': before.toList()..sort(),
    'atTime': atTime,
    'after': after.toList()..sort(),
    'delivery': delivery.name,
    'vibration': vibration.name,
    'sound': soundId,
  };
}

typedef QuietHours = ({MinuteOfDay start, MinuteOfDay end});

extension QuietHoursContains on QuietHours {
  /// Handles ranges that cross midnight, such as 22:00 to 04:00.
  bool contains(int minuteOfDay) => start.value <= end.value
      ? minuteOfDay >= start.value && minuteOfDay < end.value
      : minuteOfDay >= start.value || minuteOfDay < end.value;
}

/// The small icon of every notification.
enum NotificationIcon {
  /// Tonight's phase.
  moon,

  /// The sun or moon of the next prayer.
  prayer,

  /// The symbol of the app icon.
  app,
}

/// The accent of a notification: its icon, countdown and highlights.
enum NotificationColor { amber, accent, neutral }

/// What reminders show and how they behave. Everything but the two details
/// is Android only: iOS decides the rest itself.
final class ReminderLook {
  const new({
    this.countdown = true,
    this.showHijri = false,
    this.showPlace = false,
    this.popUp = true,
    this.onLockScreen = true,
    this.minutes = 0,
  });

  factory fromJson(Map<String, Object?> json) => ReminderLook(
    countdown: json['countdown']! as bool,
    showHijri: json['hijri']! as bool,
    showPlace: json['place']! as bool,
    popUp: json['popUp']! as bool,
    onLockScreen: json['lockScreen']! as bool,
    minutes: (json['minutes']! as int).clamp(0, maxMinutes),
  );

  static const maxMinutes = 120;

  /// The time left, live, on reminders in advance.
  final bool countdown;
  final bool showHijri;
  final bool showPlace;

  /// Whether reminders appear over other apps.
  final bool popUp;
  final bool onLockScreen;

  /// How long a reminder stays. 0 keeps it until it is dismissed.
  final int minutes;

  ReminderLook copyWith({
    bool? countdown,
    bool? showHijri,
    bool? showPlace,
    bool? popUp,
    bool? onLockScreen,
    int? minutes,
  }) => ReminderLook(
    countdown: countdown ?? this.countdown,
    showHijri: showHijri ?? this.showHijri,
    showPlace: showPlace ?? this.showPlace,
    popUp: popUp ?? this.popUp,
    onLockScreen: onLockScreen ?? this.onLockScreen,
    minutes: minutes ?? this.minutes,
  );

  Map<String, Object?> toJson() => {
    'countdown': countdown,
    'hijri': showHijri,
    'place': showPlace,
    'popUp': popUp,
    'lockScreen': onLockScreen,
    'minutes': minutes,
  };
}

final class PersistentSettings {
  const new({
    this.enabled = true,
    this.expanded = true,
    this.showOnLockScreen = true,
    this.showHijri = true,
    this.showPlace = true,
    this.showSunrise = true,
    this.showCountdown = true,
    this.showFasting = true,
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
    showFasting: json['fasting'] as bool? ?? true,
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

  /// During a fast, the time left until iftar.
  final bool showFasting;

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
    bool? showFasting,
    bool? showMoon,
  }) => PersistentSettings(
    enabled: enabled ?? this.enabled,
    expanded: expanded ?? this.expanded,
    showOnLockScreen: showOnLockScreen ?? this.showOnLockScreen,
    showHijri: showHijri ?? this.showHijri,
    showPlace: showPlace ?? this.showPlace,
    showSunrise: showSunrise ?? this.showSunrise,
    showCountdown: showCountdown ?? this.showCountdown,
    showFasting: showFasting ?? this.showFasting,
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
    'fasting': showFasting,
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
    this.icon = NotificationIcon.moon,
    this.color = NotificationColor.amber,
    this.look = const ReminderLook(),
    this.adhanVolume = 100,
  });

  factory fromJson(Map<String, Object?> json) => NotificationSettings(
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

  /// Minutes from adhan to iqama, by prayer. Missing means not shown.
  final Map<Prayer, int> iqamaOffsets;

  /// Both for every notification. Android only.
  final NotificationIcon icon;
  final NotificationColor color;
  final ReminderLook look;

  /// Percent of the phone's own ringtone volume. Android only.
  final int adhanVolume;

  ReminderRule ruleFor(Prayer prayer) => overrides[prayer] ?? defaults;

  ReminderRule extraRule(ExtraTime time) =>
      extras[time] ?? const ReminderRule(enabled: false, before: {});

  /// Whether [time] has at least one reminder.
  bool reminds(ExtraTime time) => extraRule(time).triggers.isNotEmpty;

  BellMode extraBell(ExtraTime time) =>
      reminds(time) ? _modeOf(extraRule(time)) : BellMode.silent;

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
      changedBell(date, prayer) ?? _usualBell(prayer);

  BellMode _usualBell(Prayer prayer) {
    final rule = ruleFor(prayer);
    return rule.triggers.isEmpty ? BellMode.silent : _modeOf(rule);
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
              key == _bellKey(date, prayer) && mode == _usualBell(prayer),
        ),
  );

  /// The rule of [prayer] on [date], with its bell applied.
  ReminderRule ruleOn(CivilDate date, Prayer prayer) {
    final rule = ruleFor(prayer);
    final mode = changedBell(date, prayer);
    if (mode == null) return rule;
    final changed = rule.copyWith(delivery: _deliveryFor(mode, rule.delivery));
    if (mode == BellMode.silent) return changed;
    // A bell that is turned on must bring a reminder.
    final on = changed.copyWith(enabled: true);
    return on.triggers.isEmpty ? on.copyWith(atTime: true) : on;
  }

  BellMode _modeOf(ReminderRule rule) => switch (rule.delivery) {
    ReminderDelivery.silent => BellMode.silent,
    ReminderDelivery.adhan when silenceAdhan => BellMode.silent,
    _ when vibrateOnly => BellMode.vibrate,
    final delivery => BellMode.of(delivery),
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
    'icon': icon.name,
    'color': color.name,
    'look': look.toJson(),
    'adhanVolume': adhanVolume,
  };
}

import 'package:ascend/core/time.dart';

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

/// Before the prayer begins in the mosque, where its iqama is known.
final class BeforeIqama extends ReminderTrigger {
  const new(this.offset);
  final Minutes offset;

  @override
  String get key => 'i${offset.value}';

  @override
  DateTime resolve(DateTime prayerTime) => prayerTime.subtract(offset.duration);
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
    this.beforeIqama = const {},
    this.delivery = ReminderDelivery.standard,
    this.vibration = ReminderVibration.normal,
    this.soundId = 'chime',
  });

  factory fromJson(Map<String, Object?> json) => ReminderRule(
    enabled: json['enabled']! as bool,
    before: _offsets(json['before']),
    atTime: json['atTime']! as bool,
    after: _offsets(json['after']),
    // Missing in settings saved by earlier versions.
    beforeIqama: _offsets(json['beforeIqama'] ?? const <Object?>[]),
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

  /// Minutes before the iqama, for prayers that have one.
  final Set<int> beforeIqama;
  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;

  Iterable<ReminderTrigger> get triggers => [
    if (enabled) ...[
      for (final m in before) BeforePrayer(Minutes(m)),
      if (atTime) const AtPrayer(),
      for (final m in after) AfterPrayer(Minutes(m)),
      for (final m in beforeIqama) BeforeIqama(Minutes(m)),
    ],
  ];

  ReminderRule copyWith({
    bool? enabled,
    Set<int>? before,
    bool? atTime,
    Set<int>? after,
    Set<int>? beforeIqama,
    ReminderDelivery? delivery,
    ReminderVibration? vibration,
    String? soundId,
  }) => ReminderRule(
    enabled: enabled ?? this.enabled,
    before: before ?? this.before,
    atTime: atTime ?? this.atTime,
    after: after ?? this.after,
    beforeIqama: beforeIqama ?? this.beforeIqama,
    delivery: delivery ?? this.delivery,
    vibration: vibration ?? this.vibration,
    soundId: soundId ?? this.soundId,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'before': before.toList()..sort(),
    'atTime': atTime,
    'after': after.toList()..sort(),
    'beforeIqama': beforeIqama.toList()..sort(),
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

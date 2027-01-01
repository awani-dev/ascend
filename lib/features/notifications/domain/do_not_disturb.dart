import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

/// What the phone still lets through while it is silenced.
enum DoNotDisturbExceptions {
  /// The people, apps and alarms chosen in the phone's own settings.
  phone,
  alarmsOnly,
}

/// A stretch of time in which the phone does not disturb.
typedef DoNotDisturbWindow = ({DateTime start, DateTime end});

/// Minutes from the adhan, or null to begin with the iqama, and how many of
/// them.
typedef SilenceTimes = ({int? start, int length});

/// Silences the phone during prayer. Android only: iOS lets no app do this.
final class DoNotDisturbSettings {
  const new({
    this.enabled = false,
    this.prayers = const {
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    },
    this.startAfter = defaultStart,
    this.length = defaultLength,
    this.own = const {},
    this.silencesJumuah = true,
    this.fridayStart = 0,
    this.fridayLength = defaultFridayLength,
    this.tarawihLength = 0,
    this.exceptions = DoNotDisturbExceptions.phone,
  });

  factory fromJson(Map<String, Object?> json) => DoNotDisturbSettings(
    enabled: json['enabled']! as bool,
    prayers: {
      for (final name in json['prayers']! as List<Object?>)
        Prayer.values.byName(name! as String),
    },
    startAfter: (json['start']! as int).clamp(0, maxStart),
    length: (json['length']! as int).clamp(minLength, maxLength),
    fridayLength: (json['friday']! as int).clamp(minLength, maxLength),
    // Missing in settings saved by earlier versions. Friday went with Dhuhr.
    own: {
      for (final MapEntry(:key, :value)
          in (json['own'] as Map<String, Object?>? ?? const {}).entries)
        if (value case [final int? start, final int length])
          Prayer.values.byName(key): (
            start: start?.clamp(0, maxStart),
            length: length.clamp(minLength, maxLength),
          ),
    },
    silencesJumuah:
        json['jumuah'] as bool? ??
        (json['prayers']! as List<Object?>).contains(Prayer.dhuhr.name),
    fridayStart: (json['fridayStart'] as int? ?? 0).clamp(0, maxStart),
    tarawihLength: (json['tarawih'] as int? ?? 0).clamp(0, maxTarawih),
    exceptions: DoNotDisturbExceptions.values.byName(
      json['exceptions']! as String,
    ),
  );

  static const defaultStart = 10;
  static const defaultLength = 20;
  static const defaultFridayLength = 60;
  static const maxStart = 60;
  static const minLength = 5;
  static const maxLength = 90;
  static const maxTarawih = 180;

  final bool enabled;
  final Set<Prayer> prayers;

  /// Minutes from the adhan, for prayers without an iqama time.
  final int startAfter;
  final int length;

  /// Prayers with times of their own.
  final Map<Prayer, SilenceTimes> own;

  final bool silencesJumuah;

  /// Minutes from the adhan, where the sermon has no fixed time.
  final int fridayStart;

  /// Includes the sermon.
  final int fridayLength;

  /// For Isha in Ramadan. 0 means as long as always.
  final int tarawihLength;
  final DoNotDisturbExceptions exceptions;

  /// Whether [prayer], or the sermon on Friday, silences the phone.
  bool silences(Prayer prayer, {bool isJumuah = false}) =>
      enabled && (isJumuah ? silencesJumuah : prayers.contains(prayer));

  /// Turns it on or off for one prayer. While all of them are off, it begins
  /// with this one alone.
  DoNotDisturbSettings withSilence(
    Prayer prayer, {
    required bool isOn,
    bool isJumuah = false,
  }) {
    final others = enabled ? prayers : const <Prayer>{};
    final chosen = isJumuah
        ? others
        : isOn
        ? {...others, prayer}
        : others.difference({prayer});
    final friday = isJumuah ? isOn : enabled && silencesJumuah;
    return copyWith(
      enabled: chosen.isNotEmpty || friday,
      prayers: chosen,
      silencesJumuah: friday,
    );
  }

  /// Turns it on or off for all. None chosen would silence nothing.
  DoNotDisturbSettings withEnabled({required bool isOn}) {
    final hasNone = prayers.isEmpty && !silencesJumuah;
    return copyWith(
      enabled: isOn,
      prayers: isOn && hasNone ? {...Prayer.obligatory} : null,
      silencesJumuah: isOn && hasNone ? true : null,
    );
  }

  /// The windows of one day. [congregation] says when the mosque begins, where
  /// that is known.
  Iterable<DoNotDisturbWindow> windows(
    PrayerDay day,
    DateTime? Function(Prayer) congregation, {
    required bool hasJumuah,
    required bool isRamadan,
  }) sync* {
    if (!enabled) return;
    for (final prayer in Prayer.obligatory) {
      final isJumuah = hasJumuah && prayer.isJumuahOn(day.date.weekday);
      if (!(isJumuah ? silencesJumuah : prayers.contains(prayer))) continue;
      final own = isJumuah ? null : this.own[prayer];
      final atMosque = own?.start == null ? congregation(prayer) : null;
      final start =
          atMosque ??
          day[prayer].add(
            Duration(
              minutes: isJumuah ? fridayStart : own?.start ?? startAfter,
            ),
          );
      final minutes = isJumuah
          ? fridayLength
          : prayer == Prayer.isha && isRamadan && tarawihLength > 0
          ? tarawihLength
          : own?.length ?? length;
      yield (start: start, end: start.add(Duration(minutes: minutes)));
    }
  }

  DoNotDisturbSettings copyWith({
    bool? enabled,
    Set<Prayer>? prayers,
    int? startAfter,
    int? length,
    Map<Prayer, SilenceTimes>? own,
    bool? silencesJumuah,
    int? fridayStart,
    int? fridayLength,
    int? tarawihLength,
    DoNotDisturbExceptions? exceptions,
  }) => DoNotDisturbSettings(
    enabled: enabled ?? this.enabled,
    prayers: prayers ?? this.prayers,
    startAfter: startAfter ?? this.startAfter,
    length: length ?? this.length,
    own: own ?? this.own,
    silencesJumuah: silencesJumuah ?? this.silencesJumuah,
    fridayStart: fridayStart ?? this.fridayStart,
    fridayLength: fridayLength ?? this.fridayLength,
    tarawihLength: tarawihLength ?? this.tarawihLength,
    exceptions: exceptions ?? this.exceptions,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'prayers': [
      for (final prayer in Prayer.obligatory)
        if (prayers.contains(prayer)) prayer.name,
    ],
    'start': startAfter,
    'length': length,
    'friday': fridayLength,
    'own': {
      for (final MapEntry(:key, :value) in own.entries)
        key.name: [value.start, value.length],
    },
    'jumuah': silencesJumuah,
    'fridayStart': fridayStart,
    'tarawih': tarawihLength,
    'exceptions': exceptions.name,
  };
}

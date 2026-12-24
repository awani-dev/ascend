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
    this.fridayLength = defaultFridayLength,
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

  final bool enabled;
  final Set<Prayer> prayers;

  /// Minutes from the adhan, for prayers without an iqama time.
  final int startAfter;
  final int length;

  /// For Dhuhr on Friday, which includes the sermon.
  final int fridayLength;
  final DoNotDisturbExceptions exceptions;

  /// The windows of one day. [iqama] holds minutes after the adhan.
  Iterable<DoNotDisturbWindow> windows(
    PrayerDay day,
    Map<Prayer, int> iqama,
  ) sync* {
    if (!enabled) return;
    for (final prayer in Prayer.obligatory) {
      if (!prayers.contains(prayer)) continue;
      final isFriday =
          prayer == Prayer.dhuhr && day.date.weekday == DateTime.friday;
      final start = day[prayer].add(
        // The Friday sermon begins at once.
        Duration(minutes: isFriday ? 0 : iqama[prayer] ?? startAfter),
      );
      yield (
        start: start,
        end: start.add(Duration(minutes: isFriday ? fridayLength : length)),
      );
    }
  }

  DoNotDisturbSettings copyWith({
    bool? enabled,
    Set<Prayer>? prayers,
    int? startAfter,
    int? length,
    int? fridayLength,
    DoNotDisturbExceptions? exceptions,
  }) => DoNotDisturbSettings(
    enabled: enabled ?? this.enabled,
    prayers: prayers ?? this.prayers,
    startAfter: startAfter ?? this.startAfter,
    length: length ?? this.length,
    fridayLength: fridayLength ?? this.fridayLength,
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
    'exceptions': exceptions.name,
  };
}

import 'dart:math' as math;

import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

/// The day around now, from the middle of one night to the middle of the next.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  DateTime sunrise,
  DateTime sunset,
});

/// The day around [now], or null where it cannot be calculated.
SkySpan? skySpan(PrayerSchedule schedule, DateTime now) {
  final today = schedule.dateAt(now);
  const half = Duration(hours: 12);
  // It begins in the middle of the night, which may be before or after 0:00.
  for (final date in [today, today.addDays(-1), today.addDays(1)]) {
    final day = schedule.day(date).valueOrNull;
    if (day == null) continue;
    final sunrise = day[Prayer.sunrise];
    final sunset = day[Prayer.maghrib];
    final noon = sunrise.add(sunset.difference(sunrise) ~/ 2);
    final (start, end) = (noon.subtract(half), noon.add(half));
    if (now.isBefore(start) || now.isAfter(end)) continue;
    return (start: start, end: end, sunrise: sunrise, sunset: sunset);
  }
  return null;
}

/// The light of the sun at one moment.
typedef SunLight = ({
  /// Over the horizon, from 0 to 1 at noon.
  double height,

  /// Minutes since it set or until it rises. 0 by day.
  double below,
  double power,

  /// 1 with the sun on the horizon.
  double warmth,
});

extension SkySpanTimes on SkySpan {
  /// Where [time] falls, from 0 at the start to 1 at the end.
  double fraction(DateTime time) =>
      time.difference(start).inSeconds / end.difference(start).inSeconds;

  bool isDayAt(DateTime time) =>
      !time.isBefore(sunrise) && time.isBefore(sunset);

  /// How much of the day from sunrise to sunset is over, from 0 to 1.
  double dayShare(DateTime time) =>
      (time.difference(sunrise).inSeconds /
              sunset.difference(sunrise).inSeconds)
          .clamp(0.0, 1.0);

  SunLight lightAt(DateTime time) {
    if (isDayAt(time)) {
      final (now, rise, set) = (
        fraction(time),
        fraction(sunrise),
        fraction(sunset),
      );
      final height = math.sin(math.pi * (now - rise) / (set - rise));
      final up = ((height - 0.02) / 0.53).clamp(0.0, 1.0);
      return (
        height: height,
        below: 0,
        power: 0.8 + 0.2 * height,
        warmth: 1 - up * up * (3 - 2 * up),
      );
    }
    // Counted within this one day, whose night is at both of its ends.
    final below =
        (time.isBefore(sunset)
                ? sunrise.difference(time)
                : time.difference(sunset))
            .inSeconds /
        60;
    return (
      height: 0,
      below: below,
      power: 0.8 * math.exp(-below / 24),
      warmth: 1,
    );
  }
}

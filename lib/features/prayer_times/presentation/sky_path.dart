import 'dart:math' as math;

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:material_ui/material_ui.dart';

/// The day around now, from the middle of one night to the middle of the next.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  DateTime sunrise,
  DateTime sunset,

  /// The five prayers, and sunrise for whoever wants it.
  List<({DateTime at, String name})> marks,

  /// Not a moment but a stretch of the way, for whoever wants it.
  ({DateTime start, DateTime end, String name})? duha,
});

/// The day around [now], or null where it cannot be calculated. With a
/// [duhaName] it has sunrise and Duha too.
SkySpan? skySpan(
  PrayerSchedule schedule,
  DateTime now,
  String Function(Prayer, CivilDate) name, {
  String? duhaName,
}) {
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
    return (
      start: start,
      end: end,
      sunrise: sunrise,
      sunset: sunset,
      marks: [
        for (final prayer in Prayer.values)
          if (prayer.isObligatory || duhaName != null)
            (at: day[prayer], name: name(prayer, date)),
      ],
      duha: switch (day.duha) {
        (:final start, :final end) when duhaName != null => (
          start: start,
          end: end,
          name: duhaName,
        ),
        _ => null,
      },
    );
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

/// The way of the sun through one day: up over the land from sunrise to sunset,
/// and under it by night. It is one line from edge to edge, so the sun that
/// leaves on one side comes back on the other. The lowest [height] of the scene
/// is its room; the countdown and the bar are above that.
class SkyPath {
  const new({
    required this.size,
    required this.height,
    required this.sunrise,
    required this.sunset,
    required this.rightToLeft,
  });

  /// Without a [span] it is a day of twelve hours.
  factory of(
    SkySpan? span, {
    required Size size,
    required double height,
    required bool rightToLeft,
  }) => SkyPath(
    size: size,
    height: height,
    sunrise: span == null ? 0.25 : span.fraction(span.sunrise),
    sunset: span == null ? 0.75 : span.fraction(span.sunset),
    rightToLeft: rightToLeft,
  );

  final Size size;
  final double height;

  /// When the sun crosses the horizon, as fractions of the way.
  final double sunrise;
  final double sunset;
  final bool rightToLeft;

  /// The buttons above the countdown.
  static const barHeight = 48.0;

  /// The height of the whole sky where nothing else asks for room, and the
  /// least it needs.
  static ({double usual, double least}) skyHeights(
    BuildContext context,
    double width,
  ) {
    final bar = MediaQuery.paddingOf(context).top + barHeight;
    final (:figure, :way) = heightsFor(context, width);
    return (usual: bar + figure + way, least: bar + (figure + way) * 0.66);
  }

  /// The room for the countdown, and below it the room for the way. Both share
  /// a [room] of another height. A way that is too high would be a steep hill,
  /// so the rest is air around the countdown.
  static ({double figure, double way}) heightsFor(
    BuildContext context,
    double width, {
    double? room,
  }) {
    final all =
        [
          width * 0.43,
          240.0,
          // Leaves room for the rest when the phone lies on its side.
          MediaQuery.sizeOf(context).height * 0.3,
        ].reduce(math.min) +
        (isLowWindow(context) ? 14 : 52);
    // Half of it above the countdown and half below.
    final air = isLowWindow(context) ? 0 : 24;
    final usual = all + air + _extraHeight(context);
    final way = all * 0.59 * math.min((room ?? usual) / usual, 1.25);
    return (figure: (room ?? usual) - way, way: way);
  }

  /// The countdown is the largest text of the app already, so it grows less
  /// than the words below it.
  static TextScaler numberScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

  /// What larger text needs, so that it is not made to fit instead.
  static double _extraHeight(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final number = text.displayLarge!.fontSize!;
    final words = text.bodyLarge!;
    return math.max(
      0,
      (numberScaler(context).scale(number) - number) * 1.1 +
          (MediaQuery.textScalerOf(context).scale(words.fontSize!) -
                  words.fontSize!) *
              words.height!,
    );
  }

  double get noon => (sunrise + sunset) / 2;

  /// Where the sun rises and sets. As in the real sky the horizon cuts the way,
  /// higher up when days are short, so the line has no bend there.
  double get horizon => _heightAt(sunrise);

  double _heightAt(double t) =>
      size.height - height * (0.55 + 0.31 * math.cos(2 * math.pi * (t - noon)));

  Offset at(double t) =>
      Offset(size.width * (rightToLeft ? 1 - t : t), _heightAt(t));

  /// Where on the way, from 0 to 1, something at [x] is.
  double fractionAt(double x) {
    final across = (x / size.width).clamp(0.0, 1.0);
    return rightToLeft ? 1 - across : across;
  }

  /// The line of the way between two fractions.
  Path between(double from, double to) {
    const steps = 72;
    final line = Path();
    for (var i = 0; i <= steps; i++) {
      final Offset(:dx, :dy) = at(from + (to - from) * i / steps);
      i == 0 ? line.moveTo(dx, dy) : line.lineTo(dx, dy);
    }
    return line;
  }
}

/// One instant of the scene.
typedef SkyFrame = ({
  Sky sky,

  /// Seconds of wind and twinkling since the page opened.
  double seconds,

  /// Null where the sun does not rise or set.
  SkySpan? span,
  DateTime at,

  /// How far the page has scrolled.
  double scrolled,
});

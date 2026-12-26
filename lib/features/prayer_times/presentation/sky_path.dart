import 'dart:math' as math;

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:material_ui/material_ui.dart';

/// The day around now, from the middle of one night to the middle of the next.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  DateTime sunrise,
  DateTime sunset,

  /// The five prayers.
  List<({DateTime at, String name})> marks,
});

extension SkySpanTimes on SkySpan {
  /// Where [time] falls, from 0 at the start to 1 at the end.
  double fraction(DateTime time) =>
      time.difference(start).inSeconds / end.difference(start).inSeconds;

  bool isDayAt(DateTime time) =>
      !time.isBefore(sunrise) && time.isBefore(sunset);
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

  /// The room for the countdown, and below it the room for the way.
  static ({double figure, double way}) heightsFor(
    BuildContext context,
    double width,
  ) {
    final all =
        [
          width * 0.43,
          240.0,
          // Leaves room for the rest when the phone lies on its side.
          MediaQuery.sizeOf(context).height * 0.3,
        ].reduce(math.min) +
        (isLowWindow(context) ? 14 : 52);
    return (figure: all * 0.41 + _extraHeight(context), way: all * 0.59);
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

  double get horizon => size.height - height * 0.5;

  /// How far the sun rises over the horizon, and how far it sinks under it.
  double get _peak => height * 0.36;
  double get _depth => height * 0.26;

  double get noon => (sunrise + sunset) / 2;

  Offset at(double t) {
    final day = sunset - sunrise;
    final double y;
    if (t >= sunrise && t <= sunset) {
      y = -_peak * math.sin(math.pi * (t - sunrise) / day);
    } else {
      final sinceSunset = t > sunset ? t - sunset : t + 1 - sunset;
      y = _depth * math.sin(math.pi * sinceSunset / (1 - day));
    }
    return Offset(size.width * (rightToLeft ? 1 - t : t), horizon + y);
  }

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

import 'dart:math' as math;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:material_ui/material_ui.dart';

/// The stretch of day or night that contains now.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  bool isDay,

  /// Prayers from [start] to [end]. By night they are named.
  List<({DateTime at, String name})> marks,

  /// When voluntary prayers are forbidden, by day.
  List<({DateTime start, DateTime end})> forbidden,
});

/// The way of the sun: over the land by day, and under it by night. The lowest
/// [arcHeight] of the scene is its room; the title is above that.
class SkyPath {
  const new({
    required this.size,
    required this.arcHeight,
    required this.isNight,
    required this.rightToLeft,
  });

  final Size size;
  final double arcHeight;
  final bool isNight;
  final bool rightToLeft;

  static const margin = 40.0;

  static double heightFor(BuildContext context, double width) =>
      [
        width * 0.47,
        240.0,
        // Leaves room for the rest when the phone lies on its side.
        MediaQuery.sizeOf(context).height * 0.4,
      ].reduce(math.min) +
      26;

  /// The land under the horizon. By night it is cut open to show the sun.
  static double landHeight(double arcHeight, {required bool isNight}) =>
      isNight ? math.min(100, arcHeight * 0.45) : 26;

  /// The countdown's room: under the arc by day, in the open sky by night.
  static EdgeInsets figureInsets(
    double width,
    double arcHeight, {
    required bool isNight,
  }) => EdgeInsets.fromLTRB(
    width * 0.2,
    isNight ? 4 : arcHeight * 0.38,
    width * 0.2,
    landHeight(arcHeight, isNight: isNight) + (isNight ? 26 : 14),
  );

  double get horizon => size.height - landHeight(arcHeight, isNight: isNight);
  double get radiusX => size.width / 2 - margin;
  double get radiusY => arcHeight - 26 - margin;

  /// How far under the horizon the sun is in the middle of the night.
  double get depth => (size.height - horizon) * 0.56;

  Offset at(double t) {
    final side = rightToLeft ? -1 : 1;
    final middle = size.width / 2;
    return isNight
        ? Offset(
            middle + radiusX * (2 * t - 1) * side,
            horizon + depth * 4 * t * (1 - t),
          )
        : Offset(
            middle - radiusX * math.cos(math.pi * t) * side,
            horizon - radiusY * math.sin(math.pi * t),
          );
  }

  /// How far the name of the prayer at [mark] steps aside while the sun, at
  /// [now], shines on it: inwards on the horizon, and down under the land.
  double makesWay(double mark, double now) {
    final distance = (at(mark) - at(now)).distance;
    double near(double from, double to) =>
        1 -
        Curves.easeInOut.transform(
          ((distance - from) / (to - from)).clamp(0.0, 1.0),
        );
    return mark <= 0 || mark >= 1 ? 48 * near(40, 80) : 18 * near(20, 45);
  }

  /// Where on the way, from 0 to 1, something at [x] is.
  double fractionAt(double x) {
    final across =
        ((x - size.width / 2) / radiusX).clamp(-1.0, 1.0) *
        (rightToLeft ? -1 : 1);
    return isNight ? (across + 1) / 2 : math.acos(-across) / math.pi;
  }

  /// The line of the way between two fractions.
  Path between(double from, double to) {
    const steps = 48;
    final line = Path();
    for (var i = 0; i <= steps; i++) {
      final Offset(:dx, :dy) = at(from + (to - from) * i / steps);
      i == 0 ? line.moveTo(dx, dy) : line.lineTo(dx, dy);
    }
    return line;
  }
}

typedef SkyFrame = ({
  Sky sky,

  /// Seconds of wind and twinkling since the page opened.
  double seconds,

  /// Null where the sun does not rise or set.
  SkySpan? span,
  DateTime at,

  /// How black the sun is, from 0 to 1.
  double black,

  /// How far the page has scrolled.
  double scrolled,
});

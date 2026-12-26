import 'dart:math' as math;

import 'package:ascend/core/angles.dart';

/// The eight phases, in the order the moon passes through them.
enum MoonPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  full,
  waningGibbous,
  lastQuarter,
  waningCrescent;

  /// New, first quarter, full and last quarter happen at one instant. The
  /// others fill the days between.
  bool get isInstant => index.isEven;
}

/// How the moon looks from the Earth.
///
/// The cycle runs from 0 (new) through 0.5 (full) to 1. Lit is the share of the
/// disc in sunlight.
typedef MoonLight = ({double cycle, double lit});

typedef PhaseMoment = ({MoonPhase phase, DateTime at});

/// Phases of the moon after Jean Meeus, "Astronomical Algorithms", chapters 48
/// and 49. Instants are right to a few minutes, light to under one percent.
abstract final class Moon {
  static const _j2000 = 2451545.0;
  static const _month = 29.530588861;

  /// Earth's rotation lags the uniform time of the formulas by about this much
  /// in the years the app covers.
  static const _clockLag = Duration(seconds: 70);

  static double _sin(double degrees) => math.sin(radians(degrees));
  static double _cos(double degrees) => math.cos(radians(degrees));

  static double _julian(DateTime at) =>
      at.millisecondsSinceEpoch / Duration.millisecondsPerDay + 2440587.5;

  static MoonLight lightAt(DateTime at) {
    final t = (_julian(at.add(_clockLag)) - _j2000) / 36525;
    final d = 297.8501921 + 445267.1114034 * t - 0.0018819 * t * t;
    final sun = 357.5291092 + 35999.0502909 * t;
    final moon = 134.9633964 + 477198.8675055 * t + 0.0087414 * t * t;
    final angle =
        d +
        6.289 * _sin(moon) -
        2.100 * _sin(sun) +
        1.274 * _sin(2 * d - moon) +
        0.658 * _sin(2 * d) +
        0.214 * _sin(2 * moon) +
        0.110 * _sin(d);
    return (cycle: (angle % 360) / 360, lit: (1 - _cos(angle)) / 2);
  }

  /// The next instants of new, quarter and full moon after [after].
  static List<PhaseMoment> next(DateTime after, {int count = 4}) {
    final found = <PhaseMoment>[];
    // Start two quarters early: real months differ from the mean one.
    final months = (_julian(after) - 2451550.09766) / _month;
    for (var quarter = (months * 4).floor() - 2; found.length < count;) {
      final at = _instant(quarter);
      if (at.isAfter(after)) {
        found.add((phase: MoonPhase.values[quarter % 4 * 2], at: at));
      }
      quarter++;
    }
    return found;
  }

  /// The phase to name between [start] and [end], usually one day. A day that
  /// contains the instant of a phase takes its name.
  static MoonPhase phaseBetween(DateTime start, DateTime end) {
    final upcoming = next(
      start.subtract(const Duration(microseconds: 1)),
      count: 1,
    ).single;
    if (upcoming.at.isBefore(end)) return upcoming.phase;
    return MoonPhase.values[(upcoming.phase.index - 1) % 8];
  }

  /// When [quarter] quarters have passed since the new moon of January 2000.
  static DateTime _instant(int quarter) {
    final k = quarter / 4;
    final t = k / 1236.85;
    final e = 1 - 0.002516 * t - 0.0000074 * t * t;
    final sun = 2.5534 + 29.10535670 * k - 0.0000014 * t * t;
    final moon = 201.5643 + 385.81693528 * k + 0.0107582 * t * t;
    final f = 160.7108 + 390.67050284 * k - 0.0016118 * t * t;
    final node = 124.7746 - 1.56375588 * k + 0.0020672 * t * t;
    var day = 2451550.09766 + _month * k + 0.00015437 * t * t;
    if (quarter.isEven) {
      final isNew = quarter % 4 == 0;
      day +=
          (isNew ? -0.40720 : -0.40614) * _sin(moon) +
          (isNew ? 0.17241 : 0.17302) * e * _sin(sun) +
          (isNew ? 0.01608 : 0.01614) * _sin(2 * moon) +
          (isNew ? 0.01039 : 0.01043) * _sin(2 * f) +
          (isNew ? 0.00739 : 0.00734) * e * _sin(moon - sun) -
          (isNew ? 0.00514 : 0.00515) * e * _sin(moon + sun) +
          (isNew ? 0.00208 : 0.00209) * e * e * _sin(2 * sun) -
          0.00111 * _sin(moon - 2 * f) -
          0.00057 * _sin(moon + 2 * f) +
          0.00056 * e * _sin(2 * moon + sun) -
          0.00042 * _sin(3 * moon) +
          0.00042 * e * _sin(sun + 2 * f) +
          0.00038 * e * _sin(sun - 2 * f) -
          0.00024 * e * _sin(2 * moon - sun) -
          0.00017 * _sin(node);
    } else {
      final w =
          0.00306 -
          0.00038 * e * _cos(sun) +
          0.00026 * _cos(moon) -
          0.00002 * _cos(moon - sun) +
          0.00002 * _cos(moon + sun) +
          0.00002 * _cos(2 * f);
      day +=
          -0.62801 * _sin(moon) +
          0.17172 * e * _sin(sun) -
          0.01183 * e * _sin(moon + sun) +
          0.00862 * _sin(2 * moon) +
          0.00804 * _sin(2 * f) +
          0.00454 * e * _sin(moon - sun) +
          0.00204 * e * e * _sin(2 * sun) -
          0.00180 * _sin(moon - 2 * f) -
          0.00070 * _sin(moon + 2 * f) -
          0.00040 * _sin(3 * moon) -
          0.00034 * e * _sin(2 * moon - sun) +
          0.00032 * e * _sin(sun + 2 * f) +
          0.00032 * e * _sin(sun - 2 * f) -
          0.00028 * e * e * _sin(moon + 2 * sun) +
          0.00027 * e * _sin(2 * moon + sun) -
          0.00017 * _sin(node) +
          (quarter % 4 == 1 ? w : -w);
    }
    return DateTime.fromMillisecondsSinceEpoch(
      ((day - 2440587.5) * Duration.millisecondsPerDay).round(),
      isUtc: true,
    ).subtract(_clockLag);
  }
}

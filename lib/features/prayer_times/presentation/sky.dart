import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the sky, from overhead down to the horizon. Every one is
/// dark enough for white text, so any mix of two is as well.
@immutable
class Sky {
  const new(this.top, this.middle, this.horizon);

  /// The sky over [schedule]'s place at [now], between the nearest moments.
  factory at(PrayerSchedule schedule, DateTime now) {
    final date = schedule.dateAt(now);
    final frames = <(DateTime, Sky)>[];
    for (final offset in const [-1, 0, 1]) {
      final day = schedule.day(date.addDays(offset)).valueOrNull;
      if (day == null) continue;
      DateTime at(Prayer prayer, [int minutes = 0]) =>
          day[prayer].add(Duration(minutes: minutes));
      frames.addAll([
        (at(Prayer.fajr, -40), night),
        (at(Prayer.fajr), fajr),
        (at(Prayer.sunrise, -25), dawn),
        (at(Prayer.sunrise), sunrise),
        (at(Prayer.sunrise, 60), morning),
        (at(Prayer.dhuhr), noon),
        (at(Prayer.asr), afternoon),
        (at(Prayer.maghrib, -40), golden),
        (at(Prayer.maghrib), sunset),
        (at(Prayer.maghrib, 25), dusk),
        (at(Prayer.isha), night),
      ]);
    }
    frames.sort((a, b) => a.$1.compareTo(b.$1));
    (DateTime, Sky)? before;
    for (final after in frames) {
      if (after.$1.isAfter(now)) {
        if (before == null) return after.$2;
        return Sky.lerp(
          before.$2,
          after.$2,
          now.difference(before.$1).inSeconds /
              after.$1.difference(before.$1).inSeconds,
        );
      }
      before = after;
    }
    return before?.$2 ?? night;
  }

  /// The sky [t] of the way from [a] to [b].
  factory lerp(Sky a, Sky b, double t) => Sky(
    Color.lerp(a.top, b.top, t)!,
    Color.lerp(a.middle, b.middle, t)!,
    Color.lerp(a.horizon, b.horizon, t)!,
  );

  final Color top;
  final Color middle;
  final Color horizon;

  /// Text and icons on any sky.
  static const Color foreground = Colors.white;

  static const night = Sky(
    Color(0xFF060A18),
    Color(0xFF0E1533),
    Color(0xFF1D2450),
  );
  static const fajr = Sky(
    Color(0xFF0C1230),
    Color(0xFF2A2A62),
    Color(0xFF6A4270),
  );
  static const dawn = Sky(
    Color(0xFF162A60),
    Color(0xFF5A437E),
    Color(0xFFA34E62),
  );
  static const sunrise = Sky(
    Color(0xFF22508C),
    Color(0xFF73588C),
    Color(0xFFB0572E),
  );
  static const morning = Sky(
    Color(0xFF19578F),
    Color(0xFF276A9E),
    Color(0xFF3A7090),
  );
  static const noon = Sky(
    Color(0xFF0F4F8C),
    Color(0xFF1A629F),
    Color(0xFF2D709C),
  );
  static const afternoon = Sky(
    Color(0xFF1D4C82),
    Color(0xFF3F658A),
    Color(0xFF8A6632),
  );
  static const golden = Sky(
    Color(0xFF263C76),
    Color(0xFF774A70),
    Color(0xFFAC552A),
  );
  static const sunset = Sky(
    Color(0xFF1A2860),
    Color(0xFF743864),
    Color(0xFFAE462D),
  );
  static const dusk = Sky(
    Color(0xFF0F1840),
    Color(0xFF3B2A5C),
    Color(0xFF783A50),
  );

  /// 1 in the deep of night, 0 by day. Stars follow it.
  double get darkness => (1 - top.computeLuminance() / 0.02).clamp(0.0, 1.0);

  /// Overhead to horizon, top to bottom.
  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, middle, horizon],
    stops: const [0, 0.55, 1],
  );

  @override
  bool operator ==(Object other) =>
      other is Sky &&
      other.top == top &&
      other.middle == middle &&
      other.horizon == horizon;

  @override
  int get hashCode => Object.hash(top, middle, horizon);
}

/// The sun near the horizon. Higher up it is white.
const sunColor = Color(0xFFFFD27A);

/// The disc of the sun. As to the eye, it has no colour in the middle and no
/// hard edge. What lies around it is lit by whoever paints the sky.
void paintSun(Canvas canvas, Offset center, double radius, double warmth) {
  final edge = Color.lerp(const Color(0xFFFFF6DF), sunColor, warmth)!;
  final reach = radius * 1.7;
  canvas.drawCircle(
    center,
    reach,
    Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          Color.lerp(Colors.white, edge, 0.5 + 0.5 * warmth)!,
          edge.withValues(alpha: 0.45),
          edge.withValues(alpha: 0),
        ],
        stops: const [0.3, 0.55, 0.64, 1],
      ).createShader(Rect.fromCircle(center: center, radius: reach)),
  );
}

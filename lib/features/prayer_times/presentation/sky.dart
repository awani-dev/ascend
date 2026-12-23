import 'dart:math' as math;

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the sky, from overhead down to the horizon. Every one is
/// dark enough for white text, so any mix of two is as well.
@immutable
class Sky {
  const new(this.top, this.middle, this.horizon);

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

  /// The sky over [schedule]'s place at [now], between the nearest moments.
  static Sky at(PrayerSchedule schedule, DateTime now) {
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
        return lerp(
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

  // Named and shaped like Flutter's own lerp functions.
  // ignore: prefer_constructors_over_static_methods
  static Sky lerp(Sky a, Sky b, double t) => Sky(
    Color.lerp(a.top, b.top, t)!,
    Color.lerp(a.middle, b.middle, t)!,
    Color.lerp(a.horizon, b.horizon, t)!,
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

  /// The colour [down] of the way from overhead (0) to the horizon (1).
  Color colorAt(double down) => down < 0.55
      ? Color.lerp(top, middle, down / 0.55)!
      : Color.lerp(middle, horizon, (down - 0.55) / 0.45)!;

  /// The same sky laid on its side, for wide and low shapes.
  LinearGradient get sideways => LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [top, middle, horizon],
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

/// A moment picked by dragging the sun along its path, or null for now.
final skyPreviewProvider = NotifierProvider.autoDispose<SkyPreview, DateTime?>(
  SkyPreview.new,
);

final class SkyPreview extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  // A method reads better than a setter from the gesture callback.
  // ignore: use_setters_to_change_properties
  void show(DateTime? at) => state = at;
}

/// The sky as it is now, refreshed each minute.
final skyProvider = Provider.autoDispose<Sky>((ref) {
  final schedule = ref.watch(scheduleProvider);
  final preview = ref.watch(skyPreviewProvider);
  ref.watch(nowProvider.select((now) => now.millisecondsSinceEpoch ~/ 60000));
  return schedule == null
      ? Sky.night
      : Sky.at(schedule, preview ?? ref.read(nowProvider));
});

const sunColor = Color(0xFFFFD27A);

/// Seas of the moon: centre and radius, as shares of the moon's own radius.
const _seas = [
  (-0.34, -0.42, 0.3), (0.2, -0.36, 0.2), (0.36, -0.08, 0.23), //
  (-0.58, 0.02, 0.27), (-0.22, 0.34, 0.2), (0.66, -0.3, 0.12),
  (0.6, 0.2, 0.15), (-0.5, 0.4, 0.13),
];

/// Draws the moon as it looks at [phase], from 0 (new) through 0.5 (full).
/// North of the equator it fills from the right.
void paintMoon(
  Canvas canvas,
  Offset center,
  double radius, {
  required double phase,
  required Color lit,
  required Color shade,
  bool isSouthern = false,
}) {
  canvas.drawCircle(center, radius, Paint()..color = shade);
  final isWaxing = phase <= 0.5;
  final side = isWaxing != isSouthern ? 1.0 : -1.0;
  // The edge of the shadow is an ellipse seen from the side.
  final edge = math.cos(2 * math.pi * phase);
  const steps = 24;
  final path = Path();
  for (var i = 0; i <= steps; i++) {
    final angle = math.pi * (i / steps - 0.5);
    final x = center.dx + side * radius * math.cos(angle);
    final y = center.dy + radius * math.sin(angle);
    i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
  }
  for (var i = steps; i >= 0; i--) {
    final angle = math.pi * (i / steps - 0.5);
    path.lineTo(
      center.dx + side * edge * radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }
  path.close();
  canvas.drawPath(path, Paint()..color = lit);
  if (radius < 12) return;
  // Large enough to show its face: soft grey seas, seen upside down from the
  // south.
  canvas
    ..save()
    ..clipPath(path);
  final turn = isSouthern ? -1.0 : 1.0;
  for (final (x, y, r) in _seas) {
    canvas.drawCircle(
      center + Offset(x, y) * radius * turn,
      r * radius,
      Paint()
        ..color = const Color(0xFF8D8B86).withValues(alpha: 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.06),
    );
  }
  canvas.restore();
}

/// The moon at [cycle], from 0 (new) through 0.5 (full) to 1.
class MoonDisc extends StatelessWidget {
  const new({
    required this.cycle,
    required this.size,
    required this.isSouthern,
    required this.shade,
    this.rim,
    this.hasGlow = false,
    super.key,
  });

  final double cycle;
  final double size;
  final bool isSouthern;

  /// The side without sunlight.
  final Color shade;

  /// A thin outline, where the moon would be lost on a light page.
  final Color? rim;
  final bool hasGlow;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MoonPainter(
      cycle: cycle,
      isSouthern: isSouthern,
      shade: shade,
      rim: rim,
      hasGlow: hasGlow,
    ),
  );
}

class _MoonPainter extends CustomPainter {
  const new({
    required this.cycle,
    required this.isSouthern,
    required this.shade,
    required this.rim,
    required this.hasGlow,
  });

  final double cycle;
  final bool isSouthern;
  final Color shade;
  final Color? rim;
  final bool hasGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (hasGlow) {
      // A full moon shines more than a thin crescent.
      final lit = (1 - math.cos(2 * math.pi * cycle)) / 2;
      final reach = radius * 1.6;
      canvas.drawCircle(
        center,
        reach,
        Paint()
          ..shader = RadialGradient(
            colors: [
              moonColor.withValues(alpha: 0.08 + 0.24 * lit),
              moonColor.withValues(alpha: 0),
            ],
            stops: const [0.55, 1],
          ).createShader(Rect.fromCircle(center: center, radius: reach)),
      );
    }
    paintMoon(
      canvas,
      center,
      radius,
      phase: cycle,
      isSouthern: isSouthern,
      lit: moonColor,
      shade: shade,
    );
    if (rim case final rim?) {
      canvas.drawCircle(
        center,
        radius - 0.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = rim,
      );
    }
  }

  @override
  bool shouldRepaint(_MoonPainter old) =>
      old.cycle != cycle ||
      old.isSouthern != isSouthern ||
      old.shade != shade ||
      old.rim != rim ||
      old.hasGlow != hasGlow;
}

/// Moonlight.
const moonColor = Color(0xFFF4F1E6);

/// A still sky with stars, behind other content.
class StarryPainter extends CustomPainter {
  const new(this.sky);
  final Sky sky;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(all, Paint()..shader = sky.gradient.createShader(all));
    for (final (index, (x, y)) in skyStars.indexed) {
      canvas.drawCircle(
        Offset(size.width * x, size.height * y * 0.95),
        index.isEven ? 0.9 : 1.4,
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(StarryPainter old) => old.sky != sky;
}

/// Rolling land up to [height] above [base], filling down to the bottom.
/// [valleys] is how far from both sides it dips.
Path landPath(
  Size size,
  double base,
  double height,
  double shift, {
  double? valleys,
}) {
  final path = Path()..moveTo(0, size.height);
  const steps = 40;
  for (var i = 0; i <= steps; i++) {
    final x = i / steps;
    final wave =
        0.5 +
        0.32 * math.sin(x * 5.2 + shift) +
        0.18 * math.sin(x * 11 + shift * 2.3);
    var top = wave;
    if (valleys != null) {
      final side = math.min(x, 1 - x) * size.width;
      final dip = (side - valleys) / 40;
      top *= 1 - 0.85 * math.exp(-dip * dip);
    }
    path.lineTo(size.width * x, base - height * top);
  }
  return path
    ..lineTo(size.width, size.height)
    ..close();
}

/// Fixed places for stars, as shares of the width and height.
const List<(double, double)> skyStars = [
  (0.06, 0.16), (0.13, 0.42), (0.19, 0.08), (0.27, 0.25), (0.34, 0.12), //
  (0.41, 0.31), (0.48, 0.05), (0.55, 0.2), (0.62, 0.36), (0.69, 0.1),
  (0.76, 0.27), (0.83, 0.14), (0.9, 0.38), (0.95, 0.07), (0.09, 0.6),
  (0.92, 0.58),
];

/// A sky to paint small, with where the sun stands in it as shares of the
/// width and height.
enum SkyMoment {
  // The first light, with the sun still below the horizon.
  fajr(Sky.dawn, 0.98),
  sunrise(Sky.sunrise, 0.72),
  maghrib(Sky.sunset, 0.78);

  new(this.sky, this.sunY);

  final Sky sky;
  final double sunY;
}

/// A small still landscape of one [moment].
class SkyScene extends StatelessWidget {
  const new(this.moment, {super.key});
  final SkyMoment moment;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ScenePainter(sky: moment.sky, sunY: moment.sunY),
  );
}

class _ScenePainter extends CustomPainter {
  const new({required this.sky, required this.sunY});

  final Sky sky;
  final double sunY;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(all)
      ..drawRect(all, Paint()..shader = sky.gradient.createShader(all));
    if (sky.darkness > 0) {
      final star = Paint()
        ..color = Colors.white.withValues(alpha: 0.7 * sky.darkness);
      // Fewer in a small picture.
      final step = size.width < 60 ? 4 : 1;
      for (var i = 0; i < skyStars.length; i += step) {
        final (x, y) = skyStars[i];
        canvas.drawCircle(
          Offset(size.width * x, size.height * y),
          size.width < 60 ? 0.7 : 1.1,
          star,
        );
      }
    }
    final radius = (size.shortestSide * 0.15).clamp(3.0, 20.0);
    final center = Offset(size.width / 2, size.height * sunY);
    final glow = radius * 3.4;
    final ground = Color.lerp(sky.top, Colors.black, 0.45)!;
    final height = size.height * 0.16;
    canvas
      ..drawCircle(
        center,
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: [
              sunColor.withValues(alpha: 0.5),
              sunColor.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: glow)),
      )
      ..drawCircle(center, radius, Paint()..color = sunColor)
      ..drawPath(
        landPath(size, size.height * 0.88, height, 3.4),
        Paint()..color = Color.lerp(sky.horizon, ground, 0.55)!,
      )
      ..drawPath(
        landPath(size, size.height * 0.96, height, 0.6),
        Paint()..color = ground,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.sky != sky || old.sunY != sunY;
}

/// A [SkyScene] in a circle, in place of an icon.
class SkyGlyph extends StatelessWidget {
  const new(this.moment, {required this.size, super.key});

  final SkyMoment moment;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    foregroundDecoration: BoxDecoration(
      shape: BoxShape.circle,
      // Keeps dark skies visible on a black page.
      border: Border.all(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.6),
      ),
    ),
    child: ClipOval(child: SkyScene(moment)),
  );
}

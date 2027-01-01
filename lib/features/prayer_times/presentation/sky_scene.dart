import 'dart:math' as math;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:material_ui/material_ui.dart';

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
Path landPath(Size size, double base, double height, double shift) {
  final path = Path()..moveTo(0, size.height);
  const steps = 40;
  for (var i = 0; i <= steps; i++) {
    final x = i / steps;
    final wave =
        0.5 +
        0.32 * math.sin(x * 5.2 + shift) +
        0.18 * math.sin(x * 11 + shift * 2.3);
    path.lineTo(size.width * x, base - height * wave);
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
    painter: _SkyScenePainter(sky: moment.sky, sunY: moment.sunY),
  );
}

class _SkyScenePainter extends CustomPainter {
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
      ..drawCircle(
        center,
        radius * 1.8,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.7),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius * 1.8)),
      );
    paintSun(canvas, center, radius, 0.6);
    canvas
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
  bool shouldRepaint(_SkyScenePainter old) =>
      old.sky != sky || old.sunY != sunY;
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

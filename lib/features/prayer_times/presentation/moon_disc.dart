import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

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

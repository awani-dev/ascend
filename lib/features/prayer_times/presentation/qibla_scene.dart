import 'dart:math';
import 'dart:ui' as ui;

import 'package:ascend/core/angles.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the 3D view. All come from the accent the user picked, and
/// they are light in the light theme and dark in the dark one.
@immutable
class SceneTones {
  factory of(ThemeData theme) {
    final scheme = theme.colorScheme;
    final page = theme.scaffoldBackgroundColor;
    final accent = HSLColor.fromColor(scheme.primary);
    Color tone(double lightness, [double alpha = 1]) => HSLColor.fromAHSL(
      alpha,
      accent.hue,
      min(accent.saturation, 0.5),
      lightness,
    ).toColor();
    return scheme.brightness == Brightness.dark
        ? SceneTones._(
            sky: [page, tone(0.11), tone(0.32)],
            ground: [tone(0.16), tone(0.07), page],
            pathNear: tone(0.3),
            accent: scheme.primary,
            ink: Colors.white,
            hasStars: true,
          )
        : SceneTones._(
            sky: [page, tone(0.92), tone(0.8)],
            ground: [tone(0.84), tone(0.92), page],
            pathNear: tone(0.72),
            accent: scheme.primary,
            ink: scheme.onSurface,
            hasStars: false,
          );
  }

  const new _({
    required this.sky,
    required this.ground,
    required this.pathNear,
    required this.accent,
    required this.ink,
    required this.hasStars,
  });

  /// From the top down to the horizon.
  final List<Color> sky;

  /// From the horizon down.
  final List<Color> ground;
  final Color pathNear;
  final Color accent;

  /// Letters and marks.
  final Color ink;
  final bool hasStars;

  @override
  bool operator ==(Object other) =>
      other is SceneTones &&
      listEquals(other.sky, sky) &&
      listEquals(other.ground, ground) &&
      other.pathNear == pathNear &&
      other.accent == accent &&
      other.ink == ink &&
      other.hasStars == hasStars;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(sky),
    Object.hashAll(ground),
    pathNear,
    accent,
    ink,
    hasStars,
  );
}

/// The world ahead of the phone: the ground, a path from the user's feet to the
/// Kaaba, and the Kaaba where it stands. Turning the phone turns the world. The
/// mark in the middle is where the phone points.
class QiblaScene extends StatelessWidget {
  const new({
    required this.heading,
    required this.bearing,
    required this.state,
    required this.horizon,
    required this.north,
    super.key,
  });

  final SmoothHeading heading;

  /// Degrees from north to the Qibla.
  final double bearing;
  final QiblaState state;

  /// How far down the horizon is.
  final double horizon;

  /// The letter for north.
  final String north;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDirection = switch (state) {
      QiblaState.approximate || QiblaState.turning || QiblaState.facing => true,
      _ => false,
    };
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<Offset>(
          // How far the direction has appeared, and how far it is confirmed.
          tween: Tween(
            end: Offset(
              state == QiblaState.approximate
                  ? 0.45
                  : hasDirection
                  ? 1
                  : 0,
              state == QiblaState.facing ? 1 : 0,
            ),
          ),
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
          builder: (_, shown, _) => AnimatedBuilder(
            animation: heading,
            builder: (_, _) {
              final facing = heading.value ?? 0;
              final turn = turnBetween(facing, bearing);
              return CustomPaint(
                painter: _QiblaScenePainter(
                  heading: facing,
                  // Within reach of the mark, it is drawn towards it.
                  turn: turn * (1 - 0.7 * shown.dy),
                  hasDirection: hasDirection,
                  reveal: shown.dx,
                  confirmed: shown.dy,
                  hasGround: state != QiblaState.still,
                  horizon: horizon,
                  letter: north,
                  letterStyle: theme.textTheme.titleMedium!,
                  tones: SceneTones.of(theme),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QiblaScenePainter extends CustomPainter {
  const new({
    required this.heading,
    required this.turn,
    required this.hasDirection,
    required this.reveal,
    required this.confirmed,
    required this.hasGround,
    required this.horizon,
    required this.letter,
    required this.letterStyle,
    required this.tones,
  });

  /// Degrees from north.
  final double heading;

  /// Degrees to the Qibla, positive to the right.
  final double turn;

  /// A direction that cannot be trusted is not shown, not even fading.
  final bool hasDirection;
  final double reveal;
  final double confirmed;
  final bool hasGround;
  final double horizon;
  final String letter;
  final TextStyle letterStyle;
  final SceneTones tones;

  /// The height of the eye and the distance of the Kaaba, in the units of the
  /// scene: about metres.
  static const _eye = 1.6;
  static const _distance = 11.0;
  static const _kaabaHeight = 2.15;

  /// How far the light around the Kaaba reaches on the screen.
  static const _glow = 88.0;

  /// Where the ground leaves the view at the bottom, under the card.
  static const _nearest = 1.1;

  /// Degrees from -180 to 180 around where the phone points.
  double _ahead(double azimuth) => turnBetween(heading, azimuth);

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    if (!hasGround) {
      canvas.drawRect(all, Paint()..color = tones.sky.first);
      return;
    }
    // A wide screen shows more to the sides, not everything larger.
    final focus = min(size.width, 480) * 0.92;
    final middle = size.width / 2;
    Offset? project(double right, double ahead, double up) => ahead < 0.05
        ? null
        : Offset(
            middle + focus * right / ahead,
            horizon - focus * (up - _eye) / ahead,
          );

    canvas
      ..save()
      ..clipRect(all);
    _drawWorld(canvas, size);
    _drawGround(canvas, project);
    if (hasDirection && reveal > 0) {
      if (reveal < 1) {
        canvas.saveLayer(all, Paint()..color = Color.fromRGBO(0, 0, 0, reveal));
      }
      _drawBearings(canvas, middle, focus);
      _drawPath(canvas, size, middle, focus);
      // How far the Kaaba is past the edge of the view. It slides out as a
      // whole, and the end of the path with it, before the icon comes.
      final past = focus * tan(radians(turn.abs().clamp(0, 80))) - middle;
      const gone = 64.0;
      if (past < gone + _glow) _drawKaaba(canvas, project);
      if (past > gone) {
        final shown = min(1, (past - gone) / 32).toDouble();
        if (shown < 1) {
          canvas.saveLayer(
            all,
            Paint()..color = Color.fromRGBO(0, 0, 0, shown),
          );
        }
        _drawAside(canvas, size, isRight: turn > 0);
        if (shown < 1) canvas.restore();
      }
      _drawMark(canvas, middle);
      if (reveal < 1) canvas.restore();
    }
    canvas.restore();
  }

  static final List<({double azimuth, double up, double bright})> _stars = () {
    final random = Random(9);
    return [
      for (var i = 0; i < 420; i++)
        (
          azimuth: random.nextDouble() * 360,
          up: random.nextDouble(),
          bright: random.nextDouble(),
        ),
    ];
  }();

  void _drawWorld(Canvas canvas, Size size) {
    final above = Rect.fromLTRB(0, 0, size.width, horizon);
    final below = Rect.fromLTRB(0, horizon, size.width, size.height);
    canvas
      ..drawRect(
        above,
        Paint()
          ..shader = ui.Gradient.linear(
            above.topCenter,
            above.bottomCenter,
            tones.sky,
            const [0, 0.68, 1],
          ),
      )
      ..drawRect(
        below,
        Paint()
          ..shader = ui.Gradient.linear(
            below.topCenter,
            below.bottomCenter,
            tones.ground,
            const [0, 0.3, 1],
          ),
      );
    if (!tones.hasStars) return;
    final groups = List.generate(3, (_) => <double>[]);
    for (final star in _stars) {
      final x = size.width / 2 + _ahead(star.azimuth) * 6;
      if (x < 0 || x > size.width) continue;
      groups[(star.bright * 3).floor()]
        ..add(x)
        ..add(star.up * horizon * 0.72);
    }
    for (final (index, points) in groups.indexed) {
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(points),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.0 + index * 0.5
          ..color = Colors.white.withValues(alpha: 0.2 + 0.2 * index),
      );
    }
  }

  /// Rings around the user, and lines that turn with the world.
  void _drawGround(
    Canvas canvas,
    Offset? Function(double, double, double) project,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tones.accent.withValues(alpha: 0.16);
    for (var azimuth = 0; azimuth < 360; azimuth += 10) {
      final angle = _ahead(azimuth.toDouble());
      if (angle.abs() > 72) continue;
      final (x, y) = (sin(radians(angle)), cos(radians(angle)));
      canvas.drawLine(
        project(x * _nearest, y * _nearest, 0)!,
        project(x * 60, y * 60, 0)!,
        paint,
      );
    }
    for (final radius in const [1.5, 2.1, 3.0, 4.5, 7.0, 12.0, 22.0]) {
      final ring = Path();
      for (var angle = -76; angle <= 76; angle += 4) {
        final Offset(:dx, :dy) = project(
          sin(radians(angle.toDouble())) * radius,
          cos(radians(angle.toDouble())) * radius,
          0,
        )!;
        angle == -76 ? ring.moveTo(dx, dy) : ring.lineTo(dx, dy);
      }
      canvas.drawPath(ring, paint);
    }
  }

  /// North by its letter, and a line for each 30 degrees from it.
  void _drawBearings(Canvas canvas, double middle, double focus) {
    for (var azimuth = 0; azimuth < 360; azimuth += 30) {
      final angle = _ahead(azimuth.toDouble());
      if (angle.abs() > 60) continue;
      final x = middle + focus * tan(radians(angle));
      canvas.drawLine(
        Offset(x, horizon - 7),
        Offset(x, horizon),
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = tones.ink.withValues(alpha: 0.7),
      );
      if (azimuth != 0) continue;
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: letter,
          style: letterStyle.copyWith(
            color: tones.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      )..layout();
      text.paint(
        canvas,
        Offset(x - text.width / 2, horizon - 10 - text.height),
      );
      text.dispose();
    }
  }

  /// It leaves the feet straight ahead and sweeps to the Kaaba in one bend.
  ///
  /// The bend is even as seen on the screen. A path that is even on the ground
  /// gets a kink far away, where the view squeezes it.
  void _drawPath(Canvas canvas, Size size, double middle, double focus) {
    const steps = 48;
    const halfWidth = 0.17;
    double below(double distance) => horizon + focus * _eye / distance;
    final (near, far) = (below(_nearest), below(_distance));
    // Far to the side it only has to leave the view.
    final reach = size.width * 1.2;
    final goal = (focus * tan(radians(turn.clamp(-80, 80)))).clamp(
      -reach,
      reach,
    );
    final from = Offset(middle, near);
    final bend = Offset(middle, far + (near - far) * 0.36);
    final to = Offset(middle + goal, far);

    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final here = Offset.lerp(
        Offset.lerp(from, bend, t),
        Offset.lerp(bend, to, t),
        t,
      )!;
      final way = (bend - from) * (1 - t) + (to - bend) * t;
      // As wide as the ground makes it there.
      final width = halfWidth * (here.dy - horizon) / _eye;
      final side = Offset(-way.dy, way.dx) / way.distance * width;
      left.add(here + side);
      right.add(here - side);
    }
    canvas.drawPath(
      Path()..addPolygon([...left, ...right.reversed], true),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizon + 40),
          Offset(0, min(size.height, horizon + 300)),
          [
            tones.accent,
            Color.lerp(tones.pathNear, tones.accent, confirmed * 0.6)!,
          ],
        ),
    );
  }

  void _drawKaaba(
    Canvas canvas,
    Offset? Function(double, double, double) project,
  ) {
    final angle = radians(turn);
    final (x, y) = (sin(angle) * _distance, cos(angle) * _distance);
    final heart = project(x, y, 1)!;
    final reach = _glow + 40 * confirmed;
    canvas.drawCircle(
      heart,
      reach,
      Paint()
        ..shader = ui.Gradient.radial(heart, reach, [
          tones.accent.withValues(alpha: 0.4 + 0.25 * confirmed),
          tones.accent.withValues(alpha: 0),
        ]),
    );
    // Seen from a corner, from every side the same.
    final rotation = radians(32) - angle;
    final (c, s) = (cos(rotation), sin(rotation));
    Offset corner(double right, double ahead) =>
        Offset(x + right * c - ahead * s, y + right * s + ahead * c);
    final corners = [
      corner(-1, -1),
      corner(1, -1),
      corner(1, 1),
      corner(-1, 1),
    ];
    // The eye is lower than the roof, so only two walls show: those whose
    // middle is nearest.
    final walls = [
      for (var i = 0; i < 4; i++) (corners[i], corners[(i + 1) % 4]),
    ]..sort((a, b) => (a.$1 + a.$2).distance.compareTo((b.$1 + b.$2).distance));
    for (final (index, (from, to)) in walls.take(2).toList().indexed) {
      void band(double low, double high, Color color) => canvas.drawPath(
        Path()..addPolygon([
          for (final (at, up) in [
            (from, low),
            (to, low),
            (to, high),
            (from, high),
          ])
            project(at.dx, at.dy, up * _kaabaHeight)!,
        ], true),
        Paint()..color = color,
      );
      final isLit = index == 0;
      band(0, 1, isLit ? const Color(0xFF26282C) : const Color(0xFF121416));
      // At the height it has in the icon.
      band(0.6, 0.75, isLit ? kaabaGold : const Color(0xFFB08A3E));
    }
  }

  /// The Kaaba is out of view: its icon waits at the side to turn to.
  void _drawAside(Canvas canvas, Size size, {required bool isRight}) {
    final side = isRight ? 1 : -1;
    final edge = isRight ? size.width : 0.0;
    final y = horizon - 2;
    canvas.drawCircle(
      Offset(edge - side * 52, y),
      64,
      Paint()
        ..shader = ui.Gradient.radial(Offset(edge - side * 52, y), 64, [
          tones.accent.withValues(alpha: 0.4),
          tones.accent.withValues(alpha: 0),
        ]),
    );
    paintKaabaIcon(canvas, Offset(edge - side * 54, y), edge: tones.ink);
    canvas.drawPath(
      Path()
        ..moveTo(edge - side * 23, y - 9)
        ..lineTo(edge - side * 14, y)
        ..lineTo(edge - side * 23, y + 9),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = tones.ink,
    );
  }

  /// Where the phone points: a line that becomes a tick.
  void _drawMark(Canvas canvas, double middle) {
    final center = Offset(middle, horizon - 84);
    if (confirmed < 1) {
      canvas.drawLine(
        center - const Offset(0, 14),
        center + const Offset(0, 14),
        Paint()
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..color = tones.ink.withValues(alpha: 1 - confirmed),
      );
    }
    if (confirmed == 0) return;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(confirmed)
      ..drawCircle(Offset.zero, 24, Paint()..color = tones.accent)
      ..drawPath(
        Path()
          ..moveTo(-10, 0.5)
          ..lineTo(-3, 7.5)
          ..lineTo(10.5, -7),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = tones.sky.first,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_QiblaScenePainter old) =>
      old.heading != heading ||
      old.turn != turn ||
      old.hasDirection != hasDirection ||
      old.reveal != reveal ||
      old.confirmed != confirmed ||
      old.hasGround != hasGround ||
      old.horizon != horizon ||
      old.letter != letter ||
      old.letterStyle != letterStyle ||
      old.tones != tones;
}

const kaabaGold = Color(0xFFE0B252);

/// The Kaaba as an icon, always upright.
void paintKaabaIcon(
  Canvas canvas,
  Offset center, {
  required Color edge,
  double side = 40,
}) {
  final cube = Rect.fromCenter(center: center, width: side, height: side);
  final shape = RRect.fromRectAndRadius(cube, Radius.circular(side * 0.175));
  canvas
    ..drawRRect(shape, Paint()..color = const Color(0xFF17181A))
    ..drawRect(
      Rect.fromLTWH(cube.left, cube.top + side * 0.25, side, side * 0.15),
      Paint()..color = kaabaGold,
    )
    ..drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side < 20 ? 1 : 1.5
        ..color = edge.withValues(alpha: 0.8),
    );
}

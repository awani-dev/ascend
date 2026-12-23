import 'dart:math';

import 'package:ascend/core/motion.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// The heading as shown: it moves on every frame towards the latest one,
/// however rarely the sensor speaks. Null until the first.
class SmoothHeading extends ValueNotifier<double?> {
  new(TickerProvider vsync) : super(null) {
    _ticker = vsync.createTicker(_onTick);
  }

  /// Most of the way in this time: steady, without being seen to trail.
  static const _seconds = 0.045;

  late final Ticker _ticker;
  double _target = 0;
  Duration _last = Duration.zero;

  void moveTo(double heading) {
    _target = heading;
    if (value == null) {
      // The first one is where the phone is, not somewhere to swing to.
      value = heading;
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final left = turnBetween(value!, _target);
    if (left.abs() < 0.05) {
      value = _target;
      _ticker.stop();
    } else {
      value = (value! + left * (1 - exp(-seconds / _seconds)) + 360) % 360;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// Degrees from [from] to [to] the short way, positive to the right.
double turnBetween(double from, double to) => ((to - from + 540) % 360) - 180;

/// What the compass can say at the moment.
enum QiblaState {
  /// The sensor has not spoken yet. The dial is there, without a direction.
  waiting,

  /// No sensor: a drawing with north at the top.
  still,

  /// The sensor cannot be trusted. The dial shows how to calibrate it.
  unreliable,
  turning,
  facing,
}

/// The user stands in the middle, and a beam leads to the Kaaba on the rim. It
/// is as wide as the compass is uncertain. The frame at the top is where the
/// phone points: the user turns until the Kaaba sits in it.
class QiblaCompass extends StatelessWidget {
  const new({
    required this.heading,
    required this.bearing,
    required this.state,
    required this.errorDegrees,
    required this.north,
    super.key,
  });

  final SmoothHeading heading;

  /// Degrees from north to the Qibla.
  final double bearing;
  final QiblaState state;

  /// To either side of the Qibla.
  final double errorDegrees;

  /// The letter for north.
  final String north;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screen = MediaQuery.sizeOf(context);
    final size = min(
      min(screen.width - 40, 360),
      max(screen.height * 0.5, 220),
    ).toDouble();
    final isFacing = state == QiblaState.facing;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(_DialPainter.inset),
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.long),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFacing
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
              ),
            ),
          ),
          RepaintBoundary(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: state == QiblaState.waiting ? 0 : 1),
              duration: Motion.of(context, Motion.medium),
              curve: Motion.curve,
              builder: (_, reveal, _) => AnimatedBuilder(
                animation: heading,
                builder: (_, _) {
                  final shown = heading.value ?? 0;
                  final turn = turnBetween(shown, bearing) * pi / 180;
                  return CustomPaint(
                    painter: _DialPainter(
                      state: state,
                      reveal: reveal,
                      // Within reach of the frame, it is drawn into it.
                      turn: isFacing ? turn * 0.3 : turn,
                      north: -shown * pi / 180,
                      spread: errorDegrees.clamp(6, 45) * pi / 180,
                      letter: north,
                      letterStyle: theme.textTheme.titleMedium!.copyWith(
                        color: isFacing
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                      ring: isFacing ? colors.primary : colors.outlineVariant,
                      accent: colors.primary,
                      beam: isFacing
                          ? colors.onPrimaryContainer
                          : colors.primary,
                      page: colors.surface,
                      edge: colors.onSurface,
                    ),
                  );
                },
              ),
            ),
          ),
          Center(
            child: AnimatedSwitcher(
              duration: Motion.of(context, Motion.medium),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: switch (state) {
                QiblaState.unreliable => _FigureEight(
                  key: const ValueKey('eight'),
                  size: size * 0.5,
                ),
                QiblaState.facing => _Badge(
                  key: const ValueKey('facing'),
                  icon: Icons.check_outlined,
                  color: colors.primary,
                  ink: colors.onPrimary,
                ),
                // The phone itself, always pointing up.
                QiblaState.waiting ||
                QiblaState.turning ||
                QiblaState.still => _Badge(
                  key: const ValueKey('phone'),
                  icon: state == QiblaState.still
                      ? Icons.person_outlined
                      : Icons.navigation_outlined,
                  color: colors.surfaceContainerHighest,
                  ink: colors.onSurface,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.ink,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Icon(icon, size: 32, color: ink),
    ),
  );
}

/// A phone that moves along a figure of eight, as the user should move theirs.
class _FigureEight extends StatefulWidget {
  const new({required this.size, super.key});
  final double size;

  @override
  State<_FigureEight> createState() => _FigureEightState();
}

class _FigureEightState extends State<_FigureEight>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.08;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.size, widget.size * 0.5),
        painter: _FigureEightPainter(
          progress: _controller,
          track: colors.outlineVariant,
          phone: colors.primary,
          page: colors.surfaceContainerLow,
        ),
      ),
    );
  }
}

class _FigureEightPainter extends CustomPainter {
  new({
    required this.progress,
    required this.track,
    required this.phone,
    required this.page,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color track;
  final Color phone;
  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    Offset at(double share) {
      final angle = share * 2 * pi;
      return Offset(
        sin(angle) * size.width / 2,
        sin(2 * angle) * size.height / 2,
      );
    }

    final path = Path()..moveTo(0, 0);
    for (var i = 1; i <= 72; i++) {
      final point = at(i / 72);
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..color = track,
    );

    final here = at(progress.value);
    final ahead = at(progress.value + 0.01) - here;
    canvas
      ..translate(here.dx, here.dy)
      ..rotate(ahead.direction + pi / 2);
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 22, height: 38),
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(body, Paint()..color = page)
      ..drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = phone,
      );
  }

  @override
  bool shouldRepaint(_FigureEightPainter old) =>
      old.track != track || old.phone != phone || old.page != page;
}

class _DialPainter extends CustomPainter {
  const new({
    required this.state,
    required this.reveal,
    required this.turn,
    required this.north,
    required this.spread,
    required this.letter,
    required this.letterStyle,
    required this.ring,
    required this.accent,
    required this.beam,
    required this.page,
    required this.edge,
  });

  /// From the edge to the ring: room for the frame.
  static const inset = 32.0;

  final QiblaState state;

  /// How far the direction has appeared, from 0 to 1.
  final double reveal;

  /// Radians from the top.
  final double turn;
  final double north;

  /// Half the width of the beam, in radians.
  final double spread;
  final String letter;
  final TextStyle letterStyle;
  final Color ring;
  final Color accent;
  final Color beam;
  final Color page;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2 - inset;
    final dial = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.translate(size.width / 2, size.height / 2);
    Offset at(double angle, double distance) =>
        Offset.fromDirection(angle - pi / 2, distance);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawCircle(Offset.zero, radius, line(ring, 3));
    // A direction that cannot be trusted is not shown.
    final hasDirection = state != QiblaState.unreliable && reveal > 0;
    void fadeIn(VoidCallback draw) {
      if (!hasDirection) return;
      if (reveal >= 1) return draw();
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, reveal));
      draw();
      canvas.restore();
    }

    fadeIn(() {
      // The beam reaches out from the user as it appears.
      final reach = Rect.fromCircle(
        center: Offset.zero,
        radius: radius * (0.4 + 0.6 * reveal),
      );
      canvas
        ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..arcTo(reach, turn - pi / 2 - spread, spread * 2, false)
            ..close(),
          Paint()
            ..shader = RadialGradient(
              colors: [
                beam.withValues(alpha: 0.06),
                beam.withValues(alpha: 0.42),
              ],
            ).createShader(reach),
        )
        ..drawLine(
          at(north, radius - 5),
          at(north, radius - 13),
          line(letterStyle.color!, 3),
        );
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(text: letter, style: letterStyle),
      )..layout();
      text.paint(
        canvas,
        at(north, radius - 30) - Offset(text.width / 2, text.height / 2),
      );
      text.dispose();
      // The way still to turn, along the rim.
      if (state == QiblaState.turning) {
        canvas.drawArc(dial, -pi / 2, turn * reveal, false, line(accent, 7));
      }
    });
    if (state != QiblaState.still) {
      // The frame it ends in.
      final frame = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -radius), width: 56, height: 56),
        const Radius.circular(15),
      );
      canvas
        ..drawRRect(frame, Paint()..color = page)
        ..drawRRect(
          frame,
          line(state == QiblaState.unreliable ? ring : accent, 3.5),
        );
    }
    fadeIn(() => _drawKaaba(canvas, at(turn, radius)));
  }

  /// Always upright, so that it is recognised at any angle.
  void _drawKaaba(Canvas canvas, Offset center) {
    const side = 40.0;
    final cube = Rect.fromCenter(center: center, width: side, height: side);
    final shape = RRect.fromRectAndRadius(cube, const Radius.circular(7));
    const gold = Color(0xFFE0B252);
    canvas
      ..drawRRect(shape, Paint()..color = const Color(0xFF17181A))
      ..drawRect(
        Rect.fromLTWH(cube.left, cube.top + 10, side, 6),
        Paint()..color = gold,
      )
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = edge.withValues(alpha: 0.8),
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.state != state ||
      old.reveal != reveal ||
      old.turn != turn ||
      old.north != north ||
      old.spread != spread ||
      old.letter != letter ||
      old.letterStyle != letterStyle ||
      old.ring != ring ||
      old.accent != accent ||
      old.beam != beam ||
      old.page != page ||
      old.edge != edge;
}

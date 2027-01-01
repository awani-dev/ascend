import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:material_ui/material_ui.dart';

/// The wavy progress indicators of Material 3 Expressive, which Flutter does
/// not have. Measures and paths are those of Compose. What they show has to be
/// said in words beside them, as screen readers are told nothing.
const _stroke = 4.0;

/// Between the wave and what is left of the track.
const _gap = 4.0;

class WavyLine extends StatelessWidget {
  const new({
    required this.value,
    required this.color,
    required this.trackColor,
    super.key,
  });

  /// From 0 to 1.
  final double value;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 10,
    child: _Wave(
      value: value,
      period: const Duration(seconds: 1),
      painter: (phase, amplitude) => _LinePainter(
        value: value.clamp(0, 1),
        phase: phase,
        amplitude: amplitude,
        color: color,
        trackColor: trackColor,
        isRightToLeft: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class WavyRing extends StatelessWidget {
  const new({required this.value, super.key});

  /// From 0 to 1.
  final double value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 48,
      child: _Wave(
        value: value,
        // Each wave moves on to the place of the next within a second.
        period: const Duration(seconds: _RingPainter.waves),
        painter: (phase, amplitude) => _RingPainter(
          value: value.clamp(0, 1),
          phase: phase,
          amplitude: amplitude,
          color: colors.primary,
          trackColor: colors.secondaryContainer,
        ),
      ),
    );
  }
}

/// Moves a wave on for as long as it can be seen. It is flat near the start
/// and the end, and stands still with reduced motion.
class _Wave extends StatefulWidget {
  const new({required this.value, required this.period, required this.painter});

  final double value;
  final Duration period;
  final CustomPainter Function(Animation<double> phase, double amplitude)
  painter;

  @override
  State<_Wave> createState() => _WaveState();
}

class _WaveState extends State<_Wave> with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _move();
  }

  @override
  void didUpdateWidget(_Wave old) {
    super.didUpdateWidget(old);
    _move();
  }

  bool get _isFlat => widget.value <= 0.1 || widget.value >= 0.95;

  void _move() {
    final isMoving = !_isFlat && !MediaQuery.disableAnimationsOf(context);
    if (isMoving == _phase.isAnimating) return;
    isMoving ? _phase.repeat() : _phase.stop();
  }

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  // What lies around it is not drawn again with each step of the wave.
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder(
      tween: Tween<double>(end: _isFlat ? 0 : 1),
      duration: Motion.of(context, const Duration(milliseconds: 500)),
      curve: Curves.fastOutSlowIn,
      builder: (_, amplitude, _) => CustomPaint(
        size: Size.infinite,
        painter: widget.painter(_phase, amplitude),
      ),
    ),
  );
}

Paint _pen(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = _stroke
  ..strokeCap = StrokeCap.round;

@immutable
class _LinePainter extends CustomPainter {
  const new({
    required this.value,
    required this.phase,
    required this.amplitude,
    required this.color,
    required this.trackColor,
    required this.isRightToLeft,
  }) : super(repaint: phase);

  static const _wavelength = 40.0;

  final double value;
  final Animation<double> phase;
  final double amplitude;
  final Color color;
  final Color trackColor;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    const cap = _stroke / 2;
    final middle = size.height / 2;
    final right = size.width - cap;
    final head = (value * size.width).clamp(cap, right);
    final isSeen = value * size.width >= cap;
    final gap = isSeen ? math.min(head - cap, _gap) + _stroke : 0.0;
    if (head + gap < right) {
      canvas.drawLine(
        Offset(head + gap, middle),
        Offset(right, middle),
        _pen(trackColor),
      );
    }
    canvas.drawCircle(Offset(right, middle), cap, Paint()..color = color);
    if (!isSeen) return;

    final wave = Path();
    var control = (size.height - _stroke) * amplitude;
    for (var x = 0.0; x < size.width + _wavelength; x += _wavelength / 2) {
      wave.quadraticBezierTo(
        x + _wavelength / 4,
        control,
        x + _wavelength / 2,
        0,
      );
      control = -control;
    }
    final metric = wave.computeMetrics().single;
    final scale = metric.length / wave.getBounds().width;
    final shift = phase.value * _wavelength;
    canvas
      ..translate(-shift, middle)
      ..drawPath(
        metric.extractPath((cap + shift) * scale, (head + shift) * scale),
        _pen(color),
      );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.value != value ||
      old.amplitude != amplitude ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.isRightToLeft != isRightToLeft;
}

@immutable
class _RingPainter extends CustomPainter {
  const new({
    required this.value,
    required this.phase,
    required this.amplitude,
    required this.color,
    required this.trackColor,
  }) : super(repaint: phase);

  /// As many waves of 15 as fit around a ring of 48.
  static const waves = 9;

  static final _circle = MaterialShapeBorder(
    shape: RoundedPolygon.circle(numVertices: waves).normalized(),
  );
  static final _star = MaterialShapeBorder(
    shape: RoundedPolygon.star(
      numVerticesPerRadius: waves,
      innerRadius: 0.75,
      rounding: const CornerRounding(radius: 0.35, smoothing: 0.4),
      innerRounding: const CornerRounding(radius: 0.5),
    ).normalized(),
  );

  final double value;
  final Animation<double> phase;
  final double amplitude;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final diameter = size.shortestSide - _stroke;
    final arc = Rect.fromCircle(center: center, radius: diameter / 2);
    const top = -math.pi / 2;
    final round = math.pi * diameter;
    final done = value * round;
    final space = math.min(done, _stroke) + math.min(done, _gap);
    final left = round - done - 2 * space;
    if (left > 0) {
      canvas.drawArc(
        arc,
        top + (done + space) / round * 2 * math.pi,
        left / round * 2 * math.pi,
        false,
        _pen(trackColor),
      );
    }
    if (done <= 0) return;
    if (amplitude == 0) {
      canvas.drawArc(arc, top, value * 2 * math.pi, false, _pen(color));
      return;
    }

    final shape = ShapeBorder.lerp(
      _circle,
      _star,
      amplitude,
    )!.getOuterPath(Rect.fromCircle(center: Offset.zero, radius: diameter / 2));
    final metric = shape.computeMetrics().first;
    final lap = metric.length;
    final start = phase.value * lap;
    final end = start + value * lap;
    final part = metric.extractPath(start, math.min(end, lap));
    // The shape ends where it began.
    if (end > lap) {
      part.extendWithPath(metric.extractPath(0, end - lap), Offset.zero);
    }
    canvas
      ..translate(center.dx, center.dy)
      // The shape begins at its right.
      ..rotate(top - phase.value * 2 * math.pi)
      ..drawPath(part, _pen(color));
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.amplitude != amplitude ||
      old.color != color ||
      old.trackColor != trackColor;
}

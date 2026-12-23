import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The stretch of day or night that contains now.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  bool isDay,

  /// Prayers that fall between [start] and [end].
  List<DateTime> marks,
});

/// How the moon looks tonight.
typedef MoonLook = ({double phase, bool isSouthern});

/// The sun crossing the sky from sunrise to Maghrib, or the moon from Maghrib
/// to sunrise, where it stands right now. It rises from behind the land, which
/// has the colour of the page below. [child] sits under the arc.
///
/// Dragging along the arc shows other moments through [onPreview]. Letting go
/// returns to now.
class SkyArc extends StatefulWidget {
  const new({
    required this.span,
    required this.now,
    required this.preview,
    required this.onPreview,
    required this.sky,
    required this.moon,
    required this.child,
    super.key,
  });

  final SkySpan span;
  final DateTime now;
  final DateTime? preview;
  final ValueChanged<DateTime?> onPreview;
  final Sky sky;
  final MoonLook moon;
  final Widget child;

  @override
  State<SkyArc> createState() => _SkyArcState();
}

class _SkyArcState extends State<SkyArc> with TickerProviderStateMixin {
  static const _riseTime = Duration(milliseconds: 1400);

  /// Carries the sun up to its place when the page opens.
  late final _rise = AnimationController(vsync: this, duration: _riseTime);
  late final _climb = CurvedAnimation(
    parent: _rise,
    curve: Curves.easeInOutCubic,
  );

  /// Turns the rays and breathes the glow. Flutter pauses it in hidden tabs.
  late final _shine = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  /// Takes the sun back to now after a drag.
  late final _return = AnimationController(vsync: this, duration: Motion.long)
    ..addListener(_stepBack);
  DateTime? _released;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rise.duration = Motion.of(context, _riseTime);
    _return.duration = Motion.of(context, Motion.long);
    if (MediaQuery.disableAnimationsOf(context)) {
      _rise.value = 1;
      _shine.stop();
    } else {
      if (_rise.value == 0) _rise.forward();
      if (!_shine.isAnimating) _shine.repeat();
    }
  }

  @override
  void didUpdateWidget(SkyArc old) {
    super.didUpdateWidget(old);
    if (old.span.isDay != widget.span.isDay &&
        !MediaQuery.disableAnimationsOf(context)) {
      _rise.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _climb.dispose();
    _rise.dispose();
    _shine.dispose();
    _return.dispose();
    super.dispose();
  }

  void _drag(double x, double width) {
    _return.stop();
    final radius = width / 2 - _SkyPainter.margin;
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final across = ((width / 2 - x) / radius).clamp(-1.0, 1.0);
    final fraction = math.acos(rightToLeft ? -across : across) / math.pi;
    final (:start, :end, isDay: _, :marks) = widget.span;
    final at = start.add(end.difference(start) * fraction);
    // A tick under the finger each time the sun passes a prayer.
    final before = widget.preview ?? widget.now;
    if (marks.any((mark) => mark.isAfter(before) != mark.isAfter(at))) {
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onPreview(at);
  }

  void _release() {
    _released = widget.preview;
    if (_released == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onPreview(null);
    } else {
      _return.forward(from: 0);
    }
  }

  void _stepBack() {
    final from = _released;
    if (from == null) return;
    final t = Curves.easeInOutCubic.transform(_return.value);
    widget.onPreview(t == 1 ? null : from.add(widget.now.difference(from) * t));
  }

  @override
  Widget build(BuildContext context) {
    final (:start, :end, :isDay, :marks) = widget.span;
    double fraction(DateTime at) =>
        (at.difference(start).inSeconds / end.difference(start).inSeconds)
            .clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height =
            [
              width * 0.47,
              240.0,
              // Leaves room for the rest when the phone lies on its side.
              MediaQuery.sizeOf(context).height * 0.4,
            ].reduce(math.min) +
            _SkyPainter.landHeight;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragUpdate: (details) =>
              _drag(details.localPosition.dx, width),
          onHorizontalDragEnd: (_) => _release(),
          onHorizontalDragCancel: _release,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _SkyPainter(
                        climb: _climb,
                        shine: _shine,
                        fraction: fraction(widget.preview ?? widget.now),
                        marks: marks.map(fraction).toList(),
                        isDay: isDay,
                        moon: widget.moon,
                        rightToLeft:
                            Directionality.of(context) == TextDirection.rtl,
                        sky: widget.sky,
                        land: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: width * 0.2,
                  right: width * 0.2,
                  top: height * 0.38,
                  bottom: _SkyPainter.landHeight + 14,
                  child: widget.child,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SkyPainter extends CustomPainter {
  new({
    required this.climb,
    required this.shine,
    required this.fraction,
    required this.marks,
    required this.isDay,
    required this.moon,
    required this.rightToLeft,
    required this.sky,
    required this.land,
  }) : super(repaint: Listenable.merge([climb, shine]));

  final Animation<double> climb;
  final Animation<double> shine;
  final double fraction;
  final List<double> marks;
  final bool isDay;
  final MoonLook moon;
  final bool rightToLeft;
  final Sky sky;
  final Color land;

  static const landHeight = 26.0;
  static const _glowRoom = 48.0;
  static const margin = 40.0;
  static const _bodyRadius = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    // The glow must not reach the page below the land.
    // The glow may reach up behind the title. A little further down than its
    // own edge, the land leaves no line above the page.
    canvas.clipRect(Rect.fromLTRB(0, -_glowRoom, size.width, size.height + 1));
    final horizon = size.height - landHeight;
    final center = Offset(size.width / 2, horizon);
    final radiusX = size.width / 2 - margin;
    final radiusY = horizon - margin;
    final oval = Rect.fromCenter(
      center: center,
      width: radiusX * 2,
      height: radiusY * 2,
    );
    Offset at(double t) => Offset(
      center.dx - radiusX * math.cos(math.pi * t) * (rightToLeft ? -1 : 1),
      center.dy - radiusY * math.sin(math.pi * t),
    );
    final now = fraction * climb.value;
    final turn = shine.value * 2 * math.pi;
    // Three breaths in one turn of the rays.
    final breath = (math.sin(turn * 3) + 1) / 2;
    final light = isDay ? sunColor : Colors.white;

    if (sky.darkness > 0) {
      for (final (index, (x, y)) in skyStars.indexed) {
        final twinkle = (math.sin(turn * 5 + index * 1.7) + 1) / 2;
        canvas.drawCircle(
          Offset(size.width * x, horizon * y),
          index.isEven ? 1.0 : 1.5,
          Paint()
            ..color = Colors.white.withValues(
              alpha: sky.darkness * (0.25 + 0.55 * twinkle),
            ),
        );
      }
    }

    // The way it takes and how far it has come, open around the body itself.
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    void path(double from, double to, Color color) {
      if (to <= from) return;
      canvas.drawArc(
        oval,
        rightToLeft ? -math.pi * from : math.pi * (1 + from),
        math.pi * (to - from) * (rightToLeft ? -1 : 1),
        false,
        line..color = color,
      );
    }

    final gap = (_bodyRadius + 9) / (math.pi * (radiusX + radiusY) / 2);
    path(0, now - gap, light);
    path(now + gap, 1, Colors.white.withValues(alpha: 0.32));
    for (final t in marks) {
      if ((t - now).abs() < gap) continue;
      canvas.drawCircle(
        at(t),
        5,
        Paint()..color = t <= now ? light : Colors.white,
      );
    }

    final body = at(now);
    final glow = _bodyRadius * (3.4 + 0.5 * breath);
    canvas.drawCircle(
      body,
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            light.withValues(alpha: isDay ? 0.55 : 0.28),
            light.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: body, radius: glow)),
    );
    if (isDay) {
      _drawSun(canvas, body, turn, breath);
    } else {
      paintMoon(
        canvas,
        body,
        _bodyRadius,
        phase: moon.phase,
        isSouthern: moon.isSouthern,
        lit: moonColor,
        shade: Color.lerp(sky.middle, Colors.white, 0.16)!,
      );
    }

    // The land comes last, so the sun sinks behind the page.
    canvas
      ..drawPath(
        landPath(size, horizon + 6, 22, 3.4),
        Paint()..color = Color.lerp(sky.horizon, land, 0.6)!,
      )
      ..drawPath(landPath(size, horizon + 14, 18, 0.6), Paint()..color = land);
  }

  void _drawSun(Canvas canvas, Offset center, double turn, double breath) {
    final ray = Paint()
      ..color = sunColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final direction = Offset.fromDirection(turn + i * math.pi / 6);
      canvas.drawLine(
        center + direction * (_bodyRadius + 0.5),
        center + direction * (_bodyRadius + 3 + 2 * breath),
        ray,
      );
    }
    canvas.drawCircle(center, _bodyRadius - 3.5, Paint()..color = sunColor);
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.fraction != fraction ||
      old.isDay != isDay ||
      old.moon != moon ||
      old.rightToLeft != rightToLeft ||
      old.sky != sky ||
      old.land != land;
}

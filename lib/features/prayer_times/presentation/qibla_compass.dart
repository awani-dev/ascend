import 'dart:math';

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
  /// The sensor has not spoken yet. The view is there, without a direction.
  waiting,

  /// No sensor: the globe, with north at the top.
  still,

  /// The sensor cannot be trusted. The view shows how to calibrate it.
  unreliable,

  /// A rough direction, shown faintly. It is never confirmed.
  approximate,
  turning,
  facing,
}

/// A phone that moves along a figure of eight, as the user should move theirs.
class FigureEight extends StatefulWidget {
  const new({required this.size, super.key});
  final double size;

  @override
  State<FigureEight> createState() => _FigureEightState();
}

class _FigureEightState extends State<FigureEight>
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
          track: colors.outline,
          phone: colors.primary,
          page: colors.surface,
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

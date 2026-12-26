import 'dart:math';

import 'package:ascend/core/angles.dart';
import 'package:ascend/core/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Icons with parts that move, or that Material lacks.
enum Glyph {
  clock,
  book,
  hands,
  alarm,
  gear,
  dawn,
  sunrise,
  morningSun,
  afternoonSun,
  sunset,
  midnight,
  lastThird,
  bell,
  bellSilent,
}

/// A [Glyph] sized and coloured like an [Icon], with the line weight of the
/// outlined Material icons.
class DrawnIcon extends StatelessWidget {
  const new(this.glyph, {this.progress = 1, super.key});

  final Glyph glyph;

  /// How far its movement has come. At 1 it looks as it does at rest.
  final double progress;

  @override
  Widget build(BuildContext context) => switch (glyph) {
    // Rings, then settles.
    Glyph.alarm => Transform.rotate(
      angle: sin(progress * 6 * pi) * (1 - progress) * 0.35,
      child: const Icon(Icons.alarm_outlined),
    ),
    _ => _paint(context),
  };

  Widget _paint(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _GlyphPainter(
        glyph: glyph,
        progress: progress,
        color: (theme.color ?? Colors.black).withValues(
          alpha: (theme.color?.a ?? 1) * (theme.opacity ?? 1),
        ),
      ),
    );
  }
}

/// A [DrawnIcon] that moves once each time it becomes [selected].
class NavIcon extends StatefulWidget {
  const new(this.glyph, {required this.selected, super.key});

  final Glyph glyph;
  final bool selected;

  @override
  State<NavIcon> createState() => _NavIconState();
}

class _NavIconState extends State<NavIcon> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 600);

  late final _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );

  @override
  void didUpdateWidget(NavIcon old) {
    super.didUpdateWidget(old);
    if (!widget.selected || old.selected) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller
      ..duration = Motion.of(context, _duration)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, _) => DrawnIcon(widget.glyph, progress: _controller.value),
  );
}

/// Draws on a 24 by 24 grid.
class _GlyphPainter extends CustomPainter {
  const new({required this.glyph, required this.progress, required this.color});

  final Glyph glyph;
  final double progress;
  final Color color;

  /// The left hand in one line: thumb, palm, then the fingers. The thumbs are
  /// on the outside, as in dua.
  static final Path _hand = Path()
    ..moveTo(3, 9.8)
    ..cubicTo(3.2, 16.4, 5.6, 20.2, 10.2, 20.6)
    ..cubicTo(10.4, 14.4, 9.6, 8.8, 7.2, 3.8);

  /// The eight-pointed star of the app as a gear, with rounded corners.
  static final Path _gear = () {
    Offset corner(int i) =>
        const Offset(12, 12) +
        Offset.fromDirection(i * pi / 8, i.isEven ? 10 : 7.65);
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final at = corner(i);
      final cut = i.isEven ? 1.3 : 0.7;
      Offset towards(Offset other) =>
          at + Offset.fromDirection((other - at).direction, cut);
      final from = towards(corner(i - 1));
      final to = towards(corner(i + 1));
      i == 0 ? path.moveTo(from.dx, from.dy) : path.lineTo(from.dx, from.dy);
      path.quadraticBezierTo(at.dx, at.dy, to.dx, to.dy);
    }
    return path..close();
  }();

  /// Outline, rim, knob and clapper.
  static final Path _bell = Path()
    ..moveTo(4.5, 17.5)
    ..lineTo(19.5, 17.5)
    ..moveTo(6.5, 17.5)
    ..lineTo(6.5, 11)
    ..cubicTo(6.5, 7.4, 8.8, 5, 12, 5)
    ..cubicTo(15.2, 5, 17.5, 7.4, 17.5, 11)
    ..lineTo(17.5, 17.5)
    ..moveTo(12, 3.5)
    ..lineTo(12, 5)
    ..moveTo(10.8, 21)
    ..lineTo(13.2, 21);

  /// The left page and the spine.
  static final Path _page = Path()
    ..moveTo(12, 6.6)
    ..cubicTo(9.6, 4.9, 6, 4.4, 2.8, 5.2)
    ..lineTo(2.8, 18.6)
    ..cubicTo(6, 17.8, 9.6, 18.3, 12, 20)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final eased = Curves.easeOutBack.transform(progress);
    switch (glyph) {
      case Glyph.book:
        // Opens from nearly closed.
        _mirrored(canvas, () {
          canvas
            ..translate(12, 0)
            ..scale(0.2 + 0.8 * eased, 1)
            ..translate(-12, 0)
            ..drawPath(_page, line);
        });
      case Glyph.hands:
        // Rise and open, from side by side.
        canvas.translate(0, 3 * (1 - eased));
        _mirrored(canvas, () {
          canvas
            ..translate(12, 20)
            ..rotate(0.12 * (1 - eased))
            ..translate(-12, -20)
            ..drawPath(_hand, line);
        });
      case Glyph.dawn:
        _halfSun(canvas, line);
        _rays(canvas, line, const Offset(12, 17), 8, const [-150, -90, -30]);
      case Glyph.sunrise || Glyph.sunset:
        _halfSun(canvas, line);
        final tip = glyph == Glyph.sunrise ? 3.0 : 9.0;
        canvas
          ..drawLine(const Offset(12, 3), const Offset(12, 9), line)
          ..drawPath(
            Path()
              ..moveTo(9, 6)
              ..lineTo(12, tip)
              ..lineTo(15, 6),
            line,
          );
      case Glyph.morningSun || Glyph.afternoonSun:
        // Climbing on one side, going down on the other.
        final center = Offset(glyph == Glyph.morningSun ? 9 : 15, 11);
        canvas
          ..drawLine(const Offset(3, 20.5), const Offset(21, 20.5), line)
          ..drawCircle(center, 3.2, line);
        _rays(canvas, line, center, 6.4, const [-180, -135, -90, -45, 0]);
      case Glyph.midnight:
        // High in the sky, with a star.
        _crescent(canvas, line, const Offset(10.6, 13.2), 7.6);
        canvas
          ..drawLine(const Offset(18.6, 3), const Offset(18.6, 7.8), line)
          ..drawLine(const Offset(16.2, 5.4), const Offset(21, 5.4), line);
      case Glyph.lastThird:
        // Low over the land, as the night ends.
        _crescent(canvas, line, const Offset(12, 10), 6.4);
        canvas.drawLine(const Offset(3, 20.5), const Offset(21, 20.5), line);
      case Glyph.bell:
        canvas.drawPath(_bell, line);
      case Glyph.bellSilent:
        // A gap along one side keeps the stroke apart from the bell.
        canvas
          ..saveLayer(const Rect.fromLTWH(-2, -2, 28, 28), Paint())
          ..drawPath(_bell, line)
          ..drawLine(
            const Offset(4.2, 2.8),
            const Offset(22, 20.6),
            Paint()
              ..blendMode = BlendMode.clear
              ..strokeWidth = 4,
          )
          ..drawLine(const Offset(3.5, 3.5), const Offset(21, 21), line)
          ..restore();
      case Glyph.gear:
        // Half a turn, after which it looks the same.
        canvas
          ..translate(12, 12)
          ..rotate(Curves.easeInOutCubic.transform(progress) * pi)
          ..translate(-12, -12)
          ..drawPath(_gear, line)
          ..drawCircle(const Offset(12, 12), 3, line);
      case Glyph.clock || Glyph.alarm:
        // The long hand goes round once.
        final angle = Curves.easeInOutCubic.transform(progress) * 2 * pi;
        const center = Offset(12, 12);
        canvas
          ..drawCircle(center, 9, line)
          ..drawLine(center, const Offset(15.6, 14.2), line)
          ..drawLine(
            center,
            center + Offset(sin(angle), -cos(angle)) * 5,
            line,
          );
    }
  }

  /// A sun half under the horizon.
  void _halfSun(Canvas canvas, Paint line) => canvas
    ..drawLine(const Offset(3, 20.5), const Offset(21, 20.5), line)
    ..drawArc(
      Rect.fromCircle(center: const Offset(12, 17), radius: 4),
      pi,
      pi,
      false,
      line,
    );

  void _crescent(Canvas canvas, Paint line, Offset center, double radius) =>
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
          Path()..addOval(
            Rect.fromCircle(
              center: center + Offset(radius, -radius) * 0.55,
              radius: radius * 0.86,
            ),
          ),
        ),
        line,
      );

  /// Short lines away from [center], starting at [from], in [degrees].
  void _rays(
    Canvas canvas,
    Paint line,
    Offset center,
    double from,
    List<int> degrees,
  ) {
    for (final angle in degrees) {
      final way = Offset.fromDirection(radians(angle.toDouble()));
      canvas.drawLine(center + way * from, center + way * (from + 1.2), line);
    }
  }

  /// Draws the left half, then its mirror image.
  void _mirrored(Canvas canvas, VoidCallback draw) {
    canvas.save();
    draw();
    canvas
      ..restore()
      ..save()
      ..translate(24, 0)
      ..scale(-1, 1);
    draw();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.color != color || old.progress != progress || old.glyph != glyph;
}

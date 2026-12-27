import 'dart:math' as math;

import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// An icon on a soft tonal square, used at the start of rows.
class IconBadge extends StatelessWidget {
  const new(IconData this.icon, {this.highlighted = false, super.key})
    : art = null;

  /// Shows [art], which follows the [IconTheme], in place of an icon.
  const new art(Widget this.art, {this.highlighted = false, super.key})
    : icon = null;

  final IconData? icon;
  final Widget? art;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: highlighted ? colors.primary : colors.secondaryContainer,
        borderRadius: Corners.badge,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: 22,
          color: highlighted ? colors.onPrimary : colors.onSecondaryContainer,
        ),
        child: Center(child: art ?? Icon(icon)),
      ),
    );
  }
}

/// A number in an eight-pointed star, the sign that divides the Quran.
class StarBadge extends StatelessWidget {
  const new(String this.text, {this.filled = false, super.key})
    : icon = null,
      size = 44;

  const new icon(
    IconData this.icon, {
    required this.size,
    this.filled = false,
    super.key,
  }) : text = null;

  final String? text;
  final IconData? icon;
  final double size;

  /// Marks what is finished.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = filled ? colors.onPrimary : colors.onSurface;
    return CustomPaint(
      painter: _StarPainter(
        fill: filled ? colors.primary : colors.surfaceContainerHigh,
        edge: colors.primary,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: EdgeInsets.all(size / 4),
          child: FittedBox(
            fit: icon == null ? BoxFit.scaleDown : BoxFit.contain,
            child: icon == null
                ? Text(
                    text!,
                    style: theme.textTheme.titleSmall?.copyWith(color: ink),
                  )
                : Icon(icon, color: ink),
          ),
        ),
      ),
    );
  }
}

/// The same star, large and faint behind [child].
class StarBackdrop extends StatelessWidget {
  const new({
    required this.size,
    required this.color,
    required this.child,
    super.key,
  });

  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _StarPainter(
      fill: color.withValues(alpha: 0.1),
      edge: color.withValues(alpha: 0.4),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Padding(
        padding: EdgeInsets.all(size / 6),
        child: Center(child: child),
      ),
    ),
  );
}

/// The eight-pointed star in the middle of [size].
Path starPath(Size size) {
  final center = size.center(Offset.zero);
  final outer = size.shortestSide / 2 - 1;
  // Where the sides of two crossed squares meet.
  final inner = outer * 0.765;
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final point =
        center +
        Offset.fromDirection(i * math.pi / 8, i.isEven ? outer : inner);
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

class _StarPainter extends CustomPainter {
  const new({required this.fill, required this.edge});

  final Color fill;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final path = starPath(size);
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.4
          ..color = edge,
      );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.fill != fill || old.edge != edge;
}

/// A short value in a rounded label, such as a count.
class ValuePill extends StatelessWidget {
  const new(this.text, {this.icon, super.key});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: Corners.badge,
      ),
      child: icon == null
          ? label
          : Row(
              mainAxisSize: .min,
              spacing: 6,
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                Flexible(child: label),
              ],
            ),
    );
  }
}

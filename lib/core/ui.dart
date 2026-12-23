import 'dart:math' as math;

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Small pieces shared by every page, so they look like one app.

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
        borderRadius: BorderRadius.circular(12),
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

class _StarPainter extends CustomPainter {
  const new({required this.fill, required this.edge});

  final Color fill;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2 - 1;
    // Where the sides of two crossed squares meet.
    final inner = outer * 0.765;
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final point =
          center +
          Offset.fromDirection(i * math.pi / 8, i.isEven ? outer : inner);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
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
  const new(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// What a page shows when it has nothing to list yet.
class EmptyState extends StatelessWidget {
  const new({required this.text, this.icon, this.art, super.key});

  final IconData? icon;

  /// A picture in place of the icon.
  final Widget? art;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art ??
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: colors.onSecondaryContainer,
                  ),
                ),
            const SizedBox(height: 20),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of a page. It scrolls away with the page instead of staying.
class PageTitleBar extends StatelessWidget {
  const new({required this.title, this.actions, super.key});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) =>
      // Its top padding is the room for the status bar.
      SliverAppBar(title: Text(title), actions: actions);
}

/// A page behind the status bar, which leaves while the page scrolls down. Its
/// icons follow the theme. The [body] keeps room for it at the top.
class PageFrame extends StatelessWidget {
  const new({
    required this.body,
    this.floatingActionButton,
    this.hasOwnBar = false,
    super.key,
  });

  final Widget body;

  /// Whether [body] has a bar that moves by itself, and the status bar with it.
  final bool hasOwnBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: Theme.of(context).appBarTheme.systemOverlayStyle!,
    child: Scaffold(
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        top: false,
        bottom: false,
        child: hasOwnBar
            ? body
            : Stack(
                children: [
                  HidesStatusBar(child: body),
                  StatusBarCover(
                    child: ColoredBox(
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}

/// Widest that text and cards grow. Tablets and landscape get margins instead
/// of long lines.
const maxPageWidth = 720.0;

/// Keeps [child] in the middle of a wide window.
class ReadableWidth extends StatelessWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxPageWidth),
      child: child,
    ),
  );
}

/// A page that scrolls as one piece, title included.
class ScrollPage extends StatelessWidget {
  const new({
    required this.title,
    required this.slivers,
    this.actions,
    this.controller,
    this.floatingActionButton,
    this.returnsToTop = false,
    super.key,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget>? actions;
  final ScrollController? controller;
  final Widget? floatingActionButton;

  /// Whether an arrow back to the top appears after scrolling down.
  final bool returnsToTop;

  @override
  Widget build(BuildContext context) {
    // The margins belong to the slivers, so that they scroll the page too.
    final page = LayoutBuilder(
      builder: (_, constraints) => CustomScrollView(
        controller: controller,
        slivers: [
          for (final sliver in [
            PageTitleBar(title: title, actions: actions),
            ...slivers,
          ])
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: math.max(
                  0,
                  (constraints.maxWidth - maxPageWidth) / 2,
                ),
              ),
              sliver: sliver,
            ),
        ],
      ),
    );
    return PageFrame(
      floatingActionButton: floatingActionButton,
      body: returnsToTop ? BackToTop(child: page) : page,
    );
  }
}

/// [children] one below the other, for a [ScrollPage].
Widget pageList({
  required List<Widget> children,
  required EdgeInsetsGeometry padding,
}) => SliverPadding(
  padding: padding,
  sliver: SliverList.list(children: children),
);

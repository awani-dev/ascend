import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// An arrow that appears while [visible], in the corner of a [Stack].
class BackToTopButton extends StatelessWidget {
  const new({
    required this.visible,
    required this.tooltip,
    required this.onPressed,
    this.beside,
    super.key,
  });

  final bool visible;
  final String tooltip;
  final VoidCallback onPressed;

  /// Another button, which comes and goes with the arrow.
  final Widget? beside;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 16 + MediaQuery.paddingOf(context).bottom,
      child: _ContentEnd(
        child: AnimatedSwitcher(
          duration: Motion.of(context, Motion.short),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Motion.spring),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: !visible
              ? const SizedBox.shrink()
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    // A long word in large text takes a second line.
                    if (beside case final beside?) Flexible(child: beside),
                    FloatingActionButton.small(
                      // Several pages may show one at the same time.
                      heroTag: null,
                      tooltip: tooltip,
                      elevation: 2,
                      backgroundColor: colors.secondaryContainer,
                      foregroundColor: colors.onSecondaryContainer,
                      onPressed: onPressed,
                      child: const Icon(Icons.arrow_upward_outlined),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// At the end of the content, not of a wide window.
class _ContentEnd extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxPageWidth),
      child: Align(
        heightFactor: 1,
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: child,
        ),
      ),
    ),
  );
}

/// Lays a [BackToTopButton] over the scrolling [child] once it has moved
/// further than [after].
class BackToTop extends StatefulWidget {
  const new({
    required this.child,
    this.after = 400,
    this.beside,
    this.isNested = false,
    super.key,
  });

  final Widget child;
  final double after;
  final Widget? beside;

  /// For a [NestedScrollView]. Its header scrolls away first, and may be
  /// shorter than [after].
  final bool isNested;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  ScrollPosition? _position;
  bool _isFar = false;

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    // Only the page itself, and not a row or a list inside it.
    if (notification.depth != 0 || metrics.axis != Axis.vertical) return false;
    if (notification.context case final context? when context.mounted) {
      _position = Scrollable.maybeOf(context)?.position;
    }
    final isFar =
        metrics.pixels >= widget.after ||
        (widget.isNested &&
            metrics.pixels > 0 &&
            metrics.pixels >= metrics.maxScrollExtent);
    if (isFar != _isFar) setState(() => _isFar = isFar);
    return false;
  }

  void _return() {
    final position = _position;
    if (position == null || !position.hasPixels) return;
    final duration = Motion.of(context, Motion.long);
    if (duration == Duration.zero) {
      position.jumpTo(0);
    } else {
      unawaited(position.animateTo(0, duration: duration, curve: Motion.curve));
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      ),
      BackToTopButton(
        visible: _isFar,
        tooltip: context.l10n.backToTop,
        onPressed: _return,
        beside: widget.beside,
      ),
    ],
  );
}

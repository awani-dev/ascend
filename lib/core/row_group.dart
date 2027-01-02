import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Rows that belong together: the segmented list of Material 3 Expressive,
/// which Flutter does not have, with the measures of Compose. Each row has a
/// ground of its own. Its corners open under the finger and while it is the
/// [selected] one.
class RowGroup extends StatelessWidget {
  const new({
    required this.children,
    this.padding = EdgeInsets.zero,
    this.selected,
    super.key,
  });

  final List<Widget> children;

  /// Inside each row.
  final EdgeInsetsGeometry padding;

  /// The index of the marked row.
  final int? selected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 2,
    children: [
      for (final (index, child) in children.indexed)
        Segment(
          closed: BorderRadius.vertical(
            top: index == 0 ? Corners.card.topLeft : Corners.joint,
            bottom: index == children.length - 1
                ? Corners.card.topLeft
                : Corners.joint,
          ),
          isSelected: index == selected,
          child: Padding(padding: padding, child: child),
        ),
    ],
  );
}

/// One part of a group, such as a row of a [RowGroup].
class Segment extends StatefulWidget {
  const new({
    required this.closed,
    required this.isSelected,
    required this.child,
    super.key,
  });

  /// Its corners while it is neither pressed nor selected.
  final BorderRadiusGeometry closed;
  final bool isSelected;
  final Widget child;

  @override
  State<Segment> createState() => _SegmentState();
}

class _SegmentState extends State<Segment> {
  /// Runs while a touch may still become a scroll.
  Timer? _press;
  Offset _start = Offset.zero;
  var _isPressed = false;

  @override
  void dispose() {
    _press?.cancel();
    super.dispose();
  }

  void _release() {
    _press?.cancel();
    if (_isPressed) setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOpen = _isPressed || widget.isSelected;
    return Listener(
      onPointerDown: (event) {
        _start = event.position;
        _press?.cancel();
        _press = Timer(kPressTimeout, () => setState(() => _isPressed = true));
      },
      onPointerMove: (event) {
        if ((event.position - _start).distance > kTouchSlop) _release();
      },
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: TweenAnimationBuilder(
        tween: DecorationTween(
          end: BoxDecoration(
            color: widget.isSelected
                ? theme.colorScheme.secondaryContainer
                : theme.cardTheme.color,
            borderRadius: isOpen
                ? Corners.card
                : widget.closed.resolve(Directionality.of(context)),
          ),
        ),
        duration: Motion.of(context, Motion.long),
        curve: Motion.fastSpring,
        builder: (_, decoration, child) {
          final BoxDecoration(:color, :borderRadius) =
              decoration as BoxDecoration;
          return Material(
            color: color,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

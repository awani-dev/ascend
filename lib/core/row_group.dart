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
        _Segment(
          isFirst: index == 0,
          isLast: index == children.length - 1,
          isSelected: index == selected,
          child: Padding(padding: padding, child: child),
        ),
    ],
  );
}

class _Segment extends StatefulWidget {
  const new({
    required this.isFirst,
    required this.isLast,
    required this.isSelected,
    required this.child,
  });

  final bool isFirst;
  final bool isLast;
  final bool isSelected;
  final Widget child;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment> {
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
    final outer = Corners.card.topLeft;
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
            borderRadius: BorderRadius.vertical(
              top: widget.isFirst || isOpen ? outer : Corners.joint,
              bottom: widget.isLast || isOpen ? outer : Corners.joint,
            ),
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

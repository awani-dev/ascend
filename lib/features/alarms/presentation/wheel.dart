import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Wheels side by side, with one band behind what is chosen on them.
class WheelBand extends StatelessWidget {
  const new({required this.child, super.key});
  final Widget child;

  /// The height of one row, which grows with the text.
  static double rowHeight(BuildContext context) =>
      math.max(48, _text(context).fontSize! * 1.7);

  static TextStyle _text(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge!;
    return style.copyWith(
      fontSize: MediaQuery.textScalerOf(context).scale(style.fontSize!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final row = rowHeight(context);
    final hasLittleRoom = isLowWindow(context) || context.hasLargeText;
    return SizedBox(
      height: row * (hasLittleRoom ? 3 : 5),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: row,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: Corners.inner,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A list that turns under the finger and stops at one of [count] choices.
class Wheel extends StatefulWidget {
  const new({
    required this.name,
    required this.count,
    required this.chosen,
    required this.label,
    required this.onChanged,
    this.onTap,
    this.loops = false,
    super.key,
  });

  /// What is chosen here, for screen readers.
  final String name;
  final int count;
  final int chosen;
  final String Function(int index) label;
  final ValueChanged<int> onChanged;

  /// For a tap on the chosen row.
  final VoidCallback? onTap;

  /// Whether the first follows the last.
  final bool loops;

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.chosen,
  );
  late int _index = widget.chosen;

  @override
  void didUpdateWidget(Wheel old) {
    super.didUpdateWidget(old);
    // Chosen elsewhere, such as in the time picker of the system.
    if (_index != widget.chosen) {
      _index = widget.chosen;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.jumpToItem(widget.chosen);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onItem(int item) {
    final index = item % widget.count;
    if (index == _index) return;
    setState(() => _index = index);
    unawaited(HapticFeedback.selectionClick());
    widget.onChanged(index);
  }

  bool _canMove(int by) =>
      widget.loops || (_index + by >= 0 && _index + by < widget.count);

  void _move(int by) {
    if (!_canMove(by)) return;
    final item = _controller.selectedItem + by;
    final duration = Motion.of(context, Motion.short);
    if (duration == Duration.zero) {
      _controller.jumpToItem(item);
    } else {
      _controller.animateToItem(item, duration: duration, curve: Motion.curve);
    }
  }

  String? _labelAt(int by) =>
      _canMove(by) ? widget.label((_index + by) % widget.count) : null;

  @override
  Widget build(BuildContext context) {
    final row = WheelBand.rowHeight(context);
    final style = WheelBand._text(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: widget.name,
      value: widget.label(_index),
      increasedValue: _labelAt(1),
      decreasedValue: _labelAt(-1),
      onIncrease: _canMove(1) ? () => _move(1) : null,
      onDecrease: _canMove(-1) ? () => _move(-1) : null,
      onTap: widget.onTap,
      child: LayoutBuilder(
        builder: (context, constraints) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          // A row above or below comes to the middle.
          onTapUp: (details) {
            final rows =
                ((details.localPosition.dy - constraints.maxHeight / 2) / row)
                    .round();
            rows == 0 ? widget.onTap?.call() : _move(rows);
          },
          child: ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: row,
            diameterRatio: 1.6,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: _onItem,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.loops ? null : widget.count,
              builder: (_, item) {
                final index = item % widget.count;
                final isChosen = index == _index;
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.label(index),
                        textScaler: TextScaler.noScaling,
                        style: style.copyWith(
                          color: isChosen
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          fontWeight: isChosen ? FontWeight.w600 : null,
                          fontFeatures: tabularFigures,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

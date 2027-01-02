import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Minus, a number and plus as one connected group of Material 3 Expressive.
/// The inner corners of a button get sharper under the finger, and the number
/// moves the way it changes.
class StepButtons extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.text,
    required this.onLess,
    required this.onMore,
    super.key,
  });

  /// What the number is, for the names of the buttons.
  final String label;
  final int value;

  /// Formatted [value].
  final String text;

  /// Null where the number cannot go further.
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  State<StepButtons> createState() => _StepButtonsState();
}

class _StepButtonsState extends State<StepButtons> {
  var _isMore = true;

  @override
  void didUpdateWidget(StepButtons old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _isMore = widget.value > old.value;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    const round = Radius.circular(28);
    Widget button({required bool isMore}) => IconButton.filledTonal(
      tooltip: isMore
          ? context.l10n.increase(widget.label)
          : context.l10n.decrease(widget.label),
      onPressed: isMore ? widget.onMore : widget.onLess,
      style: ButtonStyle(
        fixedSize: const WidgetStatePropertyAll(Size(72, 56)),
        shape: WidgetStateProperty.resolveWith((states) {
          final joint = states.contains(WidgetState.pressed)
              ? Corners.joint
              : const Radius.circular(8);
          return RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.horizontal(
              start: isMore ? joint : round,
              end: isMore ? round : joint,
            ),
          );
        }),
      ),
      icon: Icon(isMore ? Icons.add_outlined : Icons.remove_outlined),
    );
    return Row(
      spacing: 2,
      children: [
        button(isMore: false),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.medium),
                transitionBuilder: (child, animation) {
                  final isNew = child.key == ValueKey(widget.value);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position:
                          Tween(
                                begin: Offset(0, isNew == _isMore ? 0.8 : -0.8),
                                end: Offset.zero,
                              )
                              .chain(CurveTween(curve: Motion.spring))
                              .animate(animation),
                      child: child,
                    ),
                  );
                },
                child: FittedBox(
                  key: ValueKey(widget.value),
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.text,
                    style: titleStyle(text.titleLarge)
                        ?.copyWith(fontFeatures: tabularFigures),
                  ),
                ),
              ),
            ),
          ),
        ),
        button(isMore: true),
      ],
    );
  }
}

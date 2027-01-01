import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One choice out of a few: the connected button group of Material 3
/// Expressive, which Flutter does not have, with the measures of Compose. The
/// chosen button becomes round, and a pressed one sharper.
class ConnectedButtons<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 2,
    children: [
      for (final (index, (option, label)) in options.indexed)
        Expanded(
          child: _Button(
            label: label,
            isFirst: index == 0,
            isLast: index == options.length - 1,
            isSelected: option == value,
            onTap: () => onChanged(option),
          ),
        ),
    ],
  );
}

class _Button extends StatefulWidget {
  const new({
    required this.label,
    required this.isFirst,
    required this.isLast,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isFirst;
  final bool isLast;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  var _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const round = Radius.circular(20);
    final joint = _isPressed
        ? Corners.joint
        : widget.isSelected
        ? round
        : const Radius.circular(8);
    final ink = widget.isSelected
        ? colors.onSecondary
        : colors.onSecondaryContainer;
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: widget.isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // What lies around the button is told by the button itself.
        excludeFromSemantics: true,
        onTap: widget.onTap,
        child: Padding(
          // 40 to the eye and 48 to the finger.
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: TweenAnimationBuilder(
            tween: DecorationTween(
              end: BoxDecoration(
                color: widget.isSelected
                    ? colors.secondary
                    : colors.secondaryContainer,
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: widget.isFirst ? round : joint,
                  end: widget.isLast ? round : joint,
                ).resolve(Directionality.of(context)),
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
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: (isPressed) =>
                  setState(() => _isPressed = isPressed),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
                alignment: Alignment.center,
                // A long name gets smaller rather than break inside.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

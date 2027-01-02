import 'package:ascend/core/motion.dart';
import 'package:material_ui/material_ui.dart';

/// A colour to pick, in a space that is easy to hit. The chosen one grows into
/// the scalloped shape that marks the next prayer on home.
class PickerDot extends StatelessWidget {
  const new({
    required this.isChosen,
    required this.onTap,
    required this.child,
    this.color,
    this.gradient,
    super.key,
  });

  final bool isChosen;
  final VoidCallback onTap;
  final Color? color;
  final Gradient? gradient;

  /// Stands in the middle, such as the check of the chosen one.
  final Widget? child;

  static final _circle = MaterialShapeBorder(shape: MaterialShapes.circle);
  static final _chosen = MaterialShapeBorder(
    shape: MaterialShapes.cookie9Sided,
  );

  @override
  Widget build(BuildContext context) {
    final size = isChosen ? 52.0 : 44.0;
    return InkResponse(
      radius: 28,
      onTap: onTap,
      child: SizedBox(
        height: 56,
        child: Center(
          child: AnimatedContainer(
            duration: Motion.of(context, Motion.long),
            curve: Motion.fastSpring,
            width: size,
            height: size,
            // Only the shape changes by itself. The colours of the app fade
            // when an accent is picked, and a decoration that takes part would
            // begin anew with each frame, which blurs the fields of a gradient
            // for good.
            child: TweenAnimationBuilder(
              tween: ShapeBorderTween(end: isChosen ? _chosen : _circle),
              duration: Motion.of(context, Motion.long),
              curve: Motion.fastSpring,
              builder: (context, shape, child) => DecoratedBox(
                decoration: ShapeDecoration(
                  color: color,
                  gradient: gradient,
                  // Black and white would be lost on a card of their own
                  // colour.
                  shape: (shape! as OutlinedBorder).copyWith(
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: child,
              ),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// [children] in rows of [columns], over the whole width.
class EvenRows extends StatelessWidget {
  const new({required this.columns, required this.children, super.key});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < children.length; row += columns)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = row; i < row + columns; i++)
              Expanded(
                child: i < children.length ? children[i] : const SizedBox(),
              ),
          ],
        ),
    ],
  );
}

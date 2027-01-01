import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The outline of what is about to be there. Everything is read from the phone
/// itself and is mostly there within a frame or two, which should not flicker,
/// so it only appears when that takes long.
class Skeleton extends StatelessWidget {
  /// Rows with a symbol, for a whole page.
  const new({super.key}) : _isRow = false;

  /// A single row, for a small part of a page.
  const new row({super.key}) : _isRow = true;

  final bool _isRow;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const row = ListTile(
      leading: Bone.circle(size: 40),
      title: Bone.text(words: 2),
      subtitle: Padding(
        padding: EdgeInsets.only(top: Space.sm),
        child: Bone.text(words: 3),
      ),
    );
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: const Interval(0.7, 1, curve: Motion.curve),
      builder: (_, opacity, child) => opacity == 0
          ? const SizedBox.shrink()
          : Opacity(opacity: opacity, child: child),
      child: ExcludeSemantics(
        child: Skeletonizer.zone(
          effect: MediaQuery.disableAnimationsOf(context)
              ? SolidColorEffect(color: colors.surfaceContainerHighest)
              : ShimmerEffect(
                  baseColor: colors.surfaceContainerHighest,
                  highlightColor: colors.surfaceContainerLow,
                ),
          child: _isRow
              ? row
              // Cut off where the page ends, instead of an overflow.
              : const SingleChildScrollView(
                  primary: false,
                  physics: NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [row, row, row, row, row, row, row, row],
                  ),
                ),
        ),
      ),
    );
  }
}

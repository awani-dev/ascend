import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

enum _Shape { list, row, text }

/// The outline of what is about to be there. Everything is read from the phone
/// itself and is mostly there within a frame or two, which should not flicker,
/// so it only appears when that takes long.
class Skeleton extends StatelessWidget {
  /// Rows with a symbol, for a whole page.
  const new({super.key}) : _shape = _Shape.list;

  /// A single row, for a small part of a page.
  const new row({super.key}) : _shape = _Shape.row;

  /// Lines of a verse or a dhikr.
  const new text({super.key}) : _shape = _Shape.text;

  final _Shape _shape;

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
          child: switch (_shape) {
            _Shape.row => row,
            // Cut off where the page ends, instead of an overflow.
            _Shape.list => const SingleChildScrollView(
              primary: false,
              physics: NeverScrollableScrollPhysics(),
              child: Column(children: [row, row, row, row, row, row, row, row]),
            ),
            _Shape.text => const SingleChildScrollView(
              primary: false,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.all(Space.xl),
              // Arabic, in every language of the app.
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Bone.multiText(lines: 6, fontSize: 28),
              ),
            ),
          },
        ),
      ),
    );
  }
}

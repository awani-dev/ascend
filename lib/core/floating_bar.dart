import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The pages of the app in a pill above the edge of the screen, like the
/// floating toolbar of Material 3 Expressive, which Flutter does not have. The
/// open page has a pill of its own, which grows to make room for its name. The
/// others tell theirs in a tooltip and to screen readers.
class FloatingBar extends StatelessWidget {
  const new({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final List<(Glyph, String)> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.only(bottom: Space.md),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
      child: Align(
        heightFactor: 1,
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          // It lies above the page, and not on it.
          elevation: 3,
          shape: const StadiumBorder(),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Padding(
              padding: const EdgeInsets.all(Space.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.xs,
                children: [
                  for (final (index, (glyph, label)) in destinations.indexed)
                    // Only the name of the open page may have to give way.
                    Flexible(
                      flex: index == selectedIndex ? 1 : 0,
                      child: _Destination(
                        glyph: glyph,
                        label: label,
                        isSelected: index == selectedIndex,
                        onTap: () => onDestinationSelected(index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Destination extends StatelessWidget {
  const new({
    required this.glyph,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final Glyph glyph;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ink = isSelected ? colors.onPrimary : colors.onSurfaceVariant;
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
          decoration: ShapeDecoration(
            color: colors.primary.withValues(alpha: isSelected ? 1 : 0),
            shape: const StadiumBorder(),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 56),
                padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                child: IconTheme.merge(
                  data: IconThemeData(color: ink),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NavIcon(glyph, selected: isSelected),
                      Flexible(
                        child: EaseSize(
                          alignment: AlignmentDirectional.centerStart,
                          duration: Motion.long,
                          curve: Motion.spring,
                          child: isSelected
                              ? Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: Space.sm,
                                  ),
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.fade,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                )
                              : const SizedBox(height: 24),
                        ),
                      ),
                    ],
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

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The pages of the app in the floating toolbar of Material 3 Expressive, which
/// Flutter does not have, with the measures and vivid colours of Compose. The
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
    minimum: const EdgeInsets.only(bottom: Space.lg),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
      child: Align(
        heightFactor: 1,
        child: Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          // It lies above the page, and not on it.
          elevation: 6,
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
    final ink = isSelected ? colors.onSurface : colors.onPrimaryContainer;
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          // 40 to the eye and 48 to the finger.
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 4,
              horizontal: isSelected ? 0 : 4,
            ),
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.medium),
              curve: Motion.curve,
              decoration: ShapeDecoration(
                color: colors.surfaceContainer.withValues(
                  alpha: isSelected ? 1 : 0,
                ),
                shape: const StadiumBorder(),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? Space.lg : Space.sm,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: ink),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NavIcon(glyph, selected: isSelected),
                          Flexible(
                            child: EaseSize(
                              alignment: AlignmentDirectional.centerStart,
                              curve: Motion.fastSpring,
                              child: isSelected
                                  ? _name(context, ink)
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
        ),
      ),
    );
  }

  Widget _name(BuildContext context, Color ink) => Padding(
    padding: const EdgeInsetsDirectional.only(start: Space.sm),
    child: Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink),
    ),
  );
}

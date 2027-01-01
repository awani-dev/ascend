import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// An icon on a soft tonal square, used at the start of rows.
class IconBadge extends StatelessWidget {
  const new(IconData this.icon, {this.size = 40, super.key}) : art = null;

  /// Shows [art], which follows the [IconTheme], in place of an icon.
  const new art(Widget this.art, {this.size = 40, super.key}) : icon = null;

  final IconData? icon;
  final Widget? art;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: Corners.badge,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: size * 0.6,
          color: colors.onSecondaryContainer,
        ),
        child: Center(child: art ?? Icon(icon)),
      ),
    );
  }
}

/// A short value in a rounded label, such as a count.
class ValuePill extends StatelessWidget {
  const new(this.text, {this.icon, super.key});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: Corners.badge,
      ),
      child: icon == null
          ? label
          : Row(
              mainAxisSize: .min,
              spacing: 6,
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                Flexible(child: label),
              ],
            ),
    );
  }
}

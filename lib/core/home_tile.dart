import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Buttons of the same size beside each other. Large words need the whole
/// width, so then they are rows, one below the other.
class HomeTiles extends StatelessWidget {
  const new({required this.children, super.key});
  final List<Widget> children;

  static bool _isSideBySide(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.15;

  @override
  Widget build(BuildContext context) => _isSideBySide(context)
      ? IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [for (final child in children) Expanded(child: child)],
          ),
        )
      : Column(spacing: 8, children: children);
}

/// Something to go on with: an icon, its name, and one line for where it
/// stands.
class HomeTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    super.key,
  });

  final Widget icon;
  final String title;

  /// Null while it is not known yet. A bar keeps its place.
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isTile = HomeTiles._isSideBySide(context);
    final small =
        (isTile ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)
            ?.copyWith(color: colors.onSurfaceVariant);
    final key = IconTheme.merge(
      data: IconThemeData(size: 26, color: colors.primary),
      child: icon,
    );
    final words = Column(
      crossAxisAlignment: isTile
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            softWrap: false,
            style: isTile
                ? theme.textTheme.labelLarge
                : theme.textTheme.titleMedium,
          ),
        ),
        if (detail case final detail?)
          Text(
            detail,
            style: small,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: Corners.bar,
            ),
            child: Text(' ' * 16, style: small, maxLines: 1),
          ),
      ],
    );
    return Semantics(
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: isTile
                ? const EdgeInsets.fromLTRB(8, 14, 8, 12)
                : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: isTile
                ? Column(spacing: 6, children: [key, words])
                : Row(
                    spacing: 16,
                    children: [
                      key,
                      Expanded(child: words),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The one thing that matters now, in the accent colour.
class NowCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.trailing,
    required this.onTap,
    this.titleSpoken,
    this.hint,
    super.key,
  });

  final Widget icon;
  final String title;

  /// For screen readers, when [title] is shortened.
  final String? titleSpoken;
  final String? detail;
  final Widget trailing;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ink = colors.onPrimaryContainer;
    return Semantics(
      button: true,
      hint: hint,
      child: Card(
        color: colors.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: IconTheme.merge(
                data: IconThemeData(color: ink),
                child: Row(
                  spacing: 16,
                  children: [
                    IconTheme.merge(
                      data: const IconThemeData(size: 28),
                      child: icon,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            semanticsLabel: titleSpoken,
                            style: text.titleMedium?.copyWith(color: ink),
                          ),
                          if (detail != null)
                            Text(
                              detail!,
                              style: text.bodyMedium?.copyWith(color: ink),
                            ),
                        ],
                      ),
                    ),
                    DefaultTextStyle.merge(
                      style: text.titleMedium?.copyWith(color: ink),
                      child: trailing,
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
}

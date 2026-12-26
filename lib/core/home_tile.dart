import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Large buttons of the same size beside each other. Large words need the whole
/// width, and so does a button alone, so then they are rows.
class HomeTiles extends StatelessWidget {
  const new({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      children.length > 1 &&
          MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.15
      ? _SideBySide(
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.sm,
              children: [for (final child in children) Expanded(child: child)],
            ),
          ),
        )
      : Column(spacing: Space.sm, children: children);
}

/// Tells a [HomeTile] that it shares the width with another one.
class _SideBySide extends InheritedWidget {
  const new({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SideBySide>() != null;

  @override
  bool updateShouldNotify(_SideBySide old) => false;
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
    final small = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final detail = switch (this.detail) {
      final detail? => Text(
        detail,
        style: small,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      null => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: Corners.bar,
        ),
        child: Text(' ' * 16, style: small, maxLines: 1),
      ),
    };
    if (!_SideBySide.of(context)) {
      return _Row(
        icon: IconTheme.merge(
          data: IconThemeData(color: colors.primary),
          child: icon,
        ),
        title: Text(title),
        detail: detail,
        trailing: Icon(
          Icons.chevron_right_outlined,
          color: colors.onSurfaceVariant,
        ),
        onTap: onTap,
      );
    }
    return Semantics(
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: 36, color: colors.primary),
                  child: icon,
                ),
                const SizedBox(height: Space.xl),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                detail,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Something that matters now, in the accent colour.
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
  Widget build(BuildContext context) => _Row(
    isNow: true,
    icon: icon,
    title: Text(title, semanticsLabel: titleSpoken),
    detail: detail == null ? null : Text(detail!),
    trailing: trailing,
    hint: hint,
    onTap: onTap,
  );
}

/// A button over the whole width.
class _Row extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.trailing,
    required this.onTap,
    this.hint,
    this.isNow = false,
  });

  final Widget icon;
  final Widget title;
  final Widget? detail;
  final Widget trailing;
  final String? hint;
  final VoidCallback? onTap;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ink = isNow ? colors.onPrimaryContainer : colors.onSurface;
    return Semantics(
      button: true,
      hint: hint,
      child: Card(
        color: isNow ? colors.primaryContainer : null,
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
                          DefaultTextStyle.merge(
                            style: text.titleMedium?.copyWith(color: ink),
                            child: title,
                          ),
                          if (detail case final detail?)
                            DefaultTextStyle.merge(
                              style: text.bodyMedium?.copyWith(color: ink),
                              child: detail,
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

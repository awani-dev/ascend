import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Buttons of the same size beside each other. Large words need the whole
/// width, and so does a button alone, so then they are below each other.
class HomeTiles extends StatelessWidget {
  const new({required this.children, this.leavesRoom = false, super.key});
  final List<Widget> children;

  /// Whether a button alone keeps its half, to show the room beside it.
  final bool leavesRoom;

  /// Whether the words are small enough for two buttons in a row.
  static bool fitBeside(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.15;

  @override
  Widget build(BuildContext context) =>
      (children.length > 1 || leavesRoom) && fitBeside(context)
      ? _SideBySide(
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.sm,
              children: [
                for (final child in children) Expanded(child: child),
                if (children.length == 1) const Spacer(),
              ],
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
    final isNarrow = _SideBySide.of(context);
    final small =
        (isNarrow ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium)
            ?.copyWith(color: colors.onSurfaceVariant);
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
    return HomeRow(
      icon: IconTheme.merge(
        data: IconThemeData(color: colors.primary),
        child: icon,
      ),
      title: _Title(title, isNarrow: isNarrow),
      detail: detail,
      trailing: isNarrow
          ? null
          : Icon(Icons.chevron_right_outlined, color: colors.onSurfaceVariant),
      isNarrow: isNarrow,
      onTap: onTap,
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
    super.key,
  });

  final Widget icon;
  final String title;
  final String? detail;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNarrow = _SideBySide.of(context);
    return HomeRow(
      isNow: true,
      isNarrow: isNarrow,
      icon: icon,
      title: _Title(title, isNarrow: isNarrow),
      detail: detail == null ? null : Text(detail!),
      trailing: isNarrow ? null : trailing,
      onTap: onTap,
    );
  }
}

/// Shrinks rather than going on in a second line where there is little room.
class _Title extends StatelessWidget {
  const new(this.text, {required this.isNarrow});

  final String text;
  final bool isNarrow;

  @override
  Widget build(BuildContext context) => isNarrow
      ? FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(text, maxLines: 1, softWrap: false),
        )
      : Text(text);
}

/// The cards of home. All of them have the same height as long as their words
/// fit.
class HomeRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.trailing,
    this.below,
    this.tooltip,
    this.isNow = false,
    this.isNarrow = false,
    super.key,
  });

  final Widget icon;
  final Widget title;
  final Widget? detail;
  final Widget? trailing;

  /// Part of the card, but not of the button.
  final Widget? below;

  /// Where the button leads, if its words do not say so.
  final String? tooltip;
  final VoidCallback? onTap;

  /// Whether this matters now, in the accent colour.
  final bool isNow;

  /// Whether this has only a part of the width.
  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ink = isNow ? colors.onPrimaryContainer : colors.onSurface;
    Widget button = Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? Space.lg : Space.xl,
              vertical: Space.sm,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: Row(
                spacing: isNarrow ? Space.md : Space.lg,
                children: [
                  IconTheme.merge(
                    data: const IconThemeData(size: 28),
                    child: icon,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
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
                  if (trailing case final trailing?)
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
    );
    if (tooltip case final tooltip?) {
      button = Tooltip(message: tooltip, child: button);
    }
    return Card(
      color: isNow ? colors.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: below == null ? button : Column(children: [button, below!]),
    );
  }
}

import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The cards of home. All of them have the same height as long as their words
/// fit.
class HomeRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.trailing,
    this.tooltip,
    super.key,
  });

  final Widget icon;
  final Widget title;
  final Widget? detail;
  final Widget? trailing;

  /// Where the button leads, if its words do not say so.
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = Theme.of(context).colorScheme.onSurface;
    Widget button = Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.xs,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: Row(
                spacing: Space.lg,
                children: [
                  icon,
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
    return Card(clipBehavior: Clip.antiAlias, child: button);
  }
}

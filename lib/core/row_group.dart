import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Rows that belong together, as Material 3 Expressive draws a list: each on a
/// ground of its own, with a narrow gap instead of a line, and round corners
/// only around the whole.
class RowGroup extends StatelessWidget {
  const new({
    required this.children,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<Widget> children;

  /// Inside each row.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 2,
    children: [
      for (final (index, child) in children.indexed)
        Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.vertical(
            top: index == 0 ? Corners.card.topLeft : Corners.joint,
            bottom: index == children.length - 1
                ? Corners.card.bottomLeft
                : Corners.joint,
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(padding: padding, child: child),
        ),
    ],
  );
}

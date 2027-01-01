import 'package:material_ui/material_ui.dart';

/// Arrows on both sides of [child], to the day or month before and after it.
class TurnRow extends StatelessWidget {
  const new({
    required this.previous,
    required this.next,
    required this.onTurn,
    required this.child,
    super.key,
  });

  /// What the arrows do, for tooltips and screen readers.
  final String previous;
  final String next;

  /// Gets -1 or 1.
  final ValueChanged<int> onTurn;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton.filledTonal(
        tooltip: previous,
        onPressed: () => onTurn(-1),
        icon: const Icon(Icons.chevron_left_outlined),
      ),
      Expanded(child: child),
      IconButton.filledTonal(
        tooltip: next,
        onPressed: () => onTurn(1),
        icon: const Icon(Icons.chevron_right_outlined),
      ),
    ],
  );
}

import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One choice of a few, which go on below when they do not fit.
class ChoiceChips<T> extends StatelessWidget {
  const new(
    this.names, {
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  final Map<T, String> names;
  final T chosen;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.xs,
    children: [
      for (final MapEntry(key: value, value: name) in names.entries)
        ChoiceChip(
          label: Text(name),
          selected: value == chosen,
          onSelected: (_) => onChosen(value),
        ),
    ],
  );
}

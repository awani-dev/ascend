import 'package:ascend/core/motion.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Short choices in rows, of seven like the days of a calendar.
class ChoiceGrid extends StatelessWidget {
  const new({
    required this.values,
    required this.chosen,
    required this.label,
    required this.onTap,
    this.name,
    this.columns = 7,
    super.key,
  });

  final List<int> values;
  final Set<int> chosen;
  final String Function(int value) label;

  /// What is read aloud where the label is short for something.
  final String Function(int value)? name;
  final ValueChanged<int> onTap;
  final int columns;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < values.length; row += columns)
        Row(
          children: [
            for (var i = row; i < row + columns; i++)
              Expanded(
                child: i < values.length
                    ? _cell(context, values[i])
                    : const SizedBox(),
              ),
          ],
        ),
    ],
  );

  Widget _cell(BuildContext context, int value) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isChosen = chosen.contains(value);
    return Semantics(
      button: true,
      selected: isChosen,
      label: name?.call(value),
      excludeSemantics: name != null,
      onTap: name == null ? null : () => onTap(value),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          animationDuration: Motion.of(context, Motion.short),
          color: isChosen ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: Corners.badge,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onTap(value),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label(value),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isChosen ? colors.onPrimary : colors.onSurface,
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

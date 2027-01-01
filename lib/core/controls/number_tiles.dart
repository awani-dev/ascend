import 'package:ascend/core/controls/choice_grid.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The usual numbers as tiles, and "Custom" for any other.
class NumberTiles extends StatefulWidget {
  const new({
    required this.label,
    required this.values,
    required this.value,
    required this.min,
    required this.max,
    required this.text,
    required this.onChanged,
    this.short,
    super.key,
  });

  final String label;
  final List<int> values;
  final int value;
  final int min;
  final int max;
  final String Function(int value) text;

  /// What stands on the tile, where [text] is too long.
  final String Function(int value)? short;
  final ValueChanged<int> onChanged;

  @override
  State<NumberTiles> createState() => _NumberTilesState();
}

class _NumberTilesState extends State<NumberTiles> {
  static const _custom = -1;
  late bool _isCustom = !widget.values.contains(widget.value);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HintText(widget.label),
      const SizedBox(height: Space.xs),
      ChoiceGrid(
        values: [...widget.values, _custom],
        chosen: {if (_isCustom) _custom else widget.value},
        columns: 3,
        label: (value) => value == _custom
            ? context.l10n.custom
            : (widget.short ?? widget.text)(value),
        name: (value) =>
            value == _custom ? context.l10n.custom : widget.text(value),
        onTap: (value) {
          setState(() => _isCustom = value == _custom);
          if (value != _custom) widget.onChanged(value);
        },
      ),
      EaseSize(
        alignment: Alignment.topCenter,
        child: _isCustom
            ? StepperTile(
                label: context.l10n.custom,
                value: widget.value,
                text: widget.text(widget.value),
                min: widget.min,
                max: widget.max,
                onChanged: widget.onChanged,
              )
            : const SizedBox(width: double.infinity),
      ),
    ],
  );
}

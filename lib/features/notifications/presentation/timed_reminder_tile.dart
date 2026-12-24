import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A reminder that can be off, with a slider for its distance from the moment
/// it belongs to.
class TimedReminderTile extends ConsumerWidget {
  const new({
    required this.title,
    required this.value,
    required this.initial,
    required this.max,
    required this.onChanged,
    this.min = const Minutes(0),
    this.hint,
    super.key,
  });

  final String title;
  final String? hint;

  /// Null while the reminder is off.
  final Minutes? value;

  /// Used when it is switched on, and by the reset button.
  final Minutes initial;
  final Minutes min;
  final Minutes max;
  final ValueChanged<Minutes?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Column(
      children: [
        SettingSwitch(
          title: title,
          subtitle: hint,
          value: value != null,
          onChanged: (on) => onChanged(on ? initial : null),
        ),
        if (value case final distance?)
          SliderTile(
            label: context.l10n.offset,
            value: distance.value.toDouble(),
            format: (v) => format.minutes(v.round()),
            min: min.value.toDouble(),
            max: max.value.toDouble(),
            defaultValue: initial.value.toDouble(),
            onChanged: (v) => onChanged(Minutes(v.round())),
          ),
      ],
    );
  }
}

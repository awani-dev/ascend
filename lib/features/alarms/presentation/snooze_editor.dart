import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/choice_grid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How long the alarm sleeps after a snooze, and how often it may.
class SnoozeEditor extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final snooze = alarm.snooze.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.snooze),
        const SizedBox(height: 16),
        _Tiles(
          label: l10n.snoozeLength,
          values: const [5, 9, 10, 15, 30],
          value: snooze,
          min: 1,
          max: 60,
          text: format.minutes,
          short: (minutes) => format.digits(l10n.minutesShort(minutes)),
          onChanged: (minutes) =>
              onChanged(alarm.copyWith(snooze: Minutes(minutes))),
        ),
        const SizedBox(height: 16),
        if (ref.watch(servicesProvider).device.isAndroid) ...[
          _Tiles(
            label: l10n.snoozeLimit,
            values: const [0, 1, 3, 5, 10],
            value: alarm.maxSnoozes,
            min: 0,
            max: 20,
            text: format.digits,
            onChanged: (count) => onChanged(alarm.copyWith(maxSnoozes: count)),
          ),
          const SizedBox(height: 8),
          HintText(
            alarm.maxSnoozes == 0
                ? l10n.noSnoozeHint
                : format.digits(l10n.snoozeLimitHint),
          ),
        ] else
          // iOS does not count them.
          SettingSwitch(
            title: l10n.snooze,
            value: alarm.maxSnoozes > 0,
            onChanged: (on) => onChanged(
              alarm.copyWith(maxSnoozes: on ? Alarm.defaultSnoozes : 0),
            ),
          ),
      ],
    );
  }
}

/// The usual numbers as tiles, and "Custom" for any other.
class _Tiles extends StatefulWidget {
  const new({
    required this.label,
    required this.values,
    required this.value,
    required this.min,
    required this.max,
    required this.text,
    required this.onChanged,
    this.short,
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
  State<_Tiles> createState() => _TilesState();
}

class _TilesState extends State<_Tiles> {
  static const _custom = -1;
  late bool _isCustom = !widget.values.contains(widget.value);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HintText(widget.label),
      const SizedBox(height: 4),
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

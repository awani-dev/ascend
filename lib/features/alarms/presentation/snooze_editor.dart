import 'package:ascend/core/controls/number_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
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
        NumberTiles(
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
          NumberTiles(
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

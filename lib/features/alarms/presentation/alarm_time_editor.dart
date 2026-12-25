import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the alarm is measured from, and by how much.
class AlarmTimeEditor extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  void _setAnchor(AlarmAnchor anchor) {
    // Times per day are minutes from the anchor, or times on the clock. One
    // kind means nothing as the other.
    final sameKind = (anchor is ClockAnchor) == (alarm.anchor is ClockAnchor);
    onChanged(
      alarm.copyWith(anchor: anchor, dayTimes: sameKind ? null : const {}),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final anchor = alarm.anchor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.anchor, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              avatar: anchor is ClockAnchor
                  ? null
                  : const Icon(Icons.schedule_outlined),
              label: Text(l10n.clockTime),
              selected: anchor is ClockAnchor,
              onSelected: (_) {
                if (anchor is! ClockAnchor) {
                  _setAnchor(const ClockAnchor(MinuteOfDay(6 * 60)));
                }
              },
            ),
            for (final option in AlarmAnchor.all)
              ChoiceChip(
                label: Text(format.anchor(option)),
                selected: anchor == option,
                onSelected: (_) => _setAnchor(option),
              ),
          ],
        ),
        if (anchor is! ClockAnchor) ...[
          const SizedBox(height: 4),
          HintText(l10n.anchorHint),
        ],
        const SizedBox(height: 16),
        if (anchor is ClockAnchor)
          TimeTile(
            label: l10n.ringAt,
            value: anchor.minute,
            onChanged: (minute) => _setAnchor(ClockAnchor(minute)),
          )
        else ...[
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AlarmDirection>(
              segments: [
                ButtonSegment(
                  value: AlarmDirection.before,
                  label: Text(l10n.before),
                ),
                ButtonSegment(
                  value: AlarmDirection.after,
                  label: Text(l10n.after),
                ),
              ],
              selected: {alarm.direction},
              onSelectionChanged: (value) =>
                  onChanged(alarm.copyWith(direction: value.single)),
            ),
          ),
          StepperTile(
            label: l10n.offset,
            value: alarm.offset.value,
            text: format.minutes(alarm.offset.value),
            max: Alarm.maxOffset,
            step: 5,
            onChanged: (value) =>
                onChanged(alarm.copyWith(offset: Minutes(value))),
          ),
        ],
      ],
    );
  }
}

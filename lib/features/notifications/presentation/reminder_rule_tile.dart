import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/settings/presentation/number_dialog.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// When a reminder arrives and how it alerts. Unfolds for its choices.
class ReminderRuleTile extends ConsumerWidget {
  const new({
    required this.title,
    required this.rule,
    required this.onChanged,
    this.isOverride = false,
    this.hasAdhan = true,
    this.atTime,
    this.onReset,
    super.key,
  });

  final String title;

  /// Names the moment itself, unless it is a prayer.
  final String? atTime;
  final ReminderRule rule;
  final bool isOverride;

  /// False for times that no adhan announces.
  final bool hasAdhan;
  final ValueChanged<ReminderRule> onChanged;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final atTime = this.atTime ?? l10n.atTime;
    String minutes(int count) => format.digits(l10n.minutesShort(count));
    final summary = [
      if (!rule.enabled)
        l10n.off
      else ...[
        for (final m in rule.before.toList()..sort((a, b) => b - a))
          l10n.offsetBefore(minutes(m)),
        if (rule.atTime) atTime,
        for (final m in rule.after.toList()..sort())
          l10n.offsetAfter(minutes(m)),
      ],
    ].join(' · ');
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      shape: const Border(),
      title: Text(title),
      subtitle: Text(
        onReset != null && !isOverride ? l10n.usesDefault : summary,
      ),
      children: [
        SettingSwitch(
          title: l10n.enabled,
          value: rule.enabled,
          onChanged: (v) => onChanged(rule.copyWith(enabled: v)),
        ),
        if (rule.enabled) ...[
          _Offsets(
            label: l10n.before,
            values: rule.before,
            onChanged: (v) => onChanged(rule.copyWith(before: v)),
          ),
          SettingSwitch(
            title: atTime,
            value: rule.atTime,
            onChanged: (v) => onChanged(rule.copyWith(atTime: v)),
          ),
          _Offsets(
            label: l10n.after,
            values: rule.after,
            onChanged: (v) => onChanged(rule.copyWith(after: v)),
          ),
          AlertTiles(
            delivery: rule.delivery,
            vibration: rule.vibration,
            soundId: rule.soundId,
            hasAdhan: hasAdhan,
            onDelivery: (v) => onChanged(rule.copyWith(delivery: v)),
            onVibration: (v) => onChanged(rule.copyWith(vibration: v)),
            onSound: (id) => onChanged(rule.copyWith(soundId: id)),
          ),
        ],
        if (isOverride)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onReset, child: Text(l10n.useDefault)),
          ),
      ],
    );
  }
}

class _Offsets extends ConsumerWidget {
  const new({
    required this.label,
    required this.values,
    required this.onChanged,
  });

  static const _choices = [5, 10, 15, 20, 30, 45, 60];

  final String label;
  final Set<int> values;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final minutes in {..._choices, ...values}.toList()..sort())
              FilterChip(
                label: Text(format.minutes(minutes)),
                selected: values.contains(minutes),
                onSelected: (on) => onChanged(
                  on ? {...values, minutes} : values.difference({minutes}),
                ),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_outlined),
              label: Text(context.l10n.custom),
              onPressed: () async {
                final minutes = await askNumber(
                  context,
                  title: label,
                  unit: context.l10n.minutesUnit,
                  value: 25,
                  min: 1,
                  max: ReminderRule.maxOffset,
                );
                if (minutes != null) onChanged({...values, minutes});
              },
            ),
          ],
        ),
      ],
    );
  }
}

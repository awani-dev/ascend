import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/number_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How many minutes away from a time the reminders arrive, as many as wanted.
class OffsetChips extends ConsumerWidget {
  const new({
    required this.label,
    required this.values,
    required this.onChanged,
    this.choices = const [5, 10, 15, 20, 30, 45, 60],
    super.key,
  });

  final String label;
  final List<int> choices;
  final Set<int> values;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.xs,
      children: [
        HintText(label),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          children: [
            for (final minutes in {...choices, ...values}.toList()..sort())
              FilterChip(
                label: Text(
                  format.shortDuration(minutes),
                  semanticsLabel: format.minutes(minutes),
                ),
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

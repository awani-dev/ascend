import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Changes how the alarms are sorted. The list behind it follows at once.
Future<void> showAlarmOrderSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const _AlarmOrderSheet(),
);

class _AlarmOrderSheet extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(settingsProvider.select((s) => s.alarmOrder));
    void set(AlarmOrder value) =>
        ref.change((s) => s.copyWith(alarmOrder: value));
    final (up, down) = switch (order.by) {
      AlarmSort.nextRing => (l10n.soonestFirst, l10n.latestFirst),
      AlarmSort.timeOfDay => (l10n.earliestFirst, l10n.latestFirst),
      AlarmSort.name => (l10n.nameUp, l10n.nameDown),
      AlarmSort.added => (l10n.oldestFirst, l10n.newestFirst),
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.sortAlarms,
                style: context.titleFont(
                  Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            RadioGroup<AlarmSort>(
              groupValue: order.by,
              onChanged: (by) => set(order.copyWith(by: by)),
              child: Column(
                children: [
                  for (final (by, text) in [
                    (AlarmSort.nextRing, l10n.sortNextRing),
                    (AlarmSort.timeOfDay, l10n.sortTimeOfDay),
                    (AlarmSort.name, l10n.sortName),
                    (AlarmSort.added, l10n.sortAdded),
                  ])
                    RadioListTile<AlarmSort>(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      value: by,
                      title: Text(text),
                    ),
                ],
              ),
            ),
            const Divider(indent: 24, endIndent: 24),
            RadioGroup<bool>(
              groupValue: order.descending,
              onChanged: (down) => set(order.copyWith(descending: down)),
              child: Column(
                children: [
                  for (final (value, icon, text) in [
                    (false, Icons.arrow_upward_outlined, up),
                    (true, Icons.arrow_downward_outlined, down),
                  ])
                    RadioListTile<bool>(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      value: value,
                      title: Text(text),
                      secondary: Icon(icon),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer and the one after it, which can be tomorrow's, and the way
/// to the page with the whole day.
class UpcomingTimes extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(prayerPositionProvider.select((p) => p?.next));
    final schedule = ref.watch(prayerScheduleProvider);
    if (next == null || schedule == null) return const SizedBox.shrink();
    final rows = [
      for (final date in [next.day, next.day.addDays(1)])
        if (schedule.day(date).valueOrNull case final day?)
          for (final prayer in Prayer.values)
            if (date != next.day || prayer.index >= next.prayer.index)
              PrayerRow(day: day, prayer: prayer, isOnLine: false),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(children: [...rows.take(2), const _WholeDayLink()]),
      ),
    );
  }
}

class _WholeDayLink extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: Corners.inner,
        onTap: () => unawaited(context.push('/day')),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.wholeDay,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
                Icon(Icons.chevron_right_outlined, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

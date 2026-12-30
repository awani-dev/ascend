import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/roomy_column.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/time_bells.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The five prayers with their bells, and the next one marked. After Isha they
/// are tomorrow's. A tap opens the page with the whole day.
class UpcomingTimes extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(prayerPositionProvider.select((p) => p?.next));
    final schedule = ref.watch(prayerScheduleProvider);
    if (next == null || schedule == null) return const SizedBox.shrink();
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    final format = ref.formatter(context);
    final rows = [
      for (final prayer in Prayer.values)
        if (prayer.isObligatory)
          _Row(
            day: day,
            prayer: prayer,
            name: format.prayer(prayer, weekday: next.day.weekday),
            time: format.time(day[prayer], schedule.place.zoneId),
            isNext: prayer == next.prayer,
            hasPassed: prayer.index < next.prayer.index,
          ),
    ];
    void open() => unawaited(context.push('/day'));
    return Tooltip(
      message: context.l10n.wholeDay,
      child: Semantics(
        button: true,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: RoomyColumn(children: rows),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.day,
    required this.prayer,
    required this.name,
    required this.time,
    required this.isNext,
    required this.hasPassed,
  });

  final PrayerDay day;
  final Prayer prayer;
  final String name;
  final String time;
  final bool isNext;
  final bool hasPassed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ink = isNext
        ? colors.onPrimaryContainer
        : hasPassed
        ? colors.onSurfaceVariant
        : colors.onSurface;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      // Read from further away than any other list.
      fontSize: 18,
      color: ink,
      fontWeight: isNext ? FontWeight.w700 : null,
      fontFeatures: tabularFigures,
    );
    return Container(
      padding: const EdgeInsetsDirectional.only(start: Space.lg),
      decoration: BoxDecoration(
        color: isNext ? colors.primaryContainer : null,
        borderRadius: Corners.inner,
      ),
      child: Row(
        spacing: Space.xs,
        children: [
          Expanded(
            child: NameAndTime(
              // One thing to a screen reader.
              name: Text(name, semanticsLabel: '$name, $time', style: style),
              time: ExcludeSemantics(child: Text(time, style: style)),
            ),
          ),
          PrayerBell(prayer: prayer, day: day, color: ink),
        ],
      ),
    );
  }
}

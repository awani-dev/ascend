import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/row_group.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/time_bells.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

typedef OtherTime = ({ExtraTime time, DateTime at});

/// The last of the other times that has come, and the one that comes next, if
/// that is before the next prayer. Both are null while the settings hide them.
final otherTimesAroundProvider =
    Provider.autoDispose<({OtherTime? last, OtherTime? next})>((ref) {
      final isShown = ref.watch(
        settingsProvider.select((s) => s.display.showsOtherTimes),
      );
      final schedule = ref.watch(prayerScheduleProvider);
      final prayer = ref.watch(prayerPositionProvider)?.next.at;
      if (!isShown || schedule == null || prayer == null) {
        return (last: null, next: null);
      }
      final now = ref.watch(nowProvider);
      // Midnight and the last third belong to the day before.
      final all = <OtherTime>[
        for (final day in schedule.days(
          ref.watch(todayProvider).addDays(-1),
          3,
        ))
          for (final time in ExtraTime.values)
            if (day.extra(time) case final at?) (time: time, at: at),
      ]..sort((a, b) => a.at.compareTo(b.at));
      return (
        last: all.where((other) => !other.at.isAfter(now)).lastOrNull,
        next: all
            .where((t) => t.at.isAfter(now) && !t.at.isAfter(prayer))
            .firstOrNull,
      );
    });

/// The times of [day] that are no obligatory prayer, in a card of their own at
/// the end of home. Who does not want them turns them off in the settings.
class OtherTimes extends ConsumerWidget {
  const new(this.day, {super.key});

  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(otherTimesAroundProvider.select((t) => t.next));
    final tonight = ref
        .watch(prayerScheduleProvider)
        ?.day(day.date.addDays(-1))
        .valueOrNull;
    final tiles = [
      for (final time in ExtraTime.values)
        if (day.extra(time) case final at?)
          // The night that still goes on comes before the next one.
          if (tonight?.extra(time) case final sooner?
              when ref.watch(nowProvider.select(sooner.isAfter)))
            (time: time, at: sooner)
          else
            (time: time, at: at),
    ];
    final columns = context.hasLargeText ? 1 : 2;
    final rows = (tiles.length / columns).ceil();

    /// Round where the card ends, and sharper where two tiles meet.
    BorderRadiusGeometry corners(int index) {
      final isTop = index < columns;
      final isBottom = index ~/ columns == rows - 1;
      final isStart = index % columns == 0;
      final isEnd = index % columns == columns - 1 || index == tiles.length - 1;
      Radius at(bool isOuter) => isOuter ? Corners.card.topLeft : Corners.joint;
      return BorderRadiusDirectional.only(
        topStart: at(isTop && isStart),
        topEnd: at(isTop && isEnd),
        bottomStart: at(isBottom && isStart),
        bottomEnd: at(isBottom && isEnd),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsHeading(context.l10n.otherTimes),
        for (var row = 0; row < rows; row++)
          Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : 2),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  for (final (column, tile)
                      in tiles.skip(row * columns).take(columns).indexed)
                    Expanded(
                      child: Segment(
                        isSelected: tile == next,
                        closed: corners(row * columns + column),
                        child: _Tile(
                          tile,
                          until: tile.time == ExtraTime.duha
                              ? day.duha?.end
                              : null,
                          isNext: tile == next,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One time, which leads to its page.
class _Tile extends ConsumerWidget {
  const new(this.other, {required this.until, required this.isNext});

  final OtherTime other;
  final DateTime? until;
  final bool isNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final format = ref.formatter(context);
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    final (time: kind, :at) = other;
    final name = format.extra(kind);
    final time = format.time(at, zone);
    final note = until == null
        ? null
        : context.l10n.untilTime(format.time(until!, zone));
    final isAhead = ref.watch(nowProvider.select(at.isAfter));
    final quiet = isNext
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    return InkWell(
      onTap: () => unawaited(context.push('/prayer/${extraSubjectName(kind)}')),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: Space.md,
          top: Space.sm,
          end: Space.xs,
          bottom: Space.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MomentSymbol(DayMoment.ofExtra(kind), isMarked: isNext),
                ExtraTimeBell(time: kind, color: quiet),
              ],
            ),
            const SizedBox(height: Space.sm),
            Text(
              name,
              // One thing to a screen reader.
              semanticsLabel: [name, time, ?note].join(', '),
              style: text.bodyMedium?.copyWith(color: quiet),
            ),
            ExcludeSemantics(
              child: Text(
                time,
                style: titleStyle(text.headlineSmall)?.copyWith(
                  color: isNext
                      ? colors.onSecondaryContainer
                      : isAhead
                      ? colors.onSurface
                      : colors.onSurfaceVariant,
                  fontFeatures: tabularFigures,
                ),
              ),
            ),
            if (note != null)
              ExcludeSemantics(
                child: Text(
                  note,
                  style: text.bodySmall?.copyWith(color: quiet),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

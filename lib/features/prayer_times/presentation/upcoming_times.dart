import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time_text.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The five prayers in a row, with the next one marked. After Isha they are
/// tomorrow's. A tap opens the page with the whole day.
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
    final times = [
      for (final prayer in Prayer.values)
        if (prayer.isObligatory)
          (
            name: format.prayer(prayer, weekday: next.day.weekday),
            time: format.time(day[prayer], schedule.place.zoneId),
            isNext: prayer == next.prayer,
            hasPassed: prayer.index < next.prayer.index,
          ),
    ];
    // Five columns would have to shrink large words.
    final isList = context.hasLargeText;
    final cells = [
      for (final (:name, :time, :isNext, :hasPassed) in times)
        _Cell(
          name: name,
          time: time,
          isNext: isNext,
          hasPassed: hasPassed,
          isWide: isList,
        ),
    ];
    void open() => unawaited(context.push('/day'));
    return Tooltip(
      message: context.l10n.wholeDay,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: [
          for (final (:name, :time, isNext: _, hasPassed: _) in times)
            '$name, $time',
        ].join('\n'),
        onTap: open,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: isList
                  ? Column(children: cells)
                  : Row(
                      children: [
                        for (final cell in cells) Expanded(child: cell),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One prayer: its name over its time, or beside it.
class _Cell extends StatelessWidget {
  const new({
    required this.name,
    required this.time,
    required this.isNext,
    required this.hasPassed,
    required this.isWide,
  });

  final String name;
  final String time;
  final bool isNext;
  final bool hasPassed;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ink = isNext
        ? colors.onPrimaryContainer
        : hasPassed
        ? colors.onSurfaceVariant
        : colors.onSurface;
    final weight = isNext ? FontWeight.w700 : null;
    final nameText = Text(
      name,
      style: text.labelMedium?.copyWith(color: ink, fontWeight: weight),
    );
    // Beside each other, times need small letters for AM and PM.
    final timeStyle = text.titleSmall!.copyWith(
      color: ink,
      fontWeight: weight,
      fontFeatures: tabularFigures,
    );
    final timeText = isWide
        ? Text(time, style: timeStyle)
        : Text.rich(timeBesideOthers(time, timeStyle));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isNext ? colors.primaryContainer : null,
        borderRadius: Corners.inner,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? Space.lg : 2,
          vertical: Space.sm,
        ),
        child: isWide
            ? NameAndTime(name: nameText, time: timeText)
            : Column(
                spacing: Space.xs,
                children: [
                  for (final line in [nameText, timeText])
                    FittedBox(fit: BoxFit.scaleDown, child: line),
                ],
              ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The five prayers side by side with the next one marked, so the whole day is
/// on the first screen. After Isha it shows tomorrow. When large text leaves
/// no room for five columns, they become rows.
class PrayerStrip extends ConsumerWidget {
  const new({required this.onTap, super.key});

  /// Shows every time of the day, with the bells.
  final VoidCallback onTap;

  static const _gap = 2.0;
  static final _prayers = [
    for (final prayer in Prayer.values)
      if (prayer.isObligatory) prayer,
  ];

  static TextStyle? _nameStyle(TextTheme text) => text.labelMedium;
  static TextStyle? _timeStyle(TextTheme text) => text.titleSmall?.copyWith(
    fontWeight: FontWeight.w600,
    fontFeatures: tabularFigures,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider);
    final next = ref.watch(positionProvider.select((p) => p?.next));
    if (schedule == null || next == null) return const SizedBox.shrink();
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final daysAway = next.day.differenceInDays(ref.watch(todayProvider));
    final scaler = MediaQuery.textScalerOf(context);
    double width(String value, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final times = [
      for (final prayer in _prayers)
        (
          prayer: prayer,
          name: format.prayer(prayer),
          time: format.time(day[prayer], schedule.place.zoneId),
        ),
    ];
    final widest = [
      for (final (prayer: _, :name, :time) in times) ...[
        width(name, _nameStyle(text)),
        width(time, _timeStyle(text)),
      ],
    ].reduce(math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final column =
            (constraints.maxWidth - _gap * (times.length - 1)) / times.length;
        final fits = widest + 4 <= column;
        final cells = [
          for (final (:prayer, :name, :time) in times)
            _Cell(
              prayer: prayer,
              name: name,
              time: time,
              at: day[prayer],
              isNext: prayer == next.prayer,
              isRow: !fits,
            ),
        ];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          // Opens the page with the bells.
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (daysAway > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 8,
                    bottom: 4,
                  ),
                  child: Text(
                    context.l10n.inDays(daysAway),
                    style: text.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (fits)
                Row(
                  spacing: _gap,
                  children: [for (final cell in cells) Expanded(child: cell)],
                )
              else
                ...cells,
            ],
          ),
        );
      },
    );
  }
}

class _Cell extends ConsumerWidget {
  const new({
    required this.prayer,
    required this.name,
    required this.time,
    required this.at,
    required this.isNext,
    required this.isRow,
  });

  final Prayer prayer;
  final String name;
  final String time;
  final DateTime at;
  final bool isNext;
  final bool isRow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasPassed = !ref.watch(nowProvider.select((now) => now.isBefore(at)));
    final color = isNext
        ? colors.onPrimaryContainer
        : hasPassed
        ? colors.onSurfaceVariant
        : colors.onSurface;
    final icon = IconTheme.merge(
      data: IconThemeData(size: 22, color: color),
      child: DayMoment.ofPrayer(prayer).icon,
    );
    final nameText = Text(
      name,
      style: PrayerStrip._nameStyle(theme.textTheme)?.copyWith(color: color),
    );
    final timeText = Text(
      time,
      style: PrayerStrip._timeStyle(theme.textTheme)?.copyWith(color: color),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isNext ? colors.primaryContainer : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: isRow
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  icon,
                  Expanded(child: nameText),
                  timeText,
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(spacing: 3, children: [icon, nameText, timeText]),
            ),
    );
  }
}

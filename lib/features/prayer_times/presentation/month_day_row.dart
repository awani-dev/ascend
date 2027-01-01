import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// Without extra space between the letters, all times fit on a small phone.
TextStyle? monthTimeStyle(TextTheme text) =>
    text.bodyMedium?.copyWith(fontFeatures: tabularFigures, letterSpacing: 0);

/// One day of the month, in a table or with its times below its date.
class MonthDayRow extends ConsumerWidget {
  const new({
    required this.day,
    required this.hijri,
    required this.isHijri,
    required this.isStriped,
    required this.dateWidth,
    required this.numberWidth,
    required this.perLine,
    required this.time,
    super.key,
  });

  final PrayerDay day;
  final HijriDate? hijri;
  final bool isHijri;
  final bool isStriped;
  final double dateWidth;
  final double numberWidth;

  /// How many times stand side by side below the date. Null for a row of a
  /// table.
  final int? perLine;
  final String Function(Prayer) time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final date = day.date;
    final isToday = date == ref.watch(todayProvider);
    final event = switch (hijri) {
      final day? => IslamicEvent.on(day),
      null => null,
    };
    final ink = isToday ? colors.onPrimaryContainer : colors.onSurface;
    final soft = isToday ? colors.onPrimaryContainer : colors.onSurfaceVariant;
    final dateCell = _DateCell(
      date: date,
      hijriDay: hijri?.day,
      isHijri: isHijri,
      isToday: isToday,
      width: dateWidth,
      numberWidth: numberWidth,
    );
    final name = text.labelSmall?.copyWith(color: soft);
    String nameOf(Prayer prayer) =>
        format.prayer(prayer, weekday: date.weekday);
    Widget timeOf(Prayer prayer) => Text(
      time(prayer),
      textAlign: TextAlign.center,
      style: monthTimeStyle(text)?.copyWith(
        // Sunrise ends Fajr and is no prayer.
        color: prayer == Prayer.sunrise ? soft : ink,
        fontWeight: isToday ? FontWeight.w700 : null,
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      selected: isToday,
      label: [
        format.fullDate(date),
        if (hijri case final day?) format.hijri(day),
        if (event != null) format.event(event),
        for (final prayer in Prayer.values)
          '${nameOf(prayer)} ${time(prayer).replaceFirst('\n', ' ')}',
      ].join(', '),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
        decoration: BoxDecoration(
          color: isToday
              ? colors.primaryContainer
              : isStriped
              ? colors.surfaceContainerHigh
              : null,
          borderRadius: Corners.badge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (perLine == null)
              Row(
                children: [
                  dateCell,
                  for (final prayer in Prayer.values)
                    Expanded(child: timeOf(prayer)),
                ],
              )
            else
              dateCell,
            if (event != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 4),
                child: Text(
                  format.event(event),
                  style: text.labelLarge?.copyWith(
                    color: isToday ? ink : colors.primary,
                  ),
                ),
              ),
            if (perLine case final perLine?)
              ..._timesBelow(perLine, nameOf, name, timeOf),
          ],
        ),
      ),
    );
  }

  /// Each time below or beside the name of its prayer.
  static List<Widget> _timesBelow(
    int perLine,
    String Function(Prayer) nameOf,
    TextStyle? name,
    Widget Function(Prayer) timeOf,
  ) => perLine == 1
      ? [
          for (final prayer in Prayer.values)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, Space.xs, 4, 0),
              child: Row(
                spacing: Space.sm,
                children: [
                  Expanded(child: Text(nameOf(prayer), style: name)),
                  timeOf(prayer),
                ],
              ),
            ),
        ]
      : [
          for (var i = 0; i < Prayer.values.length; i += perLine)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final prayer in Prayer.values.skip(i).take(perLine))
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            nameOf(prayer),
                            maxLines: 1,
                            softWrap: false,
                            style: name,
                          ),
                          timeOf(prayer),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ];
}

/// The day of the month in both calendars, and of the week.
class _DateCell extends ConsumerWidget {
  const new({
    required this.date,
    required this.hijriDay,
    required this.isHijri,
    required this.isToday,
    required this.width,
    required this.numberWidth,
  });

  final CivilDate date;
  final int? hijriDay;
  final bool isHijri;
  final bool isToday;
  final double width;
  final double numberWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ink = isToday ? colors.onPrimaryContainer : colors.onSurface;
    final soft = isToday ? colors.onPrimaryContainer : colors.onSurfaceVariant;
    final format = ref.formatter(context);
    final isFriday = date.weekday == DateTime.friday;
    final other = hijriDay;
    return SizedBox(
      width: width,
      child: Row(
        children: [
          const SizedBox(width: 4),
          SizedBox(
            width: numberWidth,
            child: Text(
              format.digits((isHijri ? other : date.day) ?? date.day),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(color: ink, height: 1.1),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  format.weekdayShort(date.weekday),
                  maxLines: 1,
                  softWrap: false,
                  style: text.labelMedium?.copyWith(
                    color: isFriday && !isToday ? colors.primary : ink,
                    fontWeight: isFriday ? FontWeight.w700 : null,
                  ),
                ),
                if (other != null)
                  Text(
                    format.digits(isHijri ? date.day : other),
                    style: text.labelMedium?.copyWith(color: soft),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

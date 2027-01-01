import 'dart:math' as math;

import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The days, on a new card where the other calendar begins a month. Each card
/// names the columns again. With large text a table would hide half of its
/// columns, so there each day names its own times, below its date.
class MonthDays extends ConsumerWidget {
  const new({
    required this.days,
    required this.zone,
    required this.isHijri,
    required this.todayKey,
    super.key,
  });

  final List<PrayerDay> days;
  final String zone;
  final bool isHijri;

  /// Finds the row of today, to scroll to it.
  final GlobalKey todayKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final text = Theme.of(context).textTheme;
    final hijri = {
      for (final day in days) day.date: ref.watch(hijriOfDayProvider(day.date)),
    };
    final parts = <List<PrayerDay>>[];
    for (final day in days) {
      final starts = isHijri ? day.date.day == 1 : hijri[day.date]?.day == 1;
      if (parts.isEmpty || starts) parts.add([]);
      parts.last.add(day);
    }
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

    final columns = [
      for (final prayer in Prayer.values)
        [
          width(format.prayer(prayer), _nameStyle(text)),
          width(_time(format, days.first[prayer]), _timeStyle(text)),
          width(_time(format, days.last[prayer]), _timeStyle(text)),
        ],
    ];
    // All are as wide as the widest text, and 4 stay free between neighbours.
    final column = [
      for (final widths in columns) ...widths,
      for (var i = 1; i < columns.length; i++)
        for (var line = 0; line < 3; line++)
          (columns[i - 1][line] + columns[i][line]) / 2 + 4,
    ].reduce(math.max);
    // In many fonts a 1 is narrower than the other digits, and a 4 wider.
    final number = [
      for (var day = 1; day <= 31; day++)
        width(format.digits(day), text.titleLarge),
    ].reduce(math.max);
    final date =
        [
          for (var weekday = 1; weekday <= 7; weekday++)
            width(format.weekdayShort(weekday), text.labelMedium),
        ].reduce(math.max) +
        number +
        14;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final needed = date + column * Prayer.values.length + 16;
        // A table that hides less than a column is moved with a finger.
        final perLine = needed - width < column
            ? null
            : [3, 2, 1].firstWhere(
                (count) => (column + 8) * count + 16 <= width || count == 1,
              );
        return Column(
          spacing: 12,
          children: [
            for (final part in parts)
              Card(
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: perLine != null ? width : math.max(width, needed),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CardTitle(
                          text: isHijri
                              ? format.month(part.first.date)
                              : switch (hijri[part.first.date]) {
                                  final day? => format.hijriMonthYear(day),
                                  null => '',
                                },
                        ),
                        if (perLine == null) _Names(dateWidth: date),
                        for (final (index, day) in part.indexed)
                          _DayRow(
                            key: day.date == today ? todayKey : null,
                            day: day,
                            hijri: hijri[day.date],
                            isHijri: isHijri,
                            isStriped: index.isEven,
                            dateWidth: date,
                            numberWidth: number,
                            perLine: perLine,
                            time: (prayer) => _time(format, day[prayer]),
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// A 12-hour time puts its half of the day on a second line.
  String _time(Formatter format, DateTime at) =>
      format.time(at, zone).replaceFirst(RegExp(r'\s'), '\n');
}

// Without extra space between the letters, all times fit on a small phone.
TextStyle? _timeStyle(TextTheme text) =>
    text.bodyMedium?.copyWith(fontFeatures: tabularFigures, letterSpacing: 0);

TextStyle? _nameStyle(TextTheme text) =>
    text.labelSmall?.copyWith(letterSpacing: 0);

class _CardTitle extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      text,
      style: titleStyle(Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// An icon and a name above each column.
class _Names extends ConsumerWidget {
  const new({required this.dateWidth});
  final double dateWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final format = ref.formatter(context);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Row(
          children: [
            SizedBox(width: dateWidth),
            for (final prayer in Prayer.values)
              Expanded(
                child: Column(
                  spacing: 4,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: 22,
                        color: DayMoment.ofPrayer(prayer).hue.of(context).ink,
                      ),
                      child: DayMoment.ofPrayer(prayer).icon,
                    ),
                    Text(
                      format.prayer(prayer),
                      maxLines: 1,
                      softWrap: false,
                      style: _nameStyle(theme.textTheme)
                          ?.copyWith(color: color),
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

class _DayRow extends ConsumerWidget {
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
      style: _timeStyle(text)?.copyWith(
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
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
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

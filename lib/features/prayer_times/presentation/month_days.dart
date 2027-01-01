import 'dart:math' as math;

import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/month_day_row.dart';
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
          width(_time(format, days.first[prayer]), monthTimeStyle(text)),
          width(_time(format, days.last[prayer]), monthTimeStyle(text)),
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
        12;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final needed = date + column * Prayer.values.length + 12;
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
                          MonthDayRow(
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
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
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
                        color: Theme.of(context).colorScheme.primary,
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

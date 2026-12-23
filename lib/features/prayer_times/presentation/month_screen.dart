import 'dart:math' as math;

import 'package:ascend/core/format.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A month of prayer times, by the Gregorian or the Hijri calendar. Every day
/// shows both dates.
class MonthScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  bool _isHijri = false;
  bool _forward = true;

  /// A day of the month shown, or null for today's.
  CivilDate? _at;

  MonthSpan? _span(CivilDate date) => _isHijri
      ? MonthSpan.hijri(date, (day) => ref.read(hijriOfDayProvider(day)))
      : MonthSpan.gregorian(date);

  void _show(CivilDate? date, {required bool forward}) => setState(() {
    _at = date;
    _forward = forward;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = ref.watch(scheduleProvider);
    final today = ref.watch(todayProvider);
    // The correction moves the Hijri months.
    ref.watch(settingsProvider.select((s) => s.hijri));
    final span = _span(_at ?? today) ?? MonthSpan.gregorian(_at ?? today);
    final showsToday = span.contains(today);
    void turn(int by) => _show(
      by > 0 ? span.last.addDays(1) : span.first.addDays(-1),
      forward: by > 0,
    );
    return ScrollPage(
      title: l10n.monthTitle,
      actions: [
        if (!showsToday)
          TextButton(
            onPressed: () =>
                _show(null, forward: today.differenceInDays(span.first) > 0),
            child: Text(l10n.today),
          ),
      ],
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            Center(
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.gregorian)),
                  ButtonSegment(value: true, label: Text(l10n.hijri)),
                ],
                selected: {_isHijri},
                onSelectionChanged: (picked) => setState(() {
                  // Stays near the days on screen.
                  _at = showsToday ? null : span.first.addDays(14);
                  _isHijri = picked.first;
                }),
              ),
            ),
            const SizedBox(height: 12),
            _Header(span: span, isHijri: _isHijri, onTurn: turn),
            const SizedBox(height: 12),
            if (schedule == null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.locationNeeded, textAlign: TextAlign.center),
              )
            else
              GestureDetector(
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity.abs() < 200) return;
                  final rightToLeft =
                      Directionality.of(context) == TextDirection.rtl;
                  turn((velocity < 0) == rightToLeft ? -1 : 1);
                },
                child: SlideSwitcher(
                  forward: _forward,
                  child: _Days(
                    key: ValueKey((span.first, _isHijri)),
                    days: schedule.days(span.first, span.length).toList(),
                    zone: schedule.place.zoneId,
                    isHijri: _isHijri,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              l10n.holidaysHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The month in both calendars, between arrows to its neighbours.
class _Header extends ConsumerWidget {
  const new({required this.span, required this.isHijri, required this.onTurn});

  final MonthSpan span;
  final bool isHijri;
  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    final format = ref.formatter(context);
    final starts = ref.watch(hijriOfDayProvider(span.first));
    final ends = ref.watch(hijriOfDayProvider(span.last));
    final hijri = starts == null || ends == null
        ? ''
        : _range(_hijriMonth(format, starts), _hijriMonth(format, ends));
    final gregorian = _range(format.month(span.first), format.month(span.last));
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.previousMonth,
              color: color,
              onPressed: () => onTurn(-1),
              icon: const Icon(Icons.chevron_left_outlined),
            ),
            Expanded(
              child: FadeSwitcher(
                alignment: Alignment.center,
                child: Column(
                  key: ValueKey((span.first, isHijri)),
                  children: [
                    Text(
                      isHijri ? hijri : gregorian,
                      textAlign: TextAlign.center,
                      style: context
                          .titleFont(theme.textTheme.headlineSmall)
                          ?.copyWith(color: color),
                    ),
                    Text(
                      isHijri ? gregorian : hijri,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: color),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.nextMonth,
              color: color,
              onPressed: () => onTurn(1),
              icon: const Icon(Icons.chevron_right_outlined),
            ),
          ],
        ),
      ),
    );
  }

  static String _range(String from, String to) =>
      from == to || from.isEmpty ? to : '$from – $to';
}

String _hijriMonth(Formatter format, HijriDate date) =>
    format.digits('${format.hijriMonth(date.month)} ${date.year}');

/// The days, on a new card where the other calendar begins a month. Each card
/// names the columns again.
class _Days extends ConsumerWidget {
  const new({
    required this.days,
    required this.zone,
    required this.isHijri,
    super.key,
  });

  final List<PrayerDay> days;
  final String zone;
  final bool isHijri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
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
    // Every column is wide enough for the longest name and time.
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

    final column =
        [
          for (final prayer in Prayer.values) ...[
            width(format.prayer(prayer), text.labelSmall),
            width(_time(format, days.first[prayer]), _timeStyle(text)),
            width(_time(format, days.last[prayer]), _timeStyle(text)),
          ],
        ].reduce(math.max) +
        4;
    final number = width(format.digits(28), text.titleLarge);
    final date =
        [
          for (var weekday = 1; weekday <= 7; weekday++)
            width(format.weekdayShort(weekday), text.labelMedium),
        ].reduce(math.max) +
        number +
        14;
    return Column(
      spacing: 12,
      children: [
        for (final part in parts)
          Card(
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: math.max(
                    constraints.maxWidth,
                    date + column * Prayer.values.length + 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CardTitle(
                        text: isHijri
                            ? format.month(part.first.date)
                            : switch (hijri[part.first.date]) {
                                final day? => _hijriMonth(format, day),
                                null => '',
                              },
                      ),
                      _Names(dateWidth: date),
                      for (final (index, day) in part.indexed)
                        _DayRow(
                          day: day,
                          hijri: hijri[day.date],
                          isHijri: isHijri,
                          isStriped: index.isEven,
                          dateWidth: date,
                          numberWidth: number,
                          time: (prayer) => _time(format, day[prayer]),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// A 12-hour time puts its half of the day on a second line.
  String _time(Formatter format, DateTime at) =>
      format.time(at, zone).replaceFirst(RegExp(r'\s'), '\n');
}

TextStyle? _timeStyle(TextTheme text) =>
    text.bodyMedium?.copyWith(fontFeatures: tabularFigures);

class _CardTitle extends StatelessWidget {
  const new({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      text,
      style: context.titleFont(Theme.of(context).textTheme.titleMedium),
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
                      data: IconThemeData(size: 22, color: color),
                      child: DayMoment.ofPrayer(prayer).icon,
                    ),
                    Text(
                      format.prayer(prayer),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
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
    required this.time,
  });

  final PrayerDay day;
  final HijriDate? hijri;
  final bool isHijri;
  final bool isStriped;
  final double dateWidth;
  final double numberWidth;
  final String Function(Prayer) time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final date = day.date;
    final isToday = date == ref.watch(todayProvider);
    final isFriday = date.weekday == DateTime.friday;
    final event = switch (hijri) {
      final day? => IslamicEvent.on(day),
      null => null,
    };
    // White Days come every month and would crowd the table.
    final named = event == IslamicEvent.whiteDay ? null : event;
    final ink = isToday ? colors.onPrimaryContainer : colors.onSurface;
    final soft = isToday ? colors.onPrimaryContainer : colors.onSurfaceVariant;
    final other = hijri?.day;
    return Semantics(
      container: true,
      excludeSemantics: true,
      selected: isToday,
      label: [
        format.fullDate(date),
        if (hijri case final day?) format.hijri(day),
        if (named != null) format.event(named),
        for (final prayer in Prayer.values)
          '${format.prayer(prayer)} ${time(prayer).replaceFirst('\n', ' ')}',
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
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: dateWidth,
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      SizedBox(
                        width: numberWidth,
                        child: Text(
                          format.digits(
                            (isHijri ? other : date.day) ?? date.day,
                          ),
                          textAlign: TextAlign.center,
                          style: text.titleLarge?.copyWith(
                            color: ink,
                            height: 1.1,
                          ),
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
                                color: isFriday && !isToday
                                    ? colors.primary
                                    : ink,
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
                ),
                for (final prayer in Prayer.values)
                  Expanded(
                    child: Text(
                      time(prayer),
                      textAlign: TextAlign.center,
                      style: _timeStyle(text)?.copyWith(
                        // Sunrise ends Fajr and is no prayer.
                        color: prayer == Prayer.sunrise ? soft : ink,
                        fontWeight: isToday ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
              ],
            ),
            if (named != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 4),
                child: Text(
                  format.event(named),
                  style: text.labelLarge?.copyWith(
                    color: isToday ? ink : colors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

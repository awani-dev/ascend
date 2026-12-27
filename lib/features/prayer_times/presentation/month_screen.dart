import 'dart:async';

import 'package:ascend/core/controls/turn_row.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/presentation/calendar_sheet.dart';
import 'package:ascend/features/prayer_times/presentation/month_days.dart';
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
    final schedule = ref.watch(prayerScheduleProvider);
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
        if (schedule != null)
          IconButton(
            tooltip: l10n.downloadTimes,
            onPressed: () => unawaited(
              showCalendarSheet(
                context,
                schedule: schedule,
                month: span,
                isHijri: _isHijri,
              ),
            ),
            icon: const Icon(Icons.download_outlined),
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
                  // A long name gets smaller rather than break inside.
                  for (final (value, name) in [
                    (false, l10n.gregorian),
                    (true, l10n.hijri),
                  ])
                    ButtonSegment(
                      value: value,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(name),
                      ),
                    ),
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
              EmptyState.place(text: l10n.locationNeeded)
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
                  child: MonthDays(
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
    final format = ref.formatter(context);
    final starts = ref.watch(hijriOfDayProvider(span.first));
    final ends = ref.watch(hijriOfDayProvider(span.last));
    final hijri = starts == null || ends == null
        ? ''
        : _range(format.hijriMonthYear(starts), format.hijriMonthYear(ends));
    final gregorian = _range(format.month(span.first), format.month(span.last));
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: TurnRow(
          previous: l10n.previousMonth,
          next: l10n.nextMonth,
          onTurn: onTurn,
          child: FadeSwitcher(
            alignment: Alignment.center,
            child: Column(
              key: ValueKey((span.first, isHijri)),
              children: [
                Text(
                  isHijri ? hijri : gregorian,
                  textAlign: TextAlign.center,
                  style: titleStyle(theme.textTheme.headlineSmall),
                ),
                Text(
                  isHijri ? gregorian : hijri,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _range(String from, String to) =>
      from == to || from.isEmpty ? to : '$from – $to';
}

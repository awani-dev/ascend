import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One month in weeks, with its name in both calendars and the ways to the
/// months beside it: two buttons, or a swipe.
class MonthGrid extends ConsumerWidget {
  const new({
    required this.offset,
    required this.forward,
    required this.onShow,
    required this.day,
    super.key,
  });

  /// Months from the current one.
  final int offset;

  /// Whether the last change went to a later month.
  final bool forward;
  final ValueChanged<int> onShow;
  final Widget Function(CivilDate date) day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(
      settingsProvider.select((s) => s.display.firstWeekday),
    );
    final first = CivilDate(today.year, today.month + offset, 1);
    final length = CivilDate(
      first.year,
      first.month + 1,
      1,
    ).differenceInDays(first);
    final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final leading = (first.weekday - firstWeekday) % 7;
    final hijriStart = ref.watch(hijriOfDayProvider(first));
    final hijriEnd = ref.watch(hijriOfDayProvider(first.addDays(length - 1)));

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousMonth,
              onPressed: () => onShow(offset - 1),
              icon: const Icon(Icons.chevron_left_outlined),
            ),
            Expanded(
              child: FadeSwitcher(
                alignment: Alignment.topCenter,
                child: Column(
                  key: ValueKey(first),
                  children: [
                    Text(
                      format.month(first),
                      style: theme.textTheme.titleLarge,
                    ),
                    if (hijriStart != null && hijriEnd != null)
                      Text(
                        _hijriRange(format.hijriMonth, hijriStart, hijriEnd),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.nextMonth,
              onPressed: () => onShow(offset + 1),
              icon: const Icon(Icons.chevron_right_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  isLarge
                      ? format.weekdayNarrow((firstWeekday - 1 + i) % 7 + 1)
                      : format.weekdayShort((firstWeekday - 1 + i) % 7 + 1),
                  semanticsLabel: format.weekdayLong(
                    (firstWeekday - 1 + i) % 7 + 1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity.abs() < 200) return;
            final rightToLeft = Directionality.of(context) == TextDirection.rtl;
            onShow(offset + ((velocity < 0) == rightToLeft ? -1 : 1));
          },
          child: EaseSize(
            alignment: Alignment.topCenter,
            child: SlideSwitcher(
              forward: forward,
              child: Column(
                key: ValueKey(first),
                children: [
                  for (var row = 0; row * 7 < leading + length; row++)
                    Row(
                      children: [
                        for (var column = 0; column < 7; column++)
                          Expanded(
                            child: switch (row * 7 + column - leading) {
                              final index when index >= 0 && index < length =>
                                day(first.addDays(index)),
                              _ => const SizedBox(height: 64),
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _hijriRange(
    String Function(int) name,
    HijriDate start,
    HijriDate end,
  ) => start.month == end.month
      ? name(start.month)
      : '${name(start.month)} – ${name(end.month)}';
}

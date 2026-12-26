import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/presentation/fasting_plan_screen.dart';
import 'package:ascend/features/hijri/presentation/calendar_day_cell.dart';
import 'package:ascend/features/hijri/presentation/calendar_events.dart';
import 'package:ascend/features/hijri/presentation/month_grid.dart';
import 'package:ascend/features/moon/presentation/moon_providers.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Month grid with Gregorian and Hijri dates side by side.
class CalendarScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  int _offset = 0;
  bool _forward = true;
  CivilDate? _selected;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showMonth(int offset) => setState(() {
    _forward = offset > _offset;
    _offset = offset;
  });

  /// Opens the month of [date], selects it and returns to the grid.
  void _goTo(CivilDate date, CivilDate today) {
    _selected = date;
    _showMonth((date.year - today.year) * 12 + date.month - today.month);
    if (_scroll.hasClients && _scroll.offset > 0) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(0);
      } else {
        _scroll.animateTo(
          0,
          duration: Motion.of(context, Motion.long),
          curve: Motion.curve,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final selected = _selected ?? today;

    return ScrollPage(
      controller: _scroll,
      title: l10n.calendar,
      actions: [
        if (_offset != 0 || selected != today)
          TextButton(
            onPressed: () => _goTo(today, today),
            child: Text(l10n.today),
          ),
      ],
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          children: [
            _MoonCard(date: selected),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    MonthGrid(
                      offset: _offset,
                      forward: _forward,
                      onShow: _showMonth,
                      day: (date) => CalendarDayCell(
                        date: date,
                        isToday: date == today,
                        isSelected: date == selected,
                        onTap: () => setState(() => _selected = date),
                      ),
                    ),
                    CalendarLegend(
                      month: CivilDate(today.year, today.month + _offset, 1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _PlanTile(),
            const SizedBox(height: 16),
            UpcomingEvents(onTap: (date) => _goTo(date, today)),
            const SizedBox(height: 16),
            CalendarDayDetails(date: selected),
          ],
        ),
      ],
    );
  }
}

/// The chosen day with its Hijri date and how the moon looks.
class _MoonCard extends ConsumerWidget {
  const new({required this.date});
  final CivilDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hijri = ref.watch(hijriOfDayProvider(date));
    if (hijri == null) return const SizedBox.shrink();
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final moon = ref.watch(moonOfDayProvider(date));
    const sky = Sky.night;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: sky.gradient),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => unawaited(context.push('/moon')),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: MoonDisc(
                      cycle: moon.light.cycle,
                      size: 72,
                      isSouthern: ref.watch(isSouthernProvider),
                      shade: Color.lerp(sky.middle, Sky.foreground, 0.14)!,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: FadeSwitcher(
                      child: Column(
                        key: ValueKey(date),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            format.hijri(hijri),
                            style: titleStyle(text.titleLarge)
                                ?.copyWith(color: Sky.foreground),
                          ),
                          Text(
                            format.fullDate(date),
                            style: text.bodyMedium?.copyWith(
                              color: Sky.foreground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${format.moonPhase(moon.phase)} · '
                            '${format.percent(moon.light.lit)}',
                            style: text.titleSmall?.copyWith(
                              color: Sky.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_outlined,
                    color: Sky.foreground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The way to the fasting plan, with its next day.
class _PlanTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      const Card(clipBehavior: Clip.antiAlias, child: FastingPlanTile());
}

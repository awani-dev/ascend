import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_plan_screen.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/hijri/presentation/month_grid.dart';
import 'package:ascend/features/moon/presentation/moon_providers.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The next yearly events, kept so the calendar opens with them. They only
/// change with the date or the settings.
final upcomingEventsProvider = Provider<List<UpcomingEvent>>((ref) {
  final adjustment = ref.watch(
    settingsProvider.select((s) => s.hijri.dayAdjustment),
  );
  ref.watch(settingsProvider.select((s) => s.hijri.system));
  final hijri = ref
      .watch(servicesProvider)
      .hijriFor(ref.read(settingsProvider));
  return IslamicEvent.upcoming(
    ref.watch(todayProvider),
    (date) => hijri.forDaytimeOf(date, adjustment: adjustment).valueOrNull,
  );
});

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
                      day: (date) => _DayCell(
                        date: date,
                        isToday: date == today,
                        isSelected: date == selected,
                        onTap: () => setState(() => _selected = date),
                      ),
                    ),
                    _Legend(
                      month: CivilDate(today.year, today.month + _offset, 1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _PlanTile(),
            const SizedBox(height: 16),
            _UpcomingEvents(onTap: (date) => _goTo(date, today)),
            const SizedBox(height: 16),
            _DayDetails(date: selected),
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

class _DayCell extends ConsumerWidget {
  const new({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final CivilDate date;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final event = hijri == null ? null : IslamicEvent.on(hijri);
    final isFasted = ref.watch(fastedDayProvider(date));
    final foreground = isToday
        ? colors.onPrimary
        : isFasted
        ? colors.onPrimaryContainer
        : colors.onSurface;
    final moon = ref.watch(moonOfDayProvider(date)).phase;
    return Semantics(
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      label: [
        format.fullDate(date),
        if (hijri != null) format.hijri(hijri),
        if (isFasted) context.l10n.fasting,
        if (event != null) format.event(event),
        if (moon.isInstant) format.moonPhase(moon),
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          animationDuration: Motion.of(context, Motion.short),
          color: colors.primaryContainer.withValues(alpha: isFasted ? 1 : 0),
          shape: RoundedRectangleBorder(
            borderRadius: Corners.badge,
            side: isSelected
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            // Today keeps the colour of a fasted day around its own.
            child: Container(
              margin: EdgeInsets.all(isToday && isFasted ? 5 : 0),
              padding: const EdgeInsets.symmetric(vertical: 4),
              constraints: BoxConstraints(
                minHeight: isToday && isFasted ? 50 : 60,
              ),
              decoration: BoxDecoration(
                borderRadius: isFasted ? Corners.bar : Corners.badge,
                color: isToday ? colors.primary : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    format.digits(date.day),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        Text(
                          hijri == null ? '' : format.digits(hijri.day),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isToday || isFasted
                                ? foreground
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        // New, quarter and full moons, on the day they happen.
                        if (moon.isInstant) ...[
                          const SizedBox(width: 4),
                          MoonDisc(
                            cycle: moon.index / 8,
                            size: 11,
                            isSouthern: ref.watch(isSouthernProvider),
                            shade: Sky.night.horizon,
                            rim: colors.outline,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: _EventMark(
                      event,
                      color: isToday ? foreground : colors.tertiary,
                    ),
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

/// A dot for White Days, a bar for the days that come once a year.
class _EventMark extends StatelessWidget {
  const new(this.event, {required this.color});

  /// Null keeps the room free.
  final IslamicEvent? event;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 5,
    width: event == IslamicEvent.whiteDay ? 5 : 16,
    decoration: BoxDecoration(
      borderRadius: Corners.bar,
      color: event == null ? null : color,
    ),
  );
}

/// What the marks of a [month] mean, as far as it has any.
class _Legend extends ConsumerWidget {
  const new({required this.month});

  /// Its first day.
  final CivilDate month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final events = <IslamicEvent>{};
    var hasFast = false;
    for (var date = month; date.month == month.month; date = date.addDays(1)) {
      hasFast |= ref.watch(fastedDayProvider(date));
      final hijri = ref.watch(hijriOfDayProvider(date));
      final event = hijri == null ? null : IslamicEvent.on(hijri);
      if (event != null) events.add(event);
    }
    return EaseSize(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: hasFast || events.isNotEmpty
            ? const EdgeInsets.fromLTRB(8, 12, 8, 8)
            : EdgeInsets.zero,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final (mark, name) in [
              if (hasFast)
                (
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  context.l10n.fasting,
                ),
              for (final event in events)
                (
                  _EventMark(event, color: colors.tertiary),
                  event == IslamicEvent.whiteDay
                      ? context.l10n.fastWhiteDays
                      : format.event(event),
                ),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  mark,
                  const SizedBox(width: 8),
                  Flexible(child: Text(name, style: theme.textTheme.bodySmall)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DayDetails extends ConsumerWidget {
  const new({required this.date});
  final CivilDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final event = hijri == null ? null : IslamicEvent.on(hijri);
    final schedule = ref.watch(prayerScheduleProvider);
    final day = schedule?.day(date).valueOrNull;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FadeSwitcher(
          child: Column(
            key: ValueKey(date),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(format.fullDate(date), style: theme.textTheme.titleMedium),
              if (hijri != null) Text(format.hijri(hijri)),
              if (FastingPlan.isForbidden(hijri))
                Text(context.l10n.noFastingDay)
              else if (ref.watch(fastedDayProvider(date)))
                Text(context.l10n.fasting),
              if (event != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    format.event(event),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ),
              if (day != null) ...[
                const SizedBox(height: 12),
                for (final prayer in Prayer.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(child: Text(format.prayer(prayer))),
                        Text(format.time(day[prayer], schedule!.place.zoneId)),
                      ],
                    ),
                  ),
              ],
            ],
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

/// Cards for the coming holidays, soonest first. Tapping one shows its month.
class _UpcomingEvents extends ConsumerWidget {
  const new({required this.onTap});
  final ValueChanged<CivilDate> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider);
    if (events.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          l10n.nextHolidays,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, item) in events.indexed)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Card(
                      color: index == 0 ? colors.primaryContainer : null,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onTap(item.date),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: DefaultTextStyle.merge(
                            style: TextStyle(
                              color: index == 0
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(format.digits(l10n.inDays(item.daysAway))),
                                const SizedBox(height: 4),
                                Text(
                                  format.event(item.event),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: index == 0
                                        ? colors.onPrimaryContainer
                                        : colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(format.shortDate(item.date)),
                                Text(format.hijri(item.hijri)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Text(
            l10n.holidaysHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

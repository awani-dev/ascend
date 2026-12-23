import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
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
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(
      settingsProvider.select((s) => s.display.firstWeekday),
    );
    final first = CivilDate(today.year, today.month + _offset, 1);
    final length = CivilDate(
      first.year,
      first.month + 1,
      1,
    ).differenceInDays(first);
    final leading = (first.weekday - firstWeekday) % 7;
    final selected = _selected ?? today;
    final theme = Theme.of(context);
    final hijriStart = ref.watch(hijriOfDayProvider(first));
    final hijriEnd = ref.watch(hijriOfDayProvider(first.addDays(length - 1)));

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
                    Row(
                      children: [
                        IconButton(
                          tooltip: l10n.previousMonth,
                          onPressed: () => _showMonth(_offset - 1),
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
                                    _hijriRange(
                                      format.hijriMonth,
                                      hijriStart,
                                      hijriEnd,
                                    ),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.nextMonth,
                          onPressed: () => _showMonth(_offset + 1),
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
                              format.weekdayShort(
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
                        final rightToLeft =
                            Directionality.of(context) == TextDirection.rtl;
                        _showMonth(
                          _offset + ((velocity < 0) == rightToLeft ? -1 : 1),
                        );
                      },
                      child: EaseSize(
                        alignment: Alignment.topCenter,
                        child: SlideSwitcher(
                          forward: _forward,
                          child: Column(
                            key: ValueKey(first),
                            children: [
                              for (
                                var row = 0;
                                row * 7 < leading + length;
                                row++
                              )
                                Row(
                                  children: [
                                    for (var column = 0; column < 7; column++)
                                      Expanded(
                                        child: switch (row * 7 +
                                            column -
                                            leading) {
                                          final index
                                              when index >= 0 &&
                                                  index < length =>
                                            _DayCell(
                                              date: first.addDays(index),
                                              isToday:
                                                  first.addDays(index) == today,
                                              isSelected:
                                                  first.addDays(index) ==
                                                  selected,
                                              onTap: () => setState(
                                                () => _selected = first.addDays(
                                                  index,
                                                ),
                                              ),
                                            ),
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
                ),
              ),
            ),
            const SizedBox(height: 16),
            _UpcomingEvents(onTap: (date) => _goTo(date, today)),
            const SizedBox(height: 16),
            _DayDetails(date: selected),
          ],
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
                            style: context
                                .titleFont(text.titleLarge)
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
    final foreground = isToday ? colors.onPrimary : colors.onSurface;
    final moon = ref.watch(moonOfDayProvider(date)).phase;
    return Semantics(
      button: true,
      selected: isSelected,
      excludeSemantics: true,
      label: [
        format.fullDate(date),
        if (hijri != null) format.hijri(hijri),
        if (event != null) format.event(event),
        if (moon.isInstant) format.moonPhase(moon),
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          animationDuration: Motion.of(context, Motion.short),
          color: isToday ? colors.primary : colors.primary.withValues(alpha: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: isSelected
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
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
                            color: isToday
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
                  Container(
                    height: 5,
                    width: event == IslamicEvent.whiteDay ? 5 : 16,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: event == null
                          ? null
                          : (isToday ? foreground : colors.tertiary),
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

class _DayDetails extends ConsumerWidget {
  const new({required this.date});
  final CivilDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final event = hijri == null ? null : IslamicEvent.on(hijri);
    final schedule = ref.watch(scheduleProvider);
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            l10n.nextHolidays,
            style: context.titleFont(theme.textTheme.titleLarge),
          ),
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
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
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

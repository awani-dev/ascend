import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/moon/presentation/moon_providers.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One day of the grid, with both dates and the marks for what it is.
class CalendarDayCell extends ConsumerWidget {
  const new({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
    super.key,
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
class CalendarLegend extends ConsumerWidget {
  const new({required this.month, super.key});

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

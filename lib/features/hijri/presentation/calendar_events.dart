import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    hijri.lookup(adjustment),
  );
});

/// The chosen day in words: its dates, a fast or an event, and its prayers.
class CalendarDayDetails extends ConsumerWidget {
  const new({required this.date, super.key});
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
                        Expanded(
                          child: Text(
                            format.prayer(prayer, weekday: day.date.weekday),
                          ),
                        ),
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
class UpcomingEvents extends ConsumerWidget {
  const new({required this.onTap, super.key});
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

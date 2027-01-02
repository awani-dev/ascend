import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/wavy_progress.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The day, from Fajr to Maghrib, or the night after it, that is now. Null
/// where the times around it cannot be calculated.
final _dayPartProvider =
    Provider.autoDispose<({Prayer endsWith, DateTime start, DateTime end})?>((
      ref,
    ) {
      final now = ref.watch(nowProvider);
      final today = ref.watch(todayProvider);
      final edges = [
        for (final day
            in ref.watch(prayerScheduleProvider)?.days(today.addDays(-1), 3) ??
                const <PrayerDay>[])
          for (final prayer in const [Prayer.fajr, Prayer.maghrib])
            (prayer: prayer, at: day[prayer]),
      ];
      final next = edges.indexWhere((edge) => edge.at.isAfter(now));
      if (next < 1 || edges[next - 1].prayer == edges[next].prayer) return null;
      return (
        endsWith: edges[next].prayer,
        start: edges[next - 1].at,
        end: edges[next].at,
      );
    });

/// How much of the day or the night is left, as a ring that fills until it
/// ends.
class DayPartCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final part = ref.watch(_dayPartProvider);
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    if (part == null || zone == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final now = ref.watch(nowProvider);
    final left = part.end.difference(now);
    final isDay = part.endsWith == Prayer.maghrib;
    final words = isDay ? l10n.dayEndsIn : l10n.nightEndsIn;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final quiet = text.bodyMedium?.copyWith(color: colors.onSurfaceVariant);
    final ends = format.prayer(part.endsWith);
    final at = format.time(part.end, zone);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Semantics(
          container: true,
          excludeSemantics: true,
          label: [
            words(format.timeLeft(left.startedMinutes)),
            ends,
            at,
          ].join(', '),
          child: Row(
            spacing: Space.md,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  WavyRing(
                    value:
                        now.difference(part.start).inSeconds /
                        part.end.difference(part.start).inSeconds,
                  ),
                  Icon(
                    isDay
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    color: colors.primary,
                    size: 22,
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // In every language the time is the end of the sentence.
                    Text(words('').trim(), style: quiet),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        format.shortCountdown(left),
                        style: titleStyle(text.titleLarge)
                            ?.copyWith(fontFeatures: tabularFigures),
                      ),
                    ),
                  ],
                ),
              ),
              // When that is, as in the rows below.
              if (!context.hasLargeText)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(ends, style: quiet),
                    Text(
                      at,
                      style: text.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: Space.xs),
            ],
          ),
        ),
      ),
    );
  }
}

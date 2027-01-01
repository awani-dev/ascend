import 'dart:async';

import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The forbidden time that is passing now, if any, and when voluntary prayers
/// are allowed again.
final forbiddenNowProvider =
    Provider.autoDispose<({ForbiddenWindow window, DateTime until})?>((ref) {
      final day = ref
          .watch(prayerScheduleProvider)
          ?.day(ref.watch(todayProvider))
          .valueOrNull;
      final now = ref.watch(nowProvider);
      final window = day?.forbiddenAt(now);
      return window == null
          ? null
          : (window: window, until: day!.forbiddenUntil(now)!);
    });

/// When the next forbidden time begins. Null where the sun does not allow to
/// tell.
final _nextForbiddenProvider = Provider.autoDispose<DateTime?>((ref) {
  final now = ref.watch(nowProvider);
  return ref
      .watch(prayerScheduleProvider)
      ?.days(ref.watch(todayProvider), 2)
      .expand((day) => day.forbidden)
      .where((window) => window.start.isAfter(now))
      .firstOrNull
      ?.start;
});

/// Whether voluntary prayers are allowed now, and until when. A tap explains
/// the forbidden times. The last line of the next prayer's card, and the only
/// place on home that speaks of them.
class ForbiddenTimesLine extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(forbiddenNowProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    const ink = Sky.foreground;
    String time(DateTime at) => format.time(at, schedule.place.zoneId);
    final next = ref.watch(_nextForbiddenProvider);
    final after = now?.window.time.after;
    return InkWell(
      onTap: () => unawaited(context.push('/forbidden-times')),
      child: Container(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        padding: const EdgeInsetsDirectional.only(
          start: Space.xl,
          end: Space.md,
        ),
        child: Row(
          spacing: Space.sm,
          children: [
            Icon(
              now == null ? Icons.check_circle_outlined : Icons.block_outlined,
              size: 20,
              color: ink,
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  now == null
                      ? next == null
                            ? l10n.forbiddenTimes
                            : l10n.voluntaryUntil(time(next))
                      : after == null
                      ? l10n.noVoluntaryUntil(time(now.until))
                      : l10n.noVoluntaryAfter(
                          format.prayer(after),
                          time(now.until),
                        ),
                  semanticsLabel: now == null || after == null
                      ? null
                      : [
                          if (after == Prayer.fajr)
                            l10n.afterFajrPrayer
                          else
                            l10n.afterAsrPrayer,
                          l10n.noVoluntaryUntil(time(now.until)),
                        ].join(', '),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ),
            const Icon(Icons.chevron_right_outlined, color: ink),
          ],
        ),
      ),
    );
  }
}

/// The times of [day] without voluntary prayers: the three of Muslim 831, and
/// the two that begin once Fajr and Asr are prayed.
class ForbiddenTimesCard extends ConsumerWidget {
  const new(this.day, {super.key});
  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final now = ref.watch(forbiddenNowProvider)?.window;
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    String time(DateTime at) => format.time(at, zone);
    final isArabic = context.languageCode == 'ar';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            for (final window in day.forbidden)
              _ForbiddenTimeRow(
                switch (window.time) {
                  ForbiddenTime.afterFajr => l10n.afterFajrPrayer,
                  ForbiddenTime.sunrise => l10n.sunrise,
                  ForbiddenTime.noon => l10n.sunHighest,
                  ForbiddenTime.afterAsr => l10n.afterAsrPrayer,
                  ForbiddenTime.sunset => l10n.sunset,
                },
                // Nobody knows when exactly the user has prayed.
                switch (window.time.after) {
                  Prayer.fajr => l10n.untilTime(time(day[Prayer.sunrise])),
                  Prayer.asr => l10n.untilTime(time(day[Prayer.maghrib])),
                  _ => '${time(window.start)} – ${time(window.end)}',
                },
                isNow: window == now,
              ),
            Text(l10n.forbiddenMinutesHint, style: theme.textTheme.bodySmall),
            HadithSource(
              source: isArabic
                  ? 'مسلم، برقم 831، والبخاري، برقم 586'
                  : 'Sahih Muslim 831, Sahih al-Bukhari 586',
              reference: const HadithReference.muslim(831),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForbiddenTimeRow extends StatelessWidget {
  const new(this.name, this.time, {this.isNow = false});

  final String name;
  final String time;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      color: isNow ? theme.colorScheme.primary : null,
      fontWeight: isNow ? FontWeight.w600 : null,
    );
    return MergeSemantics(
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(name, style: style),
            Text(time, style: style?.copyWith(fontFeatures: tabularFigures)),
          ],
        ),
      ),
    );
  }
}

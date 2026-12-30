import 'dart:async';

import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The forbidden time that is passing now, if any, and when voluntary prayers
/// are allowed again.
final _forbiddenNowProvider =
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

/// Says so while a forbidden time lasts, and when voluntary prayers are allowed
/// again. A tap explains which prayers are.
class ForbiddenTimeNotice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(_forbiddenNowProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (now == null || schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final colors = Theme.of(context).colorScheme;
    final until = format.time(now.until, schedule.place.zoneId);
    final after = now.window.time.after;
    void open() => unawaited(context.push('/forbidden-times'));
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: open,
      label: [
        if (after != null)
          if (after == Prayer.fajr)
            l10n.afterFajrPrayer
          else
            l10n.afterAsrPrayer,
        l10n.noVoluntaryUntil(until),
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.only(bottom: Space.sm),
        child: Card(
          color: colors.secondaryContainer,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Row(
                spacing: Space.md,
                children: [
                  Icon(
                    Icons.block_outlined,
                    size: 20,
                    color: colors.onSecondaryContainer,
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        after == null
                            ? l10n.noVoluntaryUntil(until)
                            : l10n.noVoluntaryAfter(
                                format.prayer(after),
                                until,
                              ),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: colors.onSecondaryContainer),
                      ),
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

/// The times of [day] without voluntary prayers: the three of Muslim 831, and
/// the two that begin once Fajr and Asr are prayed.
class ForbiddenTimesCard extends ConsumerWidget {
  const new(this.day, {this.leadsToRulings = true, super.key});
  final PrayerDay day;

  /// Not on the page of the rulings itself.
  final bool leadsToRulings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final now = ref.watch(_forbiddenNowProvider)?.window;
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
            if (leadsToRulings)
              Semantics(
                header: true,
                child: Text(
                  l10n.forbiddenTimes,
                  style: theme.textTheme.titleMedium,
                ),
              ),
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
            if (leadsToRulings)
              Text(l10n.forbiddenTimesHint, style: theme.textTheme.bodySmall),
            Text(l10n.forbiddenMinutesHint, style: theme.textTheme.bodySmall),
            HadithSource(
              source: isArabic
                  ? 'مسلم، برقم 831، والبخاري، برقم 586'
                  : 'Sahih Muslim 831, Sahih al-Bukhari 586',
              reference: const HadithReference.muslim(831),
            ),
            if (leadsToRulings)
              TextButton(
                onPressed: () => unawaited(context.push('/forbidden-times')),
                child: Text(l10n.whichPrayersAllowed),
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

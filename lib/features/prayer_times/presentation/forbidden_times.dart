import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The forbidden time that is passing now, if any.
final currentForbiddenTimeProvider = Provider.autoDispose<ForbiddenWindow?>((
  ref,
) {
  final day = ref
      .watch(prayerScheduleProvider)
      ?.day(ref.watch(todayProvider))
      .valueOrNull;
  if (day == null) return null;
  final now = ref.watch(nowProvider);
  return day.forbidden.where((time) => time.contains(now)).firstOrNull;
});

/// Says so while a forbidden time lasts, and when it ends.
class ForbiddenTimeNotice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(currentForbiddenTimeProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (time == null || schedule == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 16,
            children: [
              Icon(Icons.block_outlined, color: colors.onSecondaryContainer),
              Expanded(
                child: Text(
                  context.l10n.noVoluntaryUntil(
                    ref
                        .formatter(context)
                        .time(time.end, schedule.place.zoneId),
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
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
    final now = ref.watch(currentForbiddenTimeProvider);
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    String time(DateTime at) => format.time(at, zone);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.forbiddenTimes,
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final window in day.forbidden) ...[
              if (window.time == ForbiddenTime.sunrise)
                _ForbiddenTimeRow(
                  l10n.afterFajrPrayer,
                  l10n.untilTime(time(day[Prayer.sunrise])),
                ),
              if (window.time == ForbiddenTime.sunset)
                _ForbiddenTimeRow(
                  l10n.afterAsrPrayer,
                  l10n.untilTime(time(day[Prayer.maghrib])),
                ),
              _ForbiddenTimeRow(
                switch (window.time) {
                  ForbiddenTime.sunrise => l10n.sunrise,
                  ForbiddenTime.noon => l10n.sunHighest,
                  ForbiddenTime.sunset => l10n.sunset,
                },
                '${time(window.start)} – ${time(window.end)}',
                isNow: window == now,
              ),
            ],
            Text(
              [
                l10n.forbiddenTimesHint,
                format.digits(
                  isArabic
                      ? 'مسلم، برقم 831، والبخاري، برقم 586'
                      : 'Sahih Muslim 831, Sahih al-Bukhari 586',
                ),
              ].join('\n'),
              style: theme.textTheme.bodySmall,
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

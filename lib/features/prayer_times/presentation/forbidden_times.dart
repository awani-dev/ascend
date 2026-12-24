import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky_painter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The forbidden time that is passing now, if any.
final forbiddenNowProvider = Provider.autoDispose<ForbiddenWindow?>((ref) {
  final day = ref
      .watch(scheduleProvider)
      ?.day(ref.watch(todayProvider))
      .valueOrNull;
  if (day == null) return null;
  final now = ref.watch(nowProvider);
  return day.forbidden.where((time) => time.contains(now)).firstOrNull;
});

/// Says so while a forbidden time lasts, and when it ends.
class ForbiddenNow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(forbiddenNowProvider);
    final schedule = ref.watch(scheduleProvider);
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
class ForbiddenTimes extends ConsumerWidget {
  const new(this.day, {super.key});
  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final now = ref.watch(forbiddenNowProvider);
    final zone = ref.watch(scheduleProvider)!.place.zoneId;
    String time(DateTime at) => format.time(at, zone);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    Widget row(
      String name,
      String time, {
      bool isNow = false,
      bool isOnArc = false,
    }) {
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
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  if (isOnArc) const _Band(),
                  Flexible(child: Text(name, style: style)),
                ],
              ),
              Text(time, style: style?.copyWith(fontFeatures: tabularFigures)),
            ],
          ),
        ),
      );
    }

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
                row(
                  l10n.afterFajrPrayer,
                  l10n.untilTime(time(day[Prayer.sunrise])),
                ),
              if (window.time == ForbiddenTime.sunset)
                row(
                  l10n.afterAsrPrayer,
                  l10n.untilTime(time(day[Prayer.maghrib])),
                ),
              row(
                switch (window.time) {
                  ForbiddenTime.sunrise => l10n.sunrise,
                  ForbiddenTime.noon => l10n.sunHighest,
                  ForbiddenTime.sunset => l10n.sunset,
                },
                '${time(window.start)} – ${time(window.end)}',
                isNow: window == now,
                isOnArc: true,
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

/// The band that marks a forbidden time on the way of the sun.
class _Band extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 10,
    decoration: BoxDecoration(
      color: SkyPainter.forbiddenBand,
      border: Border.all(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Theme.of(context).colorScheme.outline,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(5),
    ),
  );
}

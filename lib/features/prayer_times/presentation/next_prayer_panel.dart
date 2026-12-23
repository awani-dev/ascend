import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/fasting/presentation/fasting_pill.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_arc.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer and its countdown in the sky as it is now, with the date
/// and the fast on the ground below. It reaches both edges of the screen.
class NextPrayerPanel extends ConsumerWidget {
  const new({required this.bar, required this.skyKey, super.key});

  /// The buttons at the top of the sky.
  final Widget bar;

  /// Marks the sky, so the page can tell when it has scrolled away.
  final GlobalKey skyKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(positionProvider);
    final schedule = ref.watch(scheduleProvider);
    final sky = ref.watch(skyProvider);
    if (position == null || schedule == null) {
      return ColoredBox(key: skyKey, color: sky.top, child: bar);
    }
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final now = ref.watch(nowProvider);
    final text = Theme.of(context).textTheme;
    final next = position.next;
    final remaining = next.at.difference(now);
    final zone = schedule.place.zoneId;
    final span = _span(schedule, ref.watch(todayProvider), now);

    // While the sun is dragged, the page shows that moment instead of now.
    final preview = ref.watch(skyPreviewProvider);
    final shown = preview == null
        ? next
        : const GetNextPrayer()(schedule, preview).valueOrNull?.current ?? next;
    final figure = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          preview == null
              ? format.countdown(remaining)
              : format.time(preview, zone),
          style: text.displayLarge?.copyWith(
            color: Sky.foreground,
            fontWeight: FontWeight.w300,
            fontFeatures: tabularFigures,
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          key: skyKey,
          decoration: BoxDecoration(gradient: sky.gradient),
          child: Column(
            children: [
              bar,
              Semantics(
                container: true,
                excludeSemantics: true,
                label: format.digits(
                  l10n.nextPrayerSpoken(
                    format.prayer(next.prayer),
                    format.spokenDuration(remaining),
                    format.time(next.at, zone),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                      child: FadeSwitcher(
                        child: _Title(
                          key: ValueKey(shown.at),
                          prayer: shown.prayer,
                          time: format.time(shown.at, zone),
                        ),
                      ),
                    ),
                    if (span == null)
                      Padding(padding: const EdgeInsets.all(24), child: figure)
                    else
                      SkyArc(
                        span: span,
                        now: now,
                        preview: preview,
                        onPreview: ref.read(skyPreviewProvider.notifier).show,
                        sky: sky,
                        moon: (
                          phase: ref
                              .watch(
                                moonOfDayProvider(ref.watch(todayProvider)),
                              )
                              .light
                              .cycle,
                          isSouthern: ref.watch(isSouthernProvider),
                        ),
                        child: figure,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (span != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: _Horizon(span: span),
          ),
        const ReadableWidth(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [MoonDate(), NotFastingChip()],
              ),
            ),
          ),
        ),
        // As wide as the cards below it.
        const ReadableWidth(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: FastingPill(),
          ),
        ),
      ],
    );
  }
}

/// The prayer's name, with its Arabic name for readers of other languages.
class _Title extends StatelessWidget {
  const new({required this.prayer, required this.time, super.key});

  final Prayer prayer;
  final String time;

  static String _name(AppLocalizations l10n, Prayer prayer) => switch (prayer) {
    Prayer.fajr => l10n.fajr,
    Prayer.sunrise => l10n.sunrise,
    Prayer.dhuhr => l10n.dhuhr,
    Prayer.asr => l10n.asr,
    Prayer.maghrib => l10n.maghrib,
    Prayer.isha => l10n.isha,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isArabic = context.readsArabic;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _name(context.l10n, prayer),
                  style: context
                      .titleFont(text.displayMedium)
                      ?.copyWith(color: Sky.foreground),
                ),
                if (!isArabic) ...[
                  const SizedBox(width: 12),
                  Text(
                    _name(lookupAppLocalizations(const Locale('ar')), prayer),
                    style: displayFont(text.headlineSmall)
                        ?.copyWith(color: Sky.foreground),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              time,
              style: text.headlineSmall?.copyWith(
                color: Sky.foreground,
                fontFeatures: tabularFigures,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The day or night around [now], or null where it cannot be calculated.
SkySpan? _span(PrayerSchedule schedule, CivilDate today, DateTime now) {
  final day = schedule.day(today).valueOrNull;
  if (day == null) return null;
  final sunrise = day[Prayer.sunrise];
  final sunset = day[Prayer.maghrib];
  if (!now.isBefore(sunrise) && now.isBefore(sunset)) {
    return (
      start: sunrise,
      end: sunset,
      isDay: true,
      marks: [day[Prayer.dhuhr], day[Prayer.asr]],
    );
  }
  final beforeDawn = now.isBefore(sunrise);
  final evening = beforeDawn
      ? schedule.day(today.addDays(-1)).valueOrNull
      : day;
  final morning = beforeDawn ? day : schedule.day(today.addDays(1)).valueOrNull;
  if (evening == null || morning == null) return null;
  return (
    start: evening[Prayer.maghrib],
    end: morning[Prayer.sunrise],
    isDay: false,
    marks: [evening[Prayer.isha], morning[Prayer.fajr]],
  );
}

/// Where the arc starts and ends, with the times.
class _Horizon extends ConsumerWidget {
  const new({required this.span});
  final SkySpan span;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final zone = ref.watch(scheduleProvider)!.place.zoneId;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final (first, last) = span.isDay
        ? (l10n.sunrise, l10n.maghrib)
        : (l10n.maghrib, l10n.sunrise);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text('$first\n${format.time(span.start, zone)}', style: style),
        ),
        Expanded(
          child: Text(
            '$last\n${format.time(span.end, zone)}',
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }
}

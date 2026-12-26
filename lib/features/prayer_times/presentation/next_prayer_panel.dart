import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_stage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer and its countdown in the sky as it is now. It reaches both
/// edges of the screen.
class NextPrayerPanel extends ConsumerWidget {
  const new({required this.bar, required this.skyKey, super.key});

  /// The buttons at the top of the sky.
  final Widget bar;

  /// Marks the sky, so the page can tell when it has scrolled away.
  final GlobalKey skyKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(prayerPositionProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (position == null || schedule == null) {
      return ColoredBox(key: skyKey, color: Sky.night.top, child: bar);
    }
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final now = ref.watch(nowProvider);
    final text = Theme.of(context).textTheme;
    final next = position.next;
    final remaining = next.at.difference(now);
    final zone = schedule.place.zoneId;

    // While the sun is dragged, the page shows that moment instead of now.
    final preview = ref.watch(skyPreviewProvider);
    final shown = preview == null
        ? next
        : const PrayerPositionFinder()
                  .find(schedule, preview)
                  .valueOrNull
                  ?.current ??
              next;
    // Says why the sun is black when it is dragged to a forbidden time.
    final forbidden = preview == null
        ? null
        : schedule
              .day(schedule.dateAt(preview))
              .valueOrNull
              ?.forbidden
              .where((time) => time.contains(preview))
              .firstOrNull;
    final figure = Center(
      child: Flex(
        // A low window is wide: side by side, the number keeps its size.
        direction: isLowWindow(context) ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        spacing: isLowWindow(context) ? 12 : 0,
        children: [
          Flexible(
            child: ConstrainedBox(
              // Leaves the sun its room beside the last digit.
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.54,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  preview == null
                      ? format.untilNext(remaining)
                      : format.time(preview, zone),
                  textScaler: SkyPath.numberScaler(context),
                  style: text.displayLarge?.copyWith(
                    color: Sky.foreground,
                    fontFeatures: tabularFigures,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
          // Says what the number counts to, or whose time a dragged sun shows.
          // Apart from it, so that a wide number does not make these words
          // smaller.
          Flexible(
            flex: isLowWindow(context) ? 1 : 0,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                forbidden != null
                    ? l10n.noVoluntaryUntil(format.time(forbidden.end, zone))
                    : preview != null
                    ? format.prayer(shown.prayer)
                    : l10n.untilNext(format.prayer(next.prayer)),
                style: text.bodyLarge?.copyWith(color: Sky.foreground),
              ),
            ),
          ),
        ],
      ),
    );

    return SkyStage(
      key: skyKey,
      span: _span(schedule, ref.watch(todayProvider), now, format.prayer),
      now: now,
      preview: preview,
      onPreview: (at) => ref.read(skyPreviewProvider.notifier).moment = at,
      skyAt: (at) => Sky.at(schedule, at),
      spoken: format.digits(
        l10n.nextPrayerSpoken(
          format.prayer(next.prayer),
          format.spokenDuration(remaining),
          format.time(next.at, zone),
        ),
      ),
      bar: bar,
      figure: figure,
    );
  }
}

/// The day or night around [now], or null where it cannot be calculated.
SkySpan? _span(
  PrayerSchedule schedule,
  CivilDate today,
  DateTime now,
  String Function(Prayer) name,
) {
  ({DateTime at, String name}) mark(PrayerDay day, Prayer prayer) =>
      (at: day[prayer], name: name(prayer));
  final day = schedule.day(today).valueOrNull;
  if (day == null) return null;
  final sunrise = day[Prayer.sunrise];
  final sunset = day[Prayer.maghrib];
  if (!now.isBefore(sunrise) && now.isBefore(sunset)) {
    return (
      start: sunrise,
      end: sunset,
      isDay: true,
      marks: [mark(day, Prayer.dhuhr), mark(day, Prayer.asr)],
      forbidden: [
        for (final time in day.forbidden) (start: time.start, end: time.end),
      ],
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
    marks: [
      mark(evening, Prayer.maghrib),
      mark(evening, Prayer.isha),
      mark(morning, Prayer.fajr),
      mark(morning, Prayer.sunrise),
    ],
    // They all fall into the day.
    forbidden: const [],
  );
}

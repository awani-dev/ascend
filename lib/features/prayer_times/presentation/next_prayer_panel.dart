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
    // Says so when the sun is dragged to a forbidden time. The hours after Fajr
    // and Asr keep the name of the prayer.
    final window = preview == null
        ? null
        : schedule
              .day(schedule.dateAt(preview))
              .valueOrNull
              ?.forbiddenAt(preview);
    final forbidden = window?.time.after == null ? window : null;
    final figure = Center(
      child: Flex(
        // A low window is wide: side by side, the number keeps its size.
        direction: isLowWindow(context) ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        spacing: isLowWindow(context) ? 12 : 0,
        children: [
          Flexible(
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

/// The day around [now], or null where it cannot be calculated.
SkySpan? _span(
  PrayerSchedule schedule,
  CivilDate today,
  DateTime now,
  String Function(Prayer) name,
) {
  const half = Duration(hours: 12);
  // It begins in the middle of the night, which may be before or after 0:00.
  for (final date in [today, today.addDays(-1), today.addDays(1)]) {
    final day = schedule.day(date).valueOrNull;
    if (day == null) continue;
    final sunrise = day[Prayer.sunrise];
    final sunset = day[Prayer.maghrib];
    final noon = sunrise.add(sunset.difference(sunrise) ~/ 2);
    final (start, end) = (noon.subtract(half), noon.add(half));
    if (now.isBefore(start) || now.isAfter(end)) continue;
    return (
      start: start,
      end: end,
      sunrise: sunrise,
      sunset: sunset,
      marks: [
        for (final prayer in Prayer.values)
          if (prayer != Prayer.sunrise) (at: day[prayer], name: name(prayer)),
      ],
    );
  }
  return null;
}

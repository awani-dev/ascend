import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/moon/presentation/moon_providers.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/notifications/presentation/preview_frame.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/presentation/app_symbol.dart';
import 'package:ascend/features/settings/presentation/settings_providers.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the countdown notification looks like with the current settings.
class CountdownPreview extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final position = ref.watch(prayerPositionProvider);
    final next = watchUpcoming(ref, format);
    if (next == null || position == null) return const SizedBox.shrink();
    final shown = ref.watch(
      settingsProvider.select((s) => s.notifications.persistent),
    );
    final schedule = ref.watch(prayerScheduleProvider);
    final day = schedule?.day(position.next.day).valueOrNull;
    final prayer = position.next.prayer;
    final isFasting =
        shown.showFasting &&
        ref.watch(fastingStatusProvider) == FastingStatus.fasting;
    final endsFast = isFasting && prayer == Prayer.maghrib;
    final maghrib = !isFasting || endsFast ? null : day?[Prayer.maghrib];
    final separator = endsFast ? ' ' : ' · ';
    final name = '${next.name}$separator${next.time}';
    return _Notification(
      time: shown.showCountdown || endsFast ? next.countdown : null,
      title: endsFast ? '${format.l10n.iftar} · $name' : name,
      body: surfaceDetails(
        ref,
        format,
        hijri: shown.showHijri,
        place: shown.showPlace,
      ).join(' · '),
      hasMoon: shown.showMoon && shown.showHijri,
      below: [
        if (maghrib != null)
          _FastRow(
            text:
                '${format.l10n.iftar} · '
                '${format.time(maghrib, schedule!.place.zoneId)}',
            time: format.countdown(maghrib.difference(ref.watch(nowProvider))),
          ),
        if (shown.expanded) _DayTimes(showSunrise: shown.showSunrise),
      ],
    );
  }
}

/// What a reminder before the next prayer looks like.
class ReminderPreview extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final position = ref.watch(prayerPositionProvider);
    final next = watchUpcoming(ref, format);
    if (next == null || position == null) return const SizedBox.shrink();
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final look = notifications.look;
    final early = Minutes(notifications.defaults.before.firstOrNull ?? 15);
    return _Notification(
      time: look.countdown ? format.countdown(early.duration) : null,
      title: format.l10n.beforeTime(format.timeLeft(early.value), next.name),
      body: [
        next.time,
        ...surfaceDetails(
          ref,
          format,
          hijri: look.showHijri,
          place: look.showPlace,
        ),
      ].join(' · '),
    );
  }
}

/// The accent of notifications on the current theme.
Color _accent(BuildContext context, WidgetRef ref) {
  final theme = Theme.of(context);
  return notificationAccent(
    ref.watch(settingsProvider.select((s) => s.notifications.color)),
    theme.brightness,
    theme.colorScheme.primary,
  );
}

/// The card that every notification uses, as `ascend_card.xml` draws it.
class _Notification extends ConsumerWidget {
  const new({
    required this.title,
    required this.body,
    this.time,
    this.hasMoon = false,
    this.below = const [],
  });

  final String? time;
  final String title;
  final String body;
  final bool hasMoon;

  /// What it shows when expanded.
  final List<Widget> below;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return PreviewFrame(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SmallIcon(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PreviewEnds(
                    start: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface,
                      ),
                    ),
                    end: switch (time) {
                      final time? => Text(
                        time,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: _accent(context, ref),
                          fontFeatures: tabularFigures,
                        ),
                      ),
                      null => null,
                    },
                  ),
                  if (body.isNotEmpty)
                    Row(
                      children: [
                        if (hasMoon) ...[
                          _Moon(size: 14, rim: colors.onSurfaceVariant),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  for (final child in below) ...[
                    const SizedBox(height: 10),
                    child,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chosen icon on its colour, as the system frames it.
class _SmallIcon extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final (background, foreground) = switch (notifications.color) {
      NotificationColor.amber => (const Color(0xFFB86A00), Colors.white),
      NotificationColor.accent => (colors.primary, colors.onPrimary),
      NotificationColor.neutral => (colors.onSurfaceVariant, colors.surface),
    };
    final next = ref.watch(prayerPositionProvider)?.next.prayer;
    return CircleAvatar(
      radius: 16,
      backgroundColor: background,
      child: IconTheme(
        data: IconThemeData(size: 18, color: foreground),
        child: switch (notifications.icon) {
          NotificationIcon.moon => const _Moon(size: 18),
          NotificationIcon.prayer when next != null => DayMoment.ofPrayer(
            next,
          ).icon,
          _ => Builder(
            builder: (context) => AppSymbol.small(
              context,
              ref.watch(appIconProvider).value?.shape ??
                  AppIconShape.values.first,
            ),
          ),
        },
      ),
    );
  }
}

/// Tonight's moon.
class _Moon extends ConsumerWidget {
  const new({required this.size, this.rim});
  final double size;
  final Color? rim;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MoonDisc(
    cycle: ref.watch(moonOfDayProvider(ref.watch(todayProvider))).light.cycle,
    size: size,
    isSouthern: ref.watch(isSouthernProvider),
    shade: (rim ?? Colors.white).withValues(alpha: 0.3),
    rim: rim,
  );
}

/// The time left until iftar.
class _FastRow extends ConsumerWidget {
  const new({required this.text, required this.time});
  final String text;
  final String time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = _accent(context, ref);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconTheme(
            data: IconThemeData(size: 18, color: accent),
            child: DayMoment.maghrib.icon,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PreviewEnds(
              start: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              end: Text(
                time,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: accent,
                  fontFeatures: tabularFigures,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The day's prayers, with the next one marked.
class _DayTimes extends ConsumerWidget {
  const new({required this.showSunrise});
  final bool showSunrise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = ref.watch(prayerPositionProvider)?.next;
    final schedule = ref.watch(prayerScheduleProvider);
    final day = next == null ? null : schedule?.day(next.day).valueOrNull;
    if (next == null || day == null) return const SizedBox.shrink();
    final accent = _accent(context, ref);
    final prayers = [
      for (final prayer in Prayer.values)
        if (prayer != Prayer.sunrise || showSunrise) prayer,
    ];
    // The same limits as in the notification itself.
    String name(Prayer prayer) =>
        format.prayer(prayer, weekday: next.day.weekday);
    final letters = prayers.fold(0, (sum, p) => sum + name(p).length);
    final sideBySide =
        letters <= 34 && MediaQuery.textScalerOf(context).scale(1) <= 1.2;
    final items = [
      for (final prayer in prayers)
        _DayItem(
          prayer: prayer,
          name: name(prayer),
          time: format.time(day[prayer], schedule!.place.zoneId),
          isNext: prayer == next.prayer,
          accent: accent,
          sideBySide: sideBySide,
        ),
    ];
    return sideBySide
        // The app's letters can be wider than those of the notification.
        ? LayoutBuilder(
            builder: (context, constraints) => FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                // Longer names get wider columns.
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
                  children: [TableRow(children: items)],
                ),
              ),
            ),
          )
        : Column(children: items);
  }
}

class _DayItem extends StatelessWidget {
  const new({
    required this.prayer,
    required this.name,
    required this.time,
    required this.isNext,
    required this.accent,
    required this.sideBySide,
  });

  final Prayer prayer;
  final String name;
  final String time;
  final bool isNext;
  final Color accent;
  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    final color = isNext
        ? accent
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final style = TextStyle(
      fontSize: sideBySide ? 12 : 14,
      color: color,
      fontFeatures: tabularFigures,
    );
    final icon = IconTheme(
      data: IconThemeData(size: sideBySide ? 18 : 16, color: color),
      child: DayMoment.ofPrayer(prayer).icon,
    );
    final nameText = Text(name, maxLines: 1, style: style);
    final timeText = Text(
      sideBySide ? clockOf(time) : time,
      maxLines: 1,
      style: style,
    );
    return Container(
      padding: sideBySide
          ? const EdgeInsets.symmetric(vertical: 8, horizontal: 2)
          : const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
      decoration: BoxDecoration(
        color: isNext ? accent.withValues(alpha: 0.16) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: sideBySide
          ? Column(
              children: [icon, const SizedBox(height: 4), nameText, timeText],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: 8),
                Expanded(
                  child: PreviewEnds(start: nameText, end: timeText),
                ),
              ],
            ),
    );
  }
}

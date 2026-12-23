import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_pill.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/surfaces.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A text size for the widget.
class SurfaceSizeTile extends ConsumerWidget {
  const new({
    required this.label,
    required this.value,
    required this.defaultValue,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final int defaultValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliderTile(
    label: label,
    value: value.toDouble(),
    format: (v) => ref.formatter(context).digits(v.round()),
    min: SurfaceText.min.toDouble(),
    max: SurfaceText.max.toDouble(),
    defaultValue: defaultValue.toDouble(),
    onChanged: (v) => onChanged(v.round()),
  );
}

/// The next prayer as the previews show it.
typedef _Next = ({String name, String time, String countdown});

_Next? _next(WidgetRef ref, Formatter format) {
  final next = ref.watch(positionProvider)?.next;
  final place = ref.watch(settingsProvider.select((s) => s.place));
  if (next == null || place == null) return null;
  return (
    name: '${format.l10n.nextLabel} ${format.prayer(next.prayer)}',
    time: format.time(next.at, place.zoneId),
    countdown: format.countdown(next.at.difference(ref.watch(nowProvider))),
  );
}

/// What the countdown notification looks like with the current settings.
class CountdownPreview extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final position = ref.watch(positionProvider);
    final next = _next(ref, format);
    if (next == null || position == null) return const SizedBox.shrink();
    final shown = ref.watch(
      settingsProvider.select((s) => s.notifications.persistent),
    );
    final schedule = ref.watch(scheduleProvider);
    final day = schedule?.day(position.next.day).valueOrNull;
    final prayer = position.next.prayer;
    final fasts =
        shown.showFasting &&
        ref.watch(fastingStatusProvider) == FastingStatus.fasting;
    final endsFast = fasts && prayer == Prayer.maghrib;
    final maghrib = !fasts || endsFast ? null : day?[Prayer.maghrib];
    final separator = endsFast ? ' ' : ' · ';
    final name = '${format.prayer(prayer)}$separator${next.time}';
    return _Notification(
      time: shown.showCountdown || endsFast ? next.countdown : null,
      title: endsFast ? '${format.l10n.iftar} · $name' : name,
      body: _details(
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
        if (shown.expanded) _Day(showSunrise: shown.showSunrise),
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
    final position = ref.watch(positionProvider);
    final next = _next(ref, format);
    if (next == null || position == null) return const SizedBox.shrink();
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final look = notifications.look;
    final early = Minutes(notifications.defaults.before.firstOrNull ?? 15);
    return _Notification(
      time: look.countdown ? format.countdown(early.duration) : null,
      title: format.l10n.beforeTime(
        format.timeLeft(early.value),
        format.prayer(position.next.prayer),
      ),
      body: [
        next.time,
        ..._details(ref, format, hijri: look.showHijri, place: look.showPlace),
      ].join(' · '),
    );
  }
}

List<String> _details(
  WidgetRef ref,
  Formatter format, {
  required bool hijri,
  required bool place,
}) {
  final settings = ref.watch(settingsProvider);
  final today = ref.watch(hijriTodayProvider);
  return [
    if (hijri && today != null) format.hijri(today),
    if (place) ?settings.place?.nameFor(settings.display.language.code),
  ];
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
    return _Frame(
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
                  _Ends(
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
    final next = ref.watch(positionProvider)?.next.prayer;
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
          _ => const DrawnIcon(Glyph.arch),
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
            child: _Ends(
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
class _Day extends ConsumerWidget {
  const new({required this.showSunrise});
  final bool showSunrise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = ref.watch(positionProvider)?.next;
    final schedule = ref.watch(scheduleProvider);
    final day = next == null ? null : schedule?.day(next.day).valueOrNull;
    if (next == null || day == null) return const SizedBox.shrink();
    final accent = _accent(context, ref);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final prayers = [
      for (final prayer in Prayer.values)
        if (prayer != Prayer.sunrise || showSunrise) prayer,
    ];
    // The same limits as in the notification itself.
    final letters = prayers.fold(0, (sum, p) => sum + format.prayer(p).length);
    final sideBySide =
        letters <= 34 && MediaQuery.textScalerOf(context).scale(1) <= 1.2;
    Widget item(Prayer prayer) {
      final isNext = prayer == next.prayer;
      final color = isNext ? accent : muted;
      final style = TextStyle(
        fontSize: sideBySide ? 12 : 14,
        color: color,
        fontFeatures: tabularFigures,
      );
      final icon = IconTheme(
        data: IconThemeData(size: sideBySide ? 18 : 16, color: color),
        child: DayMoment.ofPrayer(prayer).icon,
      );
      final name = Text(format.prayer(prayer), maxLines: 1, style: style);
      final time = Text(
        format.time(day[prayer], schedule!.place.zoneId),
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
            ? Column(children: [icon, const SizedBox(height: 4), name, time])
            : Row(
                children: [
                  icon,
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Ends(start: name, end: time),
                  ),
                ],
              ),
      );
    }

    return sideBySide
        // Longer names get wider columns.
        ? Table(
            defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
            children: [
              TableRow(children: [for (final prayer in prayers) item(prayer)]),
            ],
          )
        : Column(children: [for (final prayer in prayers) item(prayer)]);
  }
}

/// What the home screen widget looks like with the current settings.
class WidgetPreview extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = _next(ref, format);
    if (next == null) return const SizedBox.shrink();
    final settings = ref.watch(settingsProvider);
    final widget = settings.widget;
    final hijri = ref.watch(hijriTodayProvider);
    final appearance = settings.appearance;
    final palette = SurfacePalette.of(
      widget.theme,
      appearance,
      wallpaper: appearance.dynamicColor
          ? Theme.of(context).colorScheme.primary
          : null,
    );
    final size = widget.textSize.toDouble();
    TextStyle style(double size, Color color, [FontWeight? weight]) =>
        TextStyle(
          fontSize: size,
          color: color,
          fontWeight: weight,
          fontFeatures: tabularFigures,
        );
    return _Frame(
      // A plain wallpaper, so the opacity can be judged.
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D8FB3), Color(0xFFC99A7C)],
          ),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.background.withValues(alpha: widget.opacity / 100),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                next.name,
                style: style(size, palette.text, FontWeight.w700),
              ),
              _Ends(
                start: Text(next.time, style: style(size + 10, palette.accent)),
                end: widget.showCountdown
                    ? Text(next.countdown, style: style(size, palette.text))
                    : null,
              ),
              if (widget.showHijri && hijri != null)
                Text(
                  format.hijri(hijri),
                  style: style(size - 3, palette.muted),
                ),
              if (widget.showPlace)
                Text(
                  settings.place!.nameFor(settings.display.language.code),
                  style: style(size - 3, palette.muted),
                ),
              if (widget.showPrayers) ...[
                const SizedBox(height: 8),
                _Prayers(palette: palette, size: size),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Prayers extends ConsumerWidget {
  const new({required this.palette, required this.size});
  final SurfacePalette palette;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = ref.watch(positionProvider)?.next;
    final schedule = ref.watch(scheduleProvider);
    if (next == null || schedule == null) return const SizedBox.shrink();
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    return Row(
      children: [
        for (final prayer in Prayer.obligatory)
          Expanded(
            child: Column(
              children: [
                Text(
                  format.prayer(prayer),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: size - 5,
                    color: prayer == next.prayer
                        ? palette.accent
                        : palette.muted,
                  ),
                ),
                Text(
                  format.time(day[prayer], schedule.place.zoneId),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: size - 3,
                    color: prayer == next.prayer
                        ? palette.accent
                        : palette.text,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Marks its child as a picture of something outside the app.
class _Frame extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Semantics(
      container: true,
      label: context.l10n.preview,
      child: ExcludeSemantics(child: child),
    ),
  );
}

class _Ends extends StatelessWidget {
  const new({required this.start, this.end});
  final Widget start;
  final Widget? end;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      children: [
        Expanded(
          child: DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: start,
          ),
        ),
        if (end case final end?) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.55),
            child: FittedBox(fit: BoxFit.scaleDown, child: end),
          ),
        ],
      ],
    ),
  );
}

/// Settings of the Android home screen widget.
class WidgetSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final widget = ref.watch(settingsProvider.select((s) => s.widget));
    void set(WidgetSettings value) =>
        ref.change((s) => s.copyWith(widget: value));
    return SettingsColumn(
      children: [
        const WidgetPreview(),
        FilledButton.tonalIcon(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final added = await ref.read(servicesProvider).device.addWidget();
            if (added) return;
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.addWidgetFailed)),
            );
          },
          icon: const Icon(Icons.add_to_home_screen_outlined),
          label: Text(l10n.addWidget),
        ),
        SettingsHeading(l10n.appearance),
        ChoiceTile<WidgetTheme>(
          label: l10n.background,
          value: widget.theme,
          options: {
            WidgetTheme.dark: l10n.themeDark,
            WidgetTheme.light: l10n.themeLight,
            WidgetTheme.accent: l10n.accentColor,
          },
          onChanged: (v) => set(widget.copyWith(theme: v)),
        ),
        SliderTile(
          label: l10n.opacity,
          value: widget.opacity.toDouble(),
          format: (v) => format.percent(v / 100),
          min: 0,
          max: 100,
          defaultValue: WidgetSettings.defaultOpacity.toDouble(),
          onChanged: (v) => set(widget.copyWith(opacity: v.round())),
        ),
        SurfaceSizeTile(
          label: l10n.textSize,
          value: widget.textSize,
          defaultValue: WidgetSettings.defaultTextSize,
          onChanged: (v) => set(widget.copyWith(textSize: v)),
        ),
        SettingsHeading(l10n.shownDetails),
        SettingSwitch(
          title: l10n.showCountdown,
          value: widget.showCountdown,
          onChanged: (v) => set(widget.copyWith(showCountdown: v)),
        ),
        SettingSwitch(
          title: l10n.showHijriDate,
          value: widget.showHijri,
          onChanged: (v) => set(widget.copyWith(showHijri: v)),
        ),
        SettingSwitch(
          title: l10n.showCity,
          value: widget.showPlace,
          onChanged: (v) => set(widget.copyWith(showPlace: v)),
        ),
        SettingSwitch(
          title: l10n.showPrayerList,
          subtitle: l10n.showPrayerListHint,
          value: widget.showPrayers,
          onChanged: (v) => set(widget.copyWith(showPrayers: v)),
        ),
      ],
    );
  }
}

import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time_text.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/presentation/preview_frame.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What a home screen widget looks like with the current settings, at the size
/// it first has. `WidgetViews.kt` draws the real ones.
class HomeWidgetPreview extends ConsumerWidget {
  const new({required this.kind, super.key});
  final HomeWidget kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final palette = SurfacePalette.of(
      settings.widget.theme,
      appearance,
      phone: MediaQuery.platformBrightnessOf(context),
      wallpaper: appearance.dynamicColor
          ? Theme.of(context).colorScheme.primary
          : null,
    );
    return PreviewFrame(
      // A plain wallpaper, so the opacity can be judged.
      child: Container(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D8FB3), Color(0xFFC99A7C)],
          ),
        ),
        child: EaseSize(
          alignment: Alignment.center,
          duration: Motion.short,
          child: Container(
            width: kind == HomeWidget.next ? 172 : double.infinity,
            constraints: const BoxConstraints(minHeight: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: palette.background.withValues(
                alpha: settings.widget.opacity / 100,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: switch (kind) {
              HomeWidget.next => _Next(palette),
              HomeWidget.day => _DayWidget(palette),
            },
          ),
        ),
      ),
    );
  }
}

TextStyle _style(double size, Color color, {bool isBold = false}) => TextStyle(
  fontSize: size,
  height: 1.2,
  color: color,
  fontWeight: isBold ? FontWeight.w700 : null,
  fontFeatures: tabularFigures,
);

/// What the widgets call the next prayer: during a fast, Maghrib is iftar.
({String title, DateTime? iftarAt}) _title(
  WidgetRef ref,
  BuildContext context,
) {
  final format = ref.formatter(context);
  final next = ref.watch(prayerPositionProvider)!.next;
  final isFasting = ref.watch(fastingStatusProvider) == FastingStatus.fasting;
  final name = format.prayer(next.prayer, weekday: next.day.weekday);
  if (!isFasting) return (title: name, iftarAt: null);
  if (next.prayer == Prayer.maghrib) {
    return (title: '${format.l10n.iftar} · $name', iftarAt: null);
  }
  final day = ref.watch(prayerScheduleProvider)?.day(next.day).valueOrNull;
  return (title: name, iftarAt: day?[Prayer.maghrib]);
}

class _Next extends ConsumerWidget {
  const new(this.palette);
  final SurfacePalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = watchUpcoming(ref, format);
    final position = ref.watch(prayerPositionProvider);
    if (next == null || position == null) return _Empty(palette);
    final widget = ref.watch(settingsProvider.select((s) => s.widget));
    final size = widget.textSize.toDouble();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTheme(
            data: IconThemeData(size: 28, color: palette.accent),
            child: DayMoment.ofPrayer(position.next.prayer).icon,
          ),
          const SizedBox(height: 6),
          Text(
            _title(ref, context).title,
            style: _style(size, palette.text, isBold: true),
          ),
          Text(next.time, style: _style(size + 12, palette.text)),
          if (widget.showCountdown)
            Text(
              next.countdown,
              style: _style(size + 1, palette.accent, isBold: true),
            ),
          const SizedBox(height: 4),
          for (final detail in surfaceDetails(
            ref,
            format,
            hijri: widget.showHijri,
            place: widget.showPlace,
          ))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(detail, style: _style(size - 3, palette.muted)),
            ),
        ],
      ),
    );
  }
}

class _DayWidget extends ConsumerWidget {
  const new(this.palette);
  final SurfacePalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = watchUpcoming(ref, format);
    final position = ref.watch(prayerPositionProvider);
    if (next == null || position == null) return _Empty(palette);
    final widget = ref.watch(settingsProvider.select((s) => s.widget));
    final size = widget.textSize.toDouble();
    final (:title, :iftarAt) = _title(ref, context);
    final details = surfaceDetails(
      ref,
      format,
      hijri: widget.showHijri,
      place: widget.showPlace,
    ).join(' · ');
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PreviewEnds(
          start: Text(
            '$title · ${next.time}',
            style: _style(size + 1, palette.text, isBold: true),
          ),
          end: widget.showCountdown
              ? Text(
                  next.countdown,
                  style: _style(size + 6, palette.accent, isBold: true),
                )
              : null,
        ),
        if (details.isNotEmpty)
          Text(details, style: _style(size - 3, palette.muted)),
        const SizedBox(height: 8),
        _Prayers(palette: palette, size: size),
        if (iftarAt != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                IconTheme(
                  data: IconThemeData(size: 20, color: palette.accent),
                  child: DayMoment.maghrib.icon,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PreviewEnds(
                    start: Text(
                      '${format.l10n.iftar} · '
                      '${format.time(iftarAt, zone)}',
                      style: _style(size, palette.text),
                    ),
                    end: Text(
                      format.countdown(
                        iftarAt.difference(ref.watch(nowProvider)),
                      ),
                      style: _style(size, palette.accent, isBold: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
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
    final next = ref.watch(prayerPositionProvider)!.next;
    final schedule = ref.watch(prayerScheduleProvider)!;
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    final prayers = [
      for (final prayer in Prayer.obligatory)
        (
          prayer: prayer,
          name: format.prayer(prayer, weekday: day.date.weekday),
          time: format.time(day[prayer], schedule.place.zoneId),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // As on the home screen: a list, once a name would be cut off.
        double widthOf(TextSpan text) {
          final painter = TextPainter(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [text],
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final widest = prayers.fold<double>(
          0,
          (most, p) => math.max(
            most,
            math.max(
              widthOf(
                TextSpan(text: p.name, style: _style(size - 4, palette.text)),
              ),
              widthOf(timeBesideOthers(p.time, _style(size - 2, palette.text))),
            ),
          ),
        );
        final isStrip = (widest + 4) * prayers.length <= constraints.maxWidth;
        final cells = [
          for (final p in prayers)
            _Cell(
              prayer: p.prayer,
              name: p.name,
              time: p.time,
              isNext: p.prayer == next.prayer,
              isStrip: isStrip,
              palette: palette,
              size: size,
            ),
        ];
        return isStrip
            ? Row(children: [for (final cell in cells) Expanded(child: cell)])
            : Column(children: cells);
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const new({
    required this.prayer,
    required this.name,
    required this.time,
    required this.isNext,
    required this.isStrip,
    required this.palette,
    required this.size,
  });

  final Prayer prayer;
  final String name;
  final String time;
  final bool isNext;

  /// Side by side with the others, instead of a row of its own.
  final bool isStrip;
  final SurfacePalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme(
      data: IconThemeData(
        size: 20,
        color: isNext ? palette.accent : palette.muted,
      ),
      child: DayMoment.ofPrayer(prayer).icon,
    );
    return Container(
      padding: isStrip
          ? const EdgeInsets.symmetric(vertical: 8)
          : const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: BoxDecoration(
        color: isNext ? palette.accent.withValues(alpha: 0.16) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: isStrip
          ? Column(
              children: [
                icon,
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 1,
                  style: _style(
                    size - 4,
                    isNext ? palette.accent : palette.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  timeBesideOthers(
                    time,
                    _style(size - 2, isNext ? palette.accent : palette.text),
                  ),
                  maxLines: 1,
                ),
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: 12),
                Expanded(
                  child: PreviewEnds(
                    start: Text(
                      name,
                      style: _style(
                        size,
                        isNext ? palette.accent : palette.text,
                      ),
                    ),
                    end: Text(
                      time,
                      style: _style(
                        size,
                        isNext ? palette.accent : palette.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Before a city is chosen.
class _Empty extends StatelessWidget {
  const new(this.palette);
  final SurfacePalette palette;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.l10n.chooseCity,
        style: _style(16, palette.text, isBold: true),
      ),
      const SizedBox(height: 2),
      Text(context.l10n.tapToOpen, style: _style(13, palette.muted)),
    ],
  );
}

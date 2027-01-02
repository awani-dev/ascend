import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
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
    final look = (
      palette: palette,
      opacity: settings.widget.opacity / 100,
      size: settings.widget.textSize.toDouble(),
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
          child: switch ((kind, settings.widget.styleOf(kind))) {
            (HomeWidget.next, HomeWidgetStyle.tiles) => SizedBox(
              width: 172,
              child: _NextTiles(look),
            ),
            (HomeWidget.next, HomeWidgetStyle.shape) => _NextShape(
              look,
              width: 184,
              opacity: look.opacity,
            ),
            (HomeWidget.day, HomeWidgetStyle.tiles) => _DayTiles(look),
            (HomeWidget.day, HomeWidgetStyle.shape) => _DayShape(look),
          },
        ),
      ),
    );
  }
}

typedef _Look = ({SurfacePalette palette, double opacity, double size});

const _outer = Radius.circular(24);

/// Where two tiles meet.
const _joint = Radius.circular(6);
const _gap = 2.0;

/// A part of a widget on a ground of its own.
class _Tile extends StatelessWidget {
  const new({
    required this.color,
    required this.child,
    this.corners = const BorderRadius.all(_outer),
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });

  final Color? color;
  final BorderRadius corners;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    alignment: AlignmentDirectional.centerStart,
    decoration: BoxDecoration(color: color, borderRadius: corners),
    child: child,
  );
}

/// A line that gets smaller instead of being cut off.
class _Fitted extends StatelessWidget {
  const new(this.text, this.style);
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, style: style),
  );
}

/// The next prayer's icon in the shape that marks it in the app.
class _Badge extends StatelessWidget {
  const new(this.prayer, this.palette);
  final Prayer prayer;
  final SurfacePalette palette;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: ShapeDecoration(
      color: palette.accent,
      shape: MaterialShapeBorder(shape: MaterialShapes.cookie9Sided),
    ),
    child: IconTheme(
      data: IconThemeData(size: 22, color: palette.onAccent),
      child: DayMoment.ofPrayer(prayer).icon,
    ),
  );
}

TextStyle _style(double size, Color color, {bool isBold = false}) => TextStyle(
  fontSize: size,
  height: 1.2,
  color: color,
  fontWeight: isBold ? FontWeight.w700 : null,
  fontFeatures: tabularFigures,
);

class _NextTiles extends ConsumerWidget {
  const new(this.look);
  final _Look look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = watchUpcoming(ref, format);
    final position = ref.watch(prayerPositionProvider);
    if (next == null || position == null) return _Empty(look);
    final widget = ref.watch(settingsProvider.select((s) => s.widget));
    final (:palette, :opacity, :size) = look;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        _Tile(
          color: palette.background.withValues(alpha: opacity),
          corners: widget.showCountdown
              ? const BorderRadius.vertical(top: _outer, bottom: _joint)
              : const BorderRadius.all(_outer),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    _Badge(position.next.prayer, palette),
                    Text(
                      next.name,
                      style: _style(size + 2, palette.text, isBold: true),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text.rich(
                  timeBesideOthers(next.time, _style(size + 16, palette.text)),
                ),
                for (final detail in surfaceDetails(
                  ref,
                  format,
                  hijri: widget.showHijri,
                  place: widget.showPlace,
                ))
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(detail, style: _style(size - 3, palette.muted)),
                  ),
              ],
            ),
          ),
        ),
        if (widget.showCountdown)
          _Tile(
            color: palette.container,
            corners: const BorderRadius.vertical(top: _joint, bottom: _outer),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  next.countdown,
                  style: _style(size + 4, palette.onContainer, isBold: true),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The next prayer inside the big shape.
class _NextShape extends ConsumerWidget {
  const new(this.look, {required this.width, this.opacity = 1});
  final _Look look;
  final double width;
  final double opacity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = watchUpcoming(ref, ref.formatter(context));
    final position = ref.watch(prayerPositionProvider);
    if (next == null || position == null) return _Empty(look);
    final hasCountdown = ref.watch(
      settingsProvider.select((s) => s.widget.showCountdown),
    );
    final (:palette, opacity: _, :size) = look;
    final ink = palette.onContainer;
    return Container(
      width: width,
      height: width,
      padding: EdgeInsets.all(width * 0.17),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: palette.container.withValues(alpha: opacity),
        shape: MaterialShapeBorder(shape: MaterialShapes.cookie12Sided),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme(
              data: IconThemeData(size: 24, color: ink),
              child: DayMoment.ofPrayer(position.next.prayer).icon,
            ),
            const SizedBox(height: 2),
            Text(next.name, style: _style(size, ink, isBold: true)),
            Text.rich(timeBesideOthers(next.time, _style(size + 14, ink))),
            if (hasCountdown)
              Text(next.countdown, style: _style(size, ink, isBold: true)),
          ],
        ),
      ),
    );
  }
}

class _DayTiles extends ConsumerWidget {
  const new(this.look);
  final _Look look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = watchUpcoming(ref, format);
    final position = ref.watch(prayerPositionProvider);
    if (next == null || position == null) return _Empty(look);
    final widget = ref.watch(settingsProvider.select((s) => s.widget));
    final (:palette, :opacity, :size) = look;
    final details = surfaceDetails(
      ref,
      format,
      hijri: widget.showHijri,
      place: widget.showPlace,
    ).join(' · ');
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        _Tile(
          color: palette.background.withValues(alpha: opacity),
          corners: const BorderRadius.vertical(top: _outer, bottom: _joint),
          child: Row(
            spacing: 10,
            children: [
              _Badge(position.next.prayer, palette),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: _Fitted(
                            '${next.name} · ${next.time}',
                            _style(size + 1, palette.text, isBold: true),
                          ),
                        ),
                        if (widget.showCountdown)
                          Flexible(
                            child: _Fitted(
                              next.countdown,
                              _style(size + 6, palette.accent, isBold: true),
                            ),
                          ),
                      ],
                    ),
                    if (details.isNotEmpty)
                      _Fitted(details, _style(size - 3, palette.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Prayers(look),
      ],
    );
  }
}

/// The big shape beside the prayers of the day.
class _DayShape extends ConsumerWidget {
  const new(this.look);
  final _Look look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(prayerPositionProvider) == null) return _Empty(look);
    return _Tile(
      color: look.palette.background.withValues(alpha: look.opacity),
      padding: const EdgeInsets.all(8),
      child: Row(
        spacing: 8,
        children: [
          _NextShape(look, width: 132),
          Expanded(child: _Prayers(look, isInside: true)),
        ],
      ),
    );
  }
}

class _Prayers extends ConsumerWidget {
  const new(this.look, {this.isInside = false});
  final _Look look;

  /// On a tile with the big shape, always as a list and without tiles.
  final bool isInside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final next = ref.watch(prayerPositionProvider)!.next;
    final schedule = ref.watch(prayerScheduleProvider)!;
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    final (:palette, :opacity, :size) = look;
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
        final isStrip =
            !isInside && (widest + 6) * prayers.length <= constraints.maxWidth;
        final cells = [
          for (final (index, p) in prayers.indexed)
            _Cell(
              prayer: p.prayer,
              name: p.name,
              time: p.time,
              isStrip: isStrip,
              ink: p.prayer == next.prayer ? palette.onAccent : palette.text,
              quiet: p.prayer == next.prayer ? palette.onAccent : palette.muted,
              color: p.prayer == next.prayer
                  ? palette.accent
                  : isInside
                  ? null
                  : palette.background.withValues(alpha: opacity),
              corners: p.prayer == next.prayer
                  ? const BorderRadius.all(_outer)
                  : BorderRadiusDirectional.only(
                      topStart: _joint,
                      topEnd: _joint,
                      bottomStart: index == (isStrip ? 0 : 4) ? _outer : _joint,
                      bottomEnd: index == 4 ? _outer : _joint,
                    ).resolve(Directionality.of(context)),
              size: size,
            ),
        ];
        if (isStrip) {
          return Row(
            spacing: _gap,
            children: [for (final cell in cells) Expanded(child: cell)],
          );
        }
        // Scaled down where a large text has no room beside the shape.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: cells,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const new({
    required this.prayer,
    required this.name,
    required this.time,
    required this.isStrip,
    required this.ink,
    required this.quiet,
    required this.color,
    required this.corners,
    required this.size,
  });

  final Prayer prayer;
  final String name;
  final String time;

  /// Side by side with the others, instead of a row of its own.
  final bool isStrip;
  final Color ink;
  final Color quiet;
  final Color? color;
  final BorderRadius corners;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme(
      data: IconThemeData(size: isStrip ? 20 : 18, color: quiet),
      child: DayMoment.ofPrayer(prayer).icon,
    );
    final moment = Text.rich(
      timeBesideOthers(
        time,
        _style(isStrip ? size - 2 : size - 1, ink, isBold: true),
      ),
      maxLines: 1,
    );
    if (isStrip) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: color, borderRadius: corners),
        child: Column(
          children: [
            icon,
            const SizedBox(height: 4),
            Text(name, maxLines: 1, style: _style(size - 4, quiet)),
            const SizedBox(height: 2),
            moment,
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: corners),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(child: Text(name, style: _style(size - 1, ink))),
          const SizedBox(width: 8),
          moment,
        ],
      ),
    );
  }
}

/// Before a city is chosen.
class _Empty extends StatelessWidget {
  const new(this.look);
  final _Look look;

  @override
  Widget build(BuildContext context) => _Tile(
    color: look.palette.background.withValues(alpha: look.opacity),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.chooseCity,
          style: _style(16, look.palette.text, isBold: true),
        ),
        const SizedBox(height: 2),
        Text(context.l10n.tapToOpen, style: _style(13, look.palette.muted)),
      ],
    ),
  );
}

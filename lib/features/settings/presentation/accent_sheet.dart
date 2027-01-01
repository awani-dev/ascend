import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:material_ui/material_ui.dart';

/// Picks any colour, and shows at once what the app makes of it.
class AccentSheet extends StatefulWidget {
  const new(this.appearance, {super.key});
  final AppearanceSettings appearance;

  @override
  State<AccentSheet> createState() => _AccentSheetState();
}

class _AccentSheetState extends State<AccentSheet> {
  late int _position = AccentWheel.nearest(widget.appearance.seedColor);

  /// Stays as it is until the slider moves, as it can lie between two steps.
  /// Without a hue there is nothing to keep.
  late int _seed =
      widget.appearance.seedColor == AppearanceSettings.monochromeSeed
      ? AccentWheel.seeds[_position]
      : widget.appearance.seedColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final look = widget.appearance.copyWith(
      seedColor: _seed,
      dynamicColor: false,
    );
    final light = AscendTheme.light(look).colorScheme;
    final dark = AscendTheme.dark(look).colorScheme;
    final colors = theme.brightness == Brightness.light ? light : dark;
    return Theme(
      data: theme.copyWith(colorScheme: colors),
      child: SheetBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(l10n.ownColor),
            const SizedBox(height: Space.xs),
            HintText(l10n.accentShades),
            const SizedBox(height: Space.lg),
            ExcludeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _Look(l10n.themeLight, light)),
                    const SizedBox(width: Space.md),
                    Expanded(child: _Look(l10n.themeDark, dark)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Space.lg),
            Semantics(
              label: l10n.accentColor,
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 28,
                  trackShape: _WheelTrack(AccentWheel.shown(theme.brightness)),
                  thumbShape: _WheelThumb(ring: colors.surface),
                  thumbColor: colors.primary,
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                ),
                child: Slider(
                  max: AccentWheel.seeds.length - 1,
                  divisions: AccentWheel.seeds.length - 1,
                  value: _position.toDouble(),
                  semanticFormatterCallback: (value) =>
                      '${AccentWheel.nameOf(value.round(), l10n)} '
                      '${value.round() + 1}',
                  onChanged: (value) => setState(() {
                    _position = value.round();
                    _seed = AccentWheel.seeds[_position];
                  }),
                ),
              ),
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
              onPressed: () => Navigator.of(context).pop(_seed),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the accent looks like in light or dark mode.
class _Look extends StatelessWidget {
  const new(this.label, this.colors);

  final String label;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget badge(IconData icon, Color back, Color front) => Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: back, borderRadius: Corners.badge),
      child: Icon(icon, color: front, size: 22),
    );
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: Corners.inner,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Theme(
        data: theme.copyWith(colorScheme: colors),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                badge(Icons.check_outlined, colors.primary, colors.onPrimary),
                badge(
                  Icons.notifications_outlined,
                  colors.primaryContainer,
                  colors.onPrimaryContainer,
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            LinearProgressIndicator(
              value: 0.6,
              minHeight: 8,
              borderRadius: Corners.bar,
              color: colors.primary,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ],
        ),
      ),
    );
  }
}

/// The wheel as a line, in the direction of reading like the slider.
class _WheelTrack extends SliderTrackShape with BaseSliderTrackShape {
  const new(this.colors);
  final List<Color> colors;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    required TextDirection textDirection,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final line = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    // Round ends beyond the first and the last colour.
    final whole = Rect.fromLTRB(
      line.left - line.height / 2,
      line.top,
      line.right + line.height / 2,
      line.bottom,
    );
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(whole, Radius.circular(line.height / 2)),
      Paint()
        ..shader = LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: colors,
        ).createShader(line, textDirection: textDirection),
    );
  }
}

/// A round window onto the colour, with a ring that parts it from the line.
class _WheelThumb extends SliderComponentShape {
  const new({required this.ring});
  final Color ring;

  static const _radius = 20.0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(center, _radius, Paint()..color = ring)
      ..drawCircle(
        center,
        _radius - 4,
        Paint()..color = sliderTheme.thumbColor!,
      );
  }
}

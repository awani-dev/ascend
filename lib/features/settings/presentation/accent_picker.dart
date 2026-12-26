import 'dart:math' as math;

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The colours all around the wheel, as the app shows them.
///
/// A theme takes only the hue of its accent, and chooses by itself how strong
/// and how light it is. So a hue is all there is to pick, and the slider shows
/// just the colours that come out of it.
abstract final class AccentWheel {
  /// The accents of light mode, in even steps from red to pink. All are dark
  /// enough for a white mark on them, like the ready ones.
  static const seeds = [
    0xFF8E4955, 0xFF8F4A4F, 0xFF904A49, 0xFF904A43, 0xFF904B3D, 0xFF8F4C37, //
    0xFF8E4D30, 0xFF8D4E2B, 0xFF8C4F26, 0xFF8A5021, 0xFF87521C, 0xFF855318, //
    0xFF825513, 0xFF7F5610, 0xFF7C580D, 0xFF78590C, 0xFF745B0C, 0xFF705D0D, //
    0xFF6C5E0F, 0xFF676013, 0xFF626117, 0xFF5E621B, 0xFF586420, 0xFF536525, //
    0xFF4E662A, 0xFF48672F, 0xFF426834, 0xFF3C6939, 0xFF36693E, 0xFF306A43, //
    0xFF296A48, 0xFF216A4D, 0xFF1B6B51, 0xFF126B56, 0xFF076B5B, 0xFF006A60, //
    0xFF006A64, 0xFF006A68, 0xFF00696C, 0xFF006970, 0xFF006874, 0xFF006878, //
    0xFF00677C, 0xFF0A6780, 0xFF146683, 0xFF1D6586, 0xFF236488, 0xFF2B638B, //
    0xFF31628D, 0xFF36618E, 0xFF3E5F90, 0xFF435E91, 0xFF485D92, 0xFF4D5C92, //
    0xFF535A92, 0xFF585992, 0xFF5C5891, 0xFF615690, 0xFF66558E, 0xFF6A548D, //
    0xFF6E528A, 0xFF725188, 0xFF765085, 0xFF794F81, 0xFF7D4E7D, 0xFF804D79, //
    0xFF834C75, 0xFF854B70, 0xFF884B6B, 0xFF8A4A66, 0xFF8C4A60, 0xFF8D4A5A, //
  ];

  static final List<Color> _light = [for (final seed in seeds) Color(seed)];

  /// Every third is enough to blend the others, and it has to be worked out.
  static final List<Color> _dark = [
    for (var i = 0; i < seeds.length; i += 3) _onDark(seeds[i]),
    _onDark(seeds.last),
  ];

  static Color _onDark(int seed) =>
      AscendTheme.accent(seed, Brightness.dark).primary;

  static List<Color> shown(Brightness brightness) =>
      brightness == Brightness.light ? _light : _dark;

  /// Where on the wheel [seed] is, or what comes closest to it.
  static int nearest(int seed) {
    final wanted = Color(
      seed == AppearanceSettings.monochromeSeed
          ? AppearanceSettings.defaultSeed
          : seed,
    );
    double distance(int other) {
      final color = Color(other);
      return math.pow(color.r - wanted.r, 2) +
          math.pow(color.g - wanted.g, 2) +
          math.pow(color.b - wanted.b, 2).toDouble();
    }

    var best = 0;
    for (var i = 1; i < seeds.length; i++) {
      if (distance(seeds[i]) < distance(seeds[best])) best = i;
    }
    return best;
  }

  static String nameOf(int position, AppLocalizations l10n) =>
      switch (position) {
        < 7 => l10n.colorRed,
        < 14 => l10n.colorOrange,
        < 24 => l10n.colorOlive,
        < 33 => l10n.colorGreen,
        < 43 => l10n.colorTeal,
        < 57 => l10n.colorBlue,
        < 65 => l10n.colorPurple,
        _ => l10n.colorPink,
      };
}

/// The accents: ready ones for one tap, and any other from a sheet.
class AccentPicker extends StatelessWidget {
  const new({
    required this.appearance,
    required this.shown,
    required this.onPicked,
    super.key,
  });

  final AppearanceSettings appearance;

  /// The accent in use, or null while the colours of the wallpaper are.
  final int? shown;
  final ValueChanged<int> onPicked;

  /// The ready ones, with the name that a screen reader says.
  static Map<int, String> _ready(AppLocalizations l10n) => {
    AppearanceSettings.defaultSeed: l10n.colorGreen,
    0xFF1F5FA8: l10n.colorBlue,
    0xFF7A4B9E: l10n.colorPurple,
    0xFFA63D57: l10n.colorRed,
    0xFFB3681E: l10n.colorOrange,
    0xFF5B6B2F: l10n.colorOlive,
    0xFF5C6470: l10n.colorGray,
    AppearanceSettings.monochromeSeed: l10n.monochrome,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _ready(l10n);
    final own = shown == null || ready.containsKey(shown) ? null : shown;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final MapEntry(key: seed, value: name) in ready.entries)
          Semantics(
            button: true,
            selected: shown == seed,
            label: name,
            child: InkResponse(
              onTap: () => onPicked(seed),
              child: _AccentDot(seed: seed, isChosen: shown == seed),
            ),
          ),
        Semantics(
          button: true,
          selected: own != null,
          label: l10n.ownColor,
          child: InkResponse(
            onTap: () async {
              final picked = await showModalBottomSheet<int>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => _AccentSheet(appearance),
              );
              if (picked != null) onPicked(picked);
            },
            child: _OwnDot(own),
          ),
        ),
      ],
    );
  }
}

/// One accent to pick. Monochrome is half black and half white, since it is
/// black on light pages and white on dark ones.
class _AccentDot extends StatelessWidget {
  const new({required this.seed, required this.isChosen});

  final int seed;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final isMonochrome = seed == AppearanceSettings.monochromeSeed;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isMonochrome ? null : Color(seed),
        gradient: isMonochrome
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black,
                  Colors.black,
                  Colors.white,
                  Colors.white,
                ],
                stops: [0, 0.5, 0.5, 1],
              )
            : null,
        border: isMonochrome
            ? Border.all(color: Theme.of(context).colorScheme.outline)
            : null,
      ),
      child: !isChosen
          ? null
          : isMonochrome
          ? const CircleAvatar(
              radius: 13,
              backgroundColor: Colors.black,
              child: Icon(Icons.check_outlined, size: 20, color: Colors.white),
            )
          : const Icon(Icons.check_outlined, color: Colors.white),
    );
  }
}

/// The way to all other colours, with their wheel around it. Holds the one
/// that was picked there.
class _OwnDot extends StatelessWidget {
  const new(this.seed);
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wheel = AccentWheel.shown(colors.brightness);
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [...wheel, wheel.first]),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: seed == null ? colors.surfaceContainer : Color(seed!),
          border: Border.all(color: colors.surfaceContainer, width: 3),
        ),
        child: seed == null
            ? Icon(Icons.add_outlined, color: colors.onSurface)
            : const Icon(Icons.check_outlined, size: 20, color: Colors.white),
      ),
    );
  }
}

/// Picks any colour, and shows at once what the app makes of it.
class _AccentSheet extends StatefulWidget {
  const new(this.appearance);
  final AppearanceSettings appearance;

  @override
  State<_AccentSheet> createState() => _AccentSheetState();
}

class _AccentSheetState extends State<_AccentSheet> {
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
      child: SafeArea(
        child: SingleChildScrollView(
          padding: Space.sheet,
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
                    trackShape: _WheelTrack(
                      AccentWheel.shown(theme.brightness),
                    ),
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
            const CountBar([0.6]),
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

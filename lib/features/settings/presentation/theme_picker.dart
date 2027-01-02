import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or as the phone, each as a small picture of home in the colours
/// it would have.
class ThemePicker extends StatefulWidget {
  const new({
    required this.appearance,
    required this.followsWallpaper,
    required this.onPicked,
    super.key,
  });

  final AppearanceSettings appearance;

  /// Whether the colours come from the wallpaper now.
  final bool followsWallpaper;
  final ValueChanged<AppThemeMode> onPicked;

  @override
  State<ThemePicker> createState() => _ThemePickerState();
}

class _ThemePickerState extends State<ThemePicker> {
  /// Kept, as they take a while to work out, and the page is built again for
  /// each frame in which the colours of the app change.
  ({
    AppearanceSettings of,
    ColorScheme? wallpaper,
    ThemeData light,
    ThemeData dark,
  })?
  _themes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ThemePicker(:appearance, :followsWallpaper, :onPicked) = widget;
    final wallpaper = followsWallpaper ? Theme.of(context).colorScheme : null;
    if (_themes?.of != appearance || _themes?.wallpaper != wallpaper) {
      _themes = (
        of: appearance,
        wallpaper: wallpaper,
        light: AscendTheme.light(appearance, dynamic: wallpaper),
        dark: AscendTheme.dark(appearance, dynamic: wallpaper),
      );
    }
    final (of: _, wallpaper: _, :light, :dark) = _themes!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.theme,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.sm,
          children: [
            for (final (mode, name, start, end) in [
              (AppThemeMode.system, l10n.themeSystem, light, dark),
              (AppThemeMode.light, l10n.themeLight, light, light),
              (AppThemeMode.dark, l10n.themeDark, dark, dark),
            ])
              Expanded(
                child: _Choice(
                  name: name,
                  start: start,
                  end: end,
                  isChosen: mode == appearance.themeMode,
                  onTap: () => onPicked(mode),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const new({
    required this.name,
    required this.start,
    required this.end,
    required this.isChosen,
    required this.onTap,
  });

  final String name;

  /// The themes of both halves of the picture.
  final ThemeData start;
  final ThemeData end;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isChosen,
      child: Material(
        color: isChosen ? colors.secondaryContainer : Colors.transparent,
        animationDuration: Motion.of(context, Motion.short),
        borderRadius: Corners.inner,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: Column(
              spacing: Space.sm,
              children: [
                HomePicture(start, end),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: Space.xs,
                  children: [
                    if (isChosen)
                      Icon(
                        Icons.check_outlined,
                        size: 18,
                        color: colors.onSecondaryContainer,
                      ),
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isChosen
                              ? colors.onSecondaryContainer
                              : colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small picture of home in the colours of [start], and where it is not the
/// same, with [end] in its second half.
class HomePicture extends StatelessWidget {
  const new(this.start, [ThemeData? end, Key? key])
    : end = end ?? start,
      super(key: key);

  final ThemeData start;
  final ThemeData end;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.72,
    child: CustomPaint(
      painter: _HomePainter(
        start,
        end,
        Theme.of(context).colorScheme.outlineVariant,
        Directionality.of(context),
      ),
    ),
  );
}

/// Home in a few strokes: the sky, the rows with a marked one, and the bar.
class _HomePainter extends CustomPainter {
  const new(this.start, this.end, this.outline, this.direction);

  final ThemeData start;
  final ThemeData end;
  final Color outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Corners.badge.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipRRect(edge);
    final isMirrored = direction == TextDirection.rtl;
    if (isMirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    _page(canvas, size, start);
    if (end != start) {
      canvas.clipRect(
        Rect.fromLTRB(size.width / 2, 0, size.width, size.height),
      );
      _page(canvas, size, end);
    }
    canvas
      ..restore()
      ..drawRRect(
        edge.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = outline,
      );
  }

  void _page(Canvas canvas, Size size, ThemeData theme) {
    final colors = theme.colorScheme;
    final unit = size.width / 20;
    void block(
      double left,
      double top,
      double width,
      double height,
      Color color, {
      double round = 1,
    }) => canvas.drawRRect(
      RRect.fromLTRBR(
        left * unit,
        top * unit,
        (left + width) * unit,
        (top + height) * unit,
        Radius.circular(round * unit),
      ),
      Paint()..color = color,
    );

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = theme.scaffoldBackgroundColor,
    );
    final sky = Rect.fromLTWH(2 * unit, 2.5 * unit, 16 * unit, 6.5 * unit);
    canvas.drawRRect(
      RRect.fromRectAndRadius(sky, Radius.circular(1.5 * unit)),
      Paint()..shader = Sky.noon.gradient.createShader(sky),
    );
    block(3.5, 4, 5, 1, Sky.foreground, round: 0.5);
    block(12.5, 4, 4, 1, Sky.foreground, round: 0.5);
    for (var row = 0; row < 4; row++) {
      final top = 10 + row * 3.1;
      final isMarked = row == 1;
      block(
        2,
        top,
        16,
        2.8,
        isMarked ? colors.secondaryContainer : theme.cardTheme.color!,
        round: isMarked ? 1.2 : 0.5,
      );
      block(
        3,
        top + 0.6,
        1.6,
        1.6,
        isMarked ? colors.primary : colors.secondaryContainer,
        round: 0.8,
      );
      block(5.5, top + 1, 4, 0.8, colors.onSurface, round: 0.4);
      block(13.5, top + 1, 3, 0.8, colors.onSurfaceVariant, round: 0.4);
    }
    block(5, 23.6, 10, 2.6, colors.primaryContainer, round: 1.3);
    block(5.6, 24.2, 4, 1.4, theme.scaffoldBackgroundColor, round: 0.7);
  }

  @override
  bool shouldRepaint(_HomePainter old) =>
      old.start != start ||
      old.end != end ||
      old.outline != outline ||
      old.direction != direction;
}

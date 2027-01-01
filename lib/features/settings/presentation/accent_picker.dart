import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_sheet.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:ascend/features/settings/presentation/picker_dot.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The accents: ready ones for one tap, and any other from a sheet.
class AccentPicker extends StatelessWidget {
  const new({
    required this.appearance,
    required this.shown,
    required this.onPicked,
    super.key,
  });

  final AppearanceSettings appearance;

  /// The accent in use, or null while the wallpaper sets it.
  final int? shown;
  final ValueChanged<int> onPicked;

  /// The ready ones, with the name that a screen reader says. The most liked
  /// come first, as in YouGov's survey of ten countries (PLAN.md 190).
  static Map<int, String> _ready(AppLocalizations l10n) => {
    0xFF1F5FA8: l10n.colorBlue,
    0xFFB3261E: l10n.colorRed,
    0xFF2E7D32: l10n.colorGreen,
    0xFF7A4B9E: l10n.colorPurple,
    AppearanceSettings.monochromeSeed: l10n.monochrome,
    0xFFC2407F: l10n.colorPink,
    0xFFF2C230: l10n.colorYellow,
    0xFFB85800: l10n.colorOrange,
    0xFF6D4C41: l10n.colorBrown,
    AppearanceSettings.defaultSeed: l10n.colorTeal,
    0xFF5B6B2F: l10n.colorOlive,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _ready(l10n);
    final own = shown == null || ready.containsKey(shown) ? null : shown;
    return EvenRows(
      columns: 6,
      children: [
        for (final MapEntry(key: seed, value: name) in ready.entries)
          Semantics(
            button: true,
            selected: shown == seed,
            label: name,
            child: _AccentDot(
              seed: seed,
              isChosen: shown == seed,
              onTap: () => onPicked(seed),
            ),
          ),
        Semantics(
          button: true,
          selected: own != null,
          label: l10n.ownColor,
          child: _OwnDot(
            own,
            onTap: () async {
              final picked = await showSheet<int>(
                context,
                (_) => AccentSheet(appearance),
              );
              if (picked != null) onPicked(picked);
            },
          ),
        ),
      ],
    );
  }
}

/// One accent to pick: the colour itself above two of the shades that the app
/// makes of it. Monochrome is black on light pages and white on dark ones.
class _AccentDot extends StatelessWidget {
  const new({required this.seed, required this.isChosen, required this.onTap});

  final int seed;
  final bool isChosen;
  final VoidCallback onTap;

  /// Kept, as they take a while to work out, and the page is built again for
  /// each frame in which the colours of the app change.
  static final _shades = <(int, Brightness), List<Color>>{};

  static List<Color> _shadesOf(int seed, Brightness brightness) =>
      _shades.putIfAbsent((seed, brightness), () {
        final colors = AscendTheme.accent(seed, brightness);
        return [
          if (seed == AppearanceSettings.monochromeSeed)
            colors.primary
          else
            Color(seed),
          colors.primaryContainer,
          colors.tertiary,
        ];
      });

  @override
  Widget build(BuildContext context) {
    final [main, start, end] = _shadesOf(seed, Theme.of(context).brightness);
    return PickerDot(
      isChosen: isChosen,
      onTap: onTap,
      // Clockwise from the right: the lower half in two parts, then the upper.
      gradient: SweepGradient(
        colors: [end, end, start, start, main, main],
        stops: const [0, 0.25, 0.25, 0.5, 0.5, 1],
      ),
      child: isChosen
          ? CircleAvatar(
              radius: 13,
              backgroundColor: AscendTheme.inkOn(main),
              child: Icon(Icons.check_outlined, size: 20, color: main),
            )
          : null,
    );
  }
}

/// The way to all other colours, with their wheel around it. Holds the one
/// that was picked there.
class _OwnDot extends StatelessWidget {
  const new(this.seed, {required this.onTap});

  final int? seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wheel = AccentWheel.shown(colors.brightness);
    final size = seed == null ? 32.0 : 34.0;
    return PickerDot(
      isChosen: seed != null,
      onTap: onTap,
      gradient: SweepGradient(colors: [...wheel, wheel.first]),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: seed == null
              ? Theme.of(context).cardTheme.color!
              : Color(seed!),
          border: Border.all(
            color: Theme.of(context).cardTheme.color!,
            width: 2,
          ),
        ),
        child: seed == null
            ? Icon(Icons.add_outlined, size: 22, color: colors.onSurface)
            : Icon(
                Icons.check_outlined,
                size: 20,
                color: AscendTheme.inkOn(Color(seed!)),
              ),
      ),
    );
  }
}

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_sheet.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The accents: ready ones for one tap, and any other from a sheet.
class AccentPicker extends StatelessWidget {
  const new({
    required this.appearance,
    required this.shown,
    required this.onPicked,
    this.isExact = false,
    this.layout = _wrap,
    super.key,
  });

  final AppearanceSettings appearance;

  /// The accent in use, or null while the wallpaper or the day sets it.
  final int? shown;
  final ValueChanged<int> onPicked;

  /// Whether the very colour is used, not a theme made of it. Then black and
  /// white are two colours.
  final bool isExact;

  /// Puts the dots side by side. The place of the chosen one is given too.
  final Widget Function(List<Widget> dots, int chosen) layout;

  static Widget _wrap(List<Widget> dots, int _) => Wrap(children: dots);

  /// The ready ones, with the name that a screen reader says. The most liked
  /// come first, as in YouGov's survey of ten countries (PLAN.md 190).
  Map<int, String> _ready(AppLocalizations l10n) => {
    0xFF1F5FA8: l10n.colorBlue,
    0xFFB3261E: l10n.colorRed,
    0xFF2E7D32: l10n.colorGreen,
    0xFF7A4B9E: l10n.colorPurple,
    AppearanceSettings.monochromeSeed: isExact
        ? l10n.iconBlack
        : l10n.monochrome,
    0xFFC2407F: l10n.colorPink,
    0xFFF2C230: l10n.colorYellow,
    0xFFB85800: l10n.colorOrange,
    if (isExact) 0xFFFFFFFF: l10n.iconWhite,
    0xFF6D4C41: l10n.colorBrown,
    AppearanceSettings.defaultSeed: l10n.colorTeal,
    0xFF5B6B2F: l10n.colorOlive,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = _ready(l10n);
    final own = shown == null || ready.containsKey(shown) ? null : shown;
    return layout([
      for (final MapEntry(key: seed, value: name) in ready.entries)
        Semantics(
          button: true,
          selected: shown == seed,
          label: name,
          child: InkResponse(
            radius: 24,
            onTap: () => onPicked(seed),
            child: _AccentDot(
              seed: seed,
              isChosen: shown == seed,
              isHalved: !isExact && seed == AppearanceSettings.monochromeSeed,
            ),
          ),
        ),
      Semantics(
        button: true,
        selected: own != null,
        label: l10n.ownColor,
        child: InkResponse(
          radius: 24,
          onTap: () async {
            final picked = await showSheet<int>(
              context,
              (_) => AccentSheet(appearance),
            );
            if (picked != null) onPicked(picked);
          },
          child: _OwnDot(own),
        ),
      ),
    ], own == null ? ready.keys.toList().indexOf(shown ?? 0) : ready.length);
  }
}

/// A small dot in a space that is easy to hit.
class PickerDot extends StatelessWidget {
  const new({required this.decoration, this.child, super.key});

  static const size = 32.0;

  final BoxDecoration decoration;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Center(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: decoration,
        child: child,
      ),
    ),
  );
}

/// One accent to pick. Monochrome is half black and half white, since it is
/// black on light pages and white on dark ones.
class _AccentDot extends StatelessWidget {
  const new({
    required this.seed,
    required this.isChosen,
    required this.isHalved,
  });

  final int seed;
  final bool isChosen;
  final bool isHalved;

  @override
  Widget build(BuildContext context) => PickerDot(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isHalved ? null : Color(seed),
      gradient: isHalved
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.black, Colors.black, Colors.white, Colors.white],
              stops: [0, 0.5, 0.5, 1],
            )
          : null,
      // Black and white would be lost on a page of their own colour.
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: !isChosen
        ? null
        : isHalved
        ? const CircleAvatar(
            radius: 10,
            backgroundColor: Colors.black,
            child: Icon(Icons.check_outlined, size: 16, color: Colors.white),
          )
        : Icon(
            Icons.check_outlined,
            size: 20,
            color: AscendTheme.inkOn(Color(seed)),
          ),
  );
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
    return PickerDot(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [...wheel, wheel.first]),
      ),
      child: Container(
        width: PickerDot.size - 6,
        height: PickerDot.size - 6,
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
            ? Icon(Icons.add_outlined, size: 18, color: colors.onSurface)
            : const Icon(Icons.check_outlined, size: 16, color: Colors.white),
      ),
    );
  }
}

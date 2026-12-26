import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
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
    super.key,
  });

  final AppearanceSettings appearance;

  /// The accent in use, or null while the wallpaper or the day sets it.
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
              final picked = await showSheet<int>(
                context,
                (_) => AccentSheet(appearance),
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

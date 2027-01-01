import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:ascend/features/settings/presentation/hue_ring.dart';
import 'package:ascend/features/settings/presentation/theme_picker.dart';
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

  /// Stays as it is until the ring is turned, as it can lie between two steps.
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
    final light = AscendTheme.light(look);
    final dark = AscendTheme.dark(look);
    final colors = theme.brightness == Brightness.light ? light : dark;
    return Theme(
      data: theme.copyWith(colorScheme: colors.colorScheme),
      child: SheetBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeading(l10n.ownColor),
            const SizedBox(height: Space.xs),
            HintText(l10n.accentShades),
            const SizedBox(height: Space.md),
            Center(
              child: HueRing(
                position: _position,
                onChanged: (position) => setState(() {
                  _position = position;
                  _seed = AccentWheel.seeds[position];
                }),
              ),
            ),
            const SizedBox(height: Space.md),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.xl,
                children: [
                  for (final (name, look) in [
                    (l10n.themeLight, light),
                    (l10n.themeDark, dark),
                  ])
                    SizedBox(
                      width: 92,
                      child: Column(
                        spacing: Space.xs,
                        children: [
                          HomePicture(look),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                ],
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

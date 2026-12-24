import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/app_icon_picker.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the phone offers the colours of its wallpaper.
final _hasWallpaperColorsProvider = FutureProvider<bool>((ref) async {
  try {
    return await DynamicColorPlugin.getCorePalette() != null;
  } on Exception {
    return false;
  }
});

class AppearanceSettingsView extends ConsumerWidget {
  const new({super.key});

  /// The accents, with the name that a screen reader says.
  static Map<int, String> _seeds(AppLocalizations l10n) => {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
    final hasWallpaperColors =
        ref.watch(_hasWallpaperColorsProvider).value ?? false;
    // Without those colours, the accent shows even while they are on.
    final showsAccent = !(appearance.dynamicColor && hasWallpaperColors);
    return SettingsColumn(
      children: [
        ChoiceTile<AppThemeMode>(
          label: l10n.theme,
          value: appearance.themeMode,
          options: {
            AppThemeMode.system: l10n.themeSystem,
            AppThemeMode.light: l10n.themeLight,
            AppThemeMode.dark: l10n.themeDark,
          },
          onChanged: (v) => set(appearance.copyWith(themeMode: v)),
        ),
        SettingSwitch(
          title: l10n.pureBlack,
          subtitle: l10n.pureBlackHint,
          value: appearance.pureBlack,
          onChanged: (v) => set(appearance.copyWith(pureBlack: v)),
        ),
        if (hasWallpaperColors)
          SettingSwitch(
            title: l10n.dynamicColor,
            subtitle: l10n.dynamicColorHint,
            value: appearance.dynamicColor,
            onChanged: (v) => set(appearance.copyWith(dynamicColor: v)),
          ),
        SettingsHeading(l10n.accentColor),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final MapEntry(key: seed, value: name) in _seeds(l10n).entries)
              Semantics(
                button: true,
                selected: showsAccent && appearance.seedColor == seed,
                label: name,
                child: InkResponse(
                  onTap: () => set(
                    appearance.copyWith(seedColor: seed, dynamicColor: false),
                  ),
                  child: _AccentDot(
                    seed: seed,
                    isChosen: showsAccent && appearance.seedColor == seed,
                  ),
                ),
              ),
          ],
        ),
        const AppIconPicker(),
        SettingsHeading(l10n.font),
        FontTile<InterfaceFont>(
          label: l10n.interfaceFont,
          value: appearance.interfaceFont.forLanguage(context.languageCode),
          fonts: [
            for (final font in InterfaceFont.values)
              if (font.forLanguage(context.languageCode) == font) font,
          ],
          sample: l10n.fontSample,
          isArabic: false,
          hint: l10n.interfaceFontHint,
          onChanged: (v) => set(appearance.copyWith(interfaceFont: v)),
        ),
        SettingsHeading('${l10n.textSize} (${l10n.navAthkar})'),
        const AthkarTextSettings(),
        SettingsHeading(l10n.motionAndProgress),
        const _ProgressPreview(),
        SliderTile(
          label: l10n.progressThickness,
          hint: l10n.thicknessHint,
          value: appearance.progressThickness.toDouble(),
          format: (v) => format.percent(v / 100),
          min: AppearanceSettings.minThickness.toDouble(),
          max: AppearanceSettings.maxThickness.toDouble(),
          step: 5,
          defaultValue: 100,
          onChanged: (v) =>
              set(appearance.copyWith(progressThickness: v.round())),
        ),
        SliderTile(
          label: l10n.animationSpeed,
          hint: l10n.animationSpeedHint,
          value: appearance.animationSpeed.toDouble(),
          format: (v) => format.percent(v / 100),
          min: AppearanceSettings.minAnimationSpeed.toDouble(),
          max: AppearanceSettings.maxAnimationSpeed.toDouble(),
          step: 10,
          defaultValue: 100,
          onChanged: (v) => set(appearance.copyWith(animationSpeed: v.round())),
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

/// A counter to tap, which shows the thickness and the speed as they are set.
class _ProgressPreview extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_ProgressPreview> createState() => _ProgressPreviewState();
}

class _ProgressPreviewState extends ConsumerState<_ProgressPreview> {
  static const _round = 5;
  int _count = 3;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: Column(
      children: [
        CountButton(
          isSmall: true,
          label: context.l10n.preview,
          count: ref.formatter(context).digits(_count),
          target: null,
          isDone: _count == _round,
          onTap: () => setState(() => _count = _count % _round + 1),
        ),
        const SizedBox(height: 14),
        CountBar([_count / _round]),
        const SizedBox(height: 8),
        Text(
          context.l10n.tapToTry,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}

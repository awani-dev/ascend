import 'package:ascend/core/controls/reset_page.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/presentation/arranged_cards.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_picker.dart';
import 'package:ascend/features/settings/presentation/app_icon_picker.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:ascend/features/settings/presentation/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppearanceSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
    final hasWallpaperColors =
        ref.watch(hasWallpaperColorsProvider).value ?? false;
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
        AccentPicker(
          appearance: appearance,
          shown: showsAccent ? appearance.seedColor : null,
          onPicked: (seed) =>
              set(appearance.copyWith(seedColor: seed, dynamicColor: false)),
        ),
        const AppIconPicker(),
        const SettingsBreak(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.arrangeHome),
          subtitle: Text(l10n.arrangeHomeHint),
          trailing: const Icon(Icons.chevron_right_outlined),
          onTap: () {
            ref.read(isArrangingHomeProvider.notifier).start();
            context.go('/');
          },
        ),
        const SettingsBreak(),
        const FontTile(),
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
        const SettingsBreak(),
        ResetPage((s, other) => s.copyWith(appearance: other.appearance)),
      ],
    );
  }
}

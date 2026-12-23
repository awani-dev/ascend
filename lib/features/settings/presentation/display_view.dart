import 'package:ascend/core/providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DisplaySettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final display = ref.watch(settingsProvider.select((s) => s.display));
    void set(DisplaySettings value) =>
        ref.change((s) => s.copyWith(display: value));
    return SettingsColumn(
      children: [
        ChoiceTile<AppLanguage>(
          label: l10n.language,
          value: display.language,
          options: {for (final l in AppLanguage.values) l: l.nativeName},
          onChanged: (v) => set(display.copyWith(language: v)),
        ),
        SettingSwitch(
          title: l10n.use24Hour,
          value: display.use24Hour,
          onChanged: (v) => set(display.copyWith(use24Hour: v)),
        ),
        SettingSwitch(
          title: l10n.arabicDigits,
          subtitle: '٠١٢٣٤٥٦٧٨٩',
          value: display.arabicDigits,
          onChanged: (v) => set(display.copyWith(arabicDigits: v)),
        ),
        ChoiceTile<int>(
          label: l10n.firstWeekday,
          value: display.firstWeekday,
          options: {for (var d = 1; d <= 7; d++) d: format.weekdayLong(d)},
          onChanged: (v) => set(display.copyWith(firstWeekday: v)),
        ),
      ],
    );
  }
}

class HijriSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final hijri = ref.watch(settingsProvider.select((s) => s.hijri));
    final today = ref.watch(hijriTodayProvider);
    void set(HijriSettings value) =>
        ref.change((s) => s.copyWith(hijri: value));
    return SettingsColumn(
      children: [
        if (today != null)
          Text(
            format.hijri(today),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        const SizedBox(height: 8),
        Text(l10n.maghribRule),
        ChoiceTile<HijriSystem>(
          label: l10n.calendarSystem,
          value: hijri.system,
          options: {
            HijriSystem.ummAlQura: l10n.ummAlQura,
            HijriSystem.tabular: l10n.tabular,
          },
          onChanged: (v) => set(hijri.copyWith(system: v)),
        ),
        StepperTile(
          label: l10n.dayAdjustment,
          value: hijri.dayAdjustment,
          text: format.digits(
            '${hijri.dayAdjustment > 0 ? '+' : ''}${hijri.dayAdjustment}',
          ),
          min: -HijriSettings.maxAdjustment,
          max: HijriSettings.maxAdjustment,
          defaultValue: 0,
          onChanged: (v) => set(hijri.copyWith(dayAdjustment: v)),
        ),
        Text(l10n.dayAdjustmentHint),
      ],
    );
  }
}

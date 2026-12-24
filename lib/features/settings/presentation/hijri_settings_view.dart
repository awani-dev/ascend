import 'package:ascend/core/providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
          hint: l10n.calendarSystemHint,
          value: hijri.system,
          options: {
            HijriSystem.ummAlQura: l10n.ummAlQura,
            HijriSystem.tabular: l10n.tabular,
          },
          onChanged: (v) => set(hijri.copyWith(system: v)),
        ),
        StepperTile(
          label: l10n.dayAdjustment,
          hint: l10n.dayAdjustmentHint,
          value: hijri.dayAdjustment,
          text: format.digits(
            '${hijri.dayAdjustment > 0 ? '+' : ''}${hijri.dayAdjustment}',
          ),
          min: -HijriSettings.maxAdjustment,
          max: HijriSettings.maxAdjustment,
          defaultValue: 0,
          onChanged: (v) => set(hijri.copyWith(dayAdjustment: v)),
        ),
      ],
    );
  }
}

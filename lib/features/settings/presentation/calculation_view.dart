import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CalculationSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider);
    final calculation = settings.calculation;
    void set(CalculationSettings value) =>
        ref.change((s) => s.copyWith(calculation: value));
    return SettingsColumn(
      children: [
        ChoiceTile<PrayerMethod>(
          label: l10n.method,
          value: calculation.method,
          options: {for (final m in PrayerMethod.values) m: m.label},
          onChanged: (m) => set(calculation.copyWith(method: m)),
        ),
        ChoiceTile<AsrMadhab>(
          label: l10n.madhab,
          value: calculation.madhab,
          options: {
            AsrMadhab.shafi: l10n.madhabShafi,
            AsrMadhab.hanafi: l10n.madhabHanafi,
          },
          onChanged: (m) => set(calculation.copyWith(madhab: m)),
        ),
        ChoiceTile<HighLatitudeMode>(
          label: l10n.highLatitude,
          value: calculation.highLatitude,
          options: {
            HighLatitudeMode.automatic: l10n.automatic,
            HighLatitudeMode.middleOfNight: l10n.middleOfNight,
            HighLatitudeMode.seventhOfNight: l10n.seventhOfNight,
            HighLatitudeMode.twilightAngle: l10n.twilightAngle,
          },
          onChanged: (m) => set(calculation.copyWith(highLatitude: m)),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => set(
              CalculationSettings.suggestedFor(settings.place?.countryCode),
            ),
            child: Text(l10n.useSuggested),
          ),
        ),
        SettingsHeading(l10n.adjustments),
        for (final prayer in Prayer.values)
          StepperTile(
            label: format.prayer(prayer),
            value: calculation.adjustmentFor(prayer),
            text: format.digits(
              '${calculation.adjustmentFor(prayer) > 0 ? '+' : ''}'
              '${calculation.adjustmentFor(prayer)}',
            ),
            min: -CalculationSettings.maxAdjustment,
            max: CalculationSettings.maxAdjustment,
            defaultValue: 0,
            onChanged: (value) => set(
              calculation.copyWith(
                adjustments: {...calculation.adjustments, prayer: value},
              ),
            ),
          ),
        SettingsHeading(l10n.iqama),
        Text(l10n.iqamaHint),
        for (final prayer in Prayer.obligatory)
          SliderTile(
            label: format.prayer(prayer),
            value: (settings.notifications.iqamaOffsets[prayer] ?? 0)
                .toDouble(),
            format: (v) => v == 0 ? l10n.off : format.minutes(v.round()),
            min: 0,
            max: 90,
            defaultValue: 0,
            onChanged: (value) => ref.change(
              (s) => s.copyWith(
                notifications: s.notifications.copyWith(
                  iqamaOffsets: {
                    for (final e in s.notifications.iqamaOffsets.entries)
                      if (e.key != prayer) e.key: e.value,
                    if (value > 0) prayer: value.round(),
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

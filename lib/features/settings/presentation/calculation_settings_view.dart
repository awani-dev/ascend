import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CalculationSettingsView extends ConsumerWidget {
  const new({super.key});

  /// The minutes that the user's mosque differs by have nothing to do with the
  /// method, so they stay.
  void _useSuggested(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSettings(:calculation, :place) = ref.read(settingsProvider);
    final suggested = CalculationSettings.suggestedFor(place?.countryCode)
        .copyWith(adjustments: calculation.adjustments);
    // The undo works after this page has closed too.
    final notifier = ref.read(settingsProvider.notifier);
    void set(CalculationSettings value) =>
        unawaited(notifier.change((s) => s.copyWith(calculation: value)));
    set(suggested);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${l10n.method}: ${suggested.method.label}'),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => set(calculation),
          ),
        ),
      );
  }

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
          hint: l10n.methodHint,
          options: {for (final m in PrayerMethod.values) m: m.label},
          onChanged: (m) => set(calculation.copyWith(method: m)),
        ),
        ChoiceTile<AsrMadhab>(
          label: l10n.madhab,
          hint: l10n.madhabHint,
          value: calculation.madhab,
          options: {
            AsrMadhab.shafi: l10n.madhabShafi,
            AsrMadhab.hanafi: l10n.madhabHanafi,
          },
          onChanged: (m) => set(calculation.copyWith(madhab: m)),
        ),
        ChoiceTile<HighLatitudeMode>(
          label: l10n.highLatitude,
          hint: l10n.shortNightsHint,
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
            onPressed: () => _useSuggested(context, ref),
            child: Text(l10n.useSuggested),
          ),
        ),
        SettingsHeading(l10n.adjustments),
        Text(l10n.adjustmentsHint),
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

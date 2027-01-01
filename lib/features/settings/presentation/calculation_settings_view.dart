import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/calculation_tiles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CalculationSettingsView extends ConsumerWidget {
  const new({super.key});

  /// The minutes that the user's mosque differs by have nothing to do with the
  /// method, so they stay. So do the angles of their own.
  void _useSuggested(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSettings(:calculation, :place) = ref.read(settingsProvider);
    final usual = CalculationSettings.suggestedFor(place?.countryCode);
    final suggested = calculation.copyWith(
      method: usual.method,
      madhab: usual.madhab,
      highLatitude: usual.highLatitude,
    );
    // The undo works after this page has closed too.
    final notifier = ref.read(settingsProvider.notifier);
    void set(CalculationSettings value) =>
        unawaited(notifier.change((s) => s.copyWith(calculation: value)));
    set(suggested);
    ScaffoldMessenger.of(context).say(
      '${l10n.method}: ${ref.formatter(context).method(suggested.method)}',
      action: (label: l10n.undo, onTap: () => set(calculation)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final calculation = ref.watch(
      settingsProvider.select((s) => s.calculation),
    );
    void set(CalculationSettings value) =>
        ref.change((s) => s.copyWith(calculation: value));
    return SettingsColumn(
      children: [
        ChoiceTile<PrayerMethod>(
          label: l10n.method,
          value: calculation.method,
          hint: l10n.methodHint,
          options: {for (final m in PrayerMethod.values) m: format.method(m)},
          onChanged: (m) => set(calculation.copyWith(method: m)),
        ),
        if (calculation.method == PrayerMethod.custom) ...[
          for (final (label, angle, usual, change) in [
            (
              l10n.fajrAngle,
              calculation.fajrAngle,
              CalculationSettings.defaultFajrAngle,
              (double v) => calculation.copyWith(fajrAngle: v),
            ),
            (
              l10n.ishaAngle,
              calculation.ishaAngle,
              CalculationSettings.defaultIshaAngle,
              (double v) => calculation.copyWith(ishaAngle: v),
            ),
          ])
            SliderTile(
              label: label,
              value: angle,
              format: (v) => format.digits('${v.toStringAsFixed(1)}°'),
              min: CalculationSettings.minAngle,
              max: CalculationSettings.maxAngle,
              step: 0.5,
              defaultValue: usual,
              onChanged: (v) => set(change(v)),
            ),
          Text(l10n.ownAnglesHint),
        ],
        const AsrSchoolTile(),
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
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => _useSuggested(context, ref),
            child: Text(l10n.useSuggested),
          ),
        ),
        SettingsHeading(l10n.adjustments),
        Text(l10n.adjustmentsHint),
        for (final prayer in Prayer.values)
          AdjustmentTile(prayer, label: format.prayer(prayer)),
      ],
    );
  }
}

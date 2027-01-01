import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The minutes by which the user's mosque differs from the calculated time.
class AdjustmentTile extends ConsumerWidget {
  const new(this.prayer, {required this.label, super.key});

  final Prayer prayer;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return SliderTile(
      label: label,
      hint: context.l10n.adjustmentsHint,
      value: ref
          .watch(
            settingsProvider.select((s) => s.calculation.adjustmentFor(prayer)),
          )
          .toDouble(),
      format: (v) => v == 0 ? context.l10n.off : format.shift(v.round()),
      min: -CalculationSettings.maxAdjustment.toDouble(),
      max: CalculationSettings.maxAdjustment.toDouble(),
      defaultValue: 0,
      onChanged: (v) => ref.change(
        (s) => s.copyWith(
          calculation: s.calculation.copyWith(
            adjustments: {...s.calculation.adjustments, prayer: v.round()},
          ),
        ),
      ),
    );
  }
}

/// How long a shadow begins Asr.
class AsrSchoolTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ChoiceTile<AsrMadhab>(
      label: l10n.madhab,
      hint: l10n.madhabHint,
      value: ref.watch(settingsProvider.select((s) => s.calculation.madhab)),
      options: {
        AsrMadhab.shafi: l10n.madhabShafi,
        AsrMadhab.hanafi: l10n.madhabHanafi,
      },
      onChanged: (m) => ref.change(
        (s) => s.copyWith(calculation: s.calculation.copyWith(madhab: m)),
      ),
    );
  }
}

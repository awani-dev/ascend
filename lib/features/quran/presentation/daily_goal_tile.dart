import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How many verses to read each day. At 0 there is no goal.
class DailyGoalTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    return SliderTile(
      label: l10n.dailyGoal,
      hint: l10n.dailyGoalHint,
      value: goal.toDouble(),
      format: (v) => v == 0
          ? l10n.noGoal
          : ref.formatter(context).digits(l10n.ayahCount(v.round())),
      min: 0,
      max: QuranSettings.maxDailyGoal.toDouble(),
      defaultValue: QuranSettings.defaultDailyGoal.toDouble(),
      onChanged: (v) => ref.change(
        (s) => s.copyWith(quran: s.quran.copyWith(dailyGoal: v.round())),
      ),
    );
  }
}

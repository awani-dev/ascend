import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/presentation/daily_goal_tile.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/zad/presentation/hifz_settings.dart';
import 'package:ascend/features/zad/presentation/pause_tile.dart';
import 'package:ascend/features/zad/presentation/zad_reminder_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The steps of a day, and how much of each.
class ZadSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final (withDhikr, isOnHome) = ref.watch(
      settingsProvider.select((s) => (s.zad.withDhikr, s.zad.isOnHome)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DailyGoalTile(),
        SettingSwitch(
          title: l10n.dhikrThird,
          subtitle: l10n.dhikrStep,
          value: withDhikr,
          onChanged: (v) =>
              ref.change((s) => s.copyWith(zad: s.zad.copyWith(withDhikr: v))),
        ),
        const SizedBox(height: 8),
        const HifzSettings(),
        const SizedBox(height: 4),
        const ZadReminderTile(),
        const SizedBox(height: 8),
        SettingSwitch(
          title: l10n.showOnHome,
          subtitle: l10n.showOnHomeHint,
          value: isOnHome,
          onChanged: (v) =>
              ref.change((s) => s.copyWith(zad: s.zad.copyWith(isOnHome: v))),
        ),
        const PauseTile(),
      ],
    );
  }
}

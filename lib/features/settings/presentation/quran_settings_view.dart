import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/goal_card.dart';
import 'package:ascend/features/quran/presentation/quran_text_settings.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/zad/presentation/hifz_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class QuranSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final quran = ref.watch(settingsProvider.select((s) => s.quran));
    void set(QuranSettings value) =>
        ref.change((s) => s.copyWith(quran: value));
    return SettingsColumn(
      children: [
        SettingsHeading(l10n.textAndPage),
        const QuranTextSettings(),
        SettingsHeading(l10n.dailyGoal),
        const DailyGoalTile(),
        SettingsHeading(l10n.memorize),
        const HifzSettings(),
        SettingsHeading(l10n.navQuran),
        SettingSwitch(
          title: l10n.keepAwake,
          subtitle: l10n.keepAwakeHint,
          value: quran.keepAwake,
          onChanged: (v) => set(quran.copyWith(keepAwake: v)),
        ),
        SettingSwitch(
          title: l10n.resumeReading,
          subtitle: l10n.resumeReadingHint,
          value: quran.resume,
          onChanged: (v) => set(quran.copyWith(resume: v)),
        ),
      ],
    );
  }
}

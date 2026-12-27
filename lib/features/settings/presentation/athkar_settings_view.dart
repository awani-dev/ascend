import 'package:ascend/core/controls/reset_page.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/notifications/presentation/reminders_off_notice.dart';
import 'package:ascend/features/notifications/presentation/timed_reminder_tile.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/settings/presentation/haptic_settings_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AthkarSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final athkar = ref.watch(settingsProvider.select((s) => s.athkar));
    void set(AthkarSettings value) =>
        ref.change((s) => s.copyWith(athkar: value));
    // On iPhone a tap opens the app where it was.
    final opensAthkar = ref.watch(servicesProvider).device.isAndroid;
    String arrivesAfter(String prayer) => [
      l10n.arrivesAfter(prayer),
      if (opensAthkar) l10n.tapOpensAthkar,
    ].join(' ');
    return SettingsColumn(
      children: [
        ChoiceTile<MorningEnd>(
          label: l10n.morningEnds,
          hint: l10n.morningEndsHint,
          value: athkar.morningEnd,
          options: {
            MorningEnd.sunrise: l10n.sunrise,
            MorningEnd.dhuhr: l10n.dhuhr,
            MorningEnd.asr: l10n.asr,
          },
          onChanged: (v) => set(athkar.copyWith(morningEnd: v)),
        ),
        ChoiceTile<EveningStart>(
          label: l10n.eveningStarts,
          value: athkar.eveningStart,
          options: {
            EveningStart.asr: l10n.asr,
            EveningStart.maghrib: l10n.maghrib,
          },
          onChanged: (v) => set(athkar.copyWith(eveningStart: v)),
        ),
        ChoiceTile<EveningEnd>(
          label: l10n.eveningEnds,
          hint: l10n.eveningHint,
          value: athkar.eveningEnd,
          options: {
            if (athkar.eveningStart == EveningStart.asr)
              EveningEnd.maghrib: l10n.maghrib,
            EveningEnd.isha: l10n.isha,
            EveningEnd.midnight: l10n.midnight,
          },
          onChanged: (v) => set(athkar.copyWith(eveningEnd: v)),
        ),
        SettingsHeading(l10n.reminders),
        const RemindersOffNotice(),
        TimedReminderTile(
          title: l10n.morningAthkar,
          hint: arrivesAfter(l10n.fajr),
          value: athkar.morningReminder,
          initial: const Minutes(20),
          max: const Minutes(180),
          onChanged: (v) => set(athkar.copyWith(morningReminder: () => v)),
        ),
        TimedReminderTile(
          title: l10n.eveningAthkar,
          hint: arrivesAfter(l10n.asr),
          value: athkar.eveningReminder,
          initial: const Minutes(20),
          max: const Minutes(180),
          onChanged: (v) => set(athkar.copyWith(eveningReminder: () => v)),
        ),
        Text(l10n.athkarSoundHint),
        SettingsHeading(l10n.textAndPage),
        const AthkarTextSettings(place: TextPlace.athkar),
        SettingsHeading(l10n.counter),
        const HapticSettingsView(),
        SettingSwitch(
          title: l10n.dailyReset,
          subtitle: athkar.dailyReset
              ? l10n.dailyResetHint
              : l10n.dailyResetOffHint,
          value: athkar.dailyReset,
          onChanged: (v) => set(athkar.copyWith(dailyReset: v)),
        ),
        const SettingsBreak(),
        ResetPage(
          (s, other) => s.copyWith(
            athkar: other.athkar,
            appearance: s.appearance
                .withWordsOf(other.appearance, TextPlace.athkar)
                .copyWith(
                  athkarFontSize: other.appearance.athkarFontSize,
                  belowSize: other.appearance.belowSize,
                  arabicFont: other.appearance.arabicFont,
                ),
          ),
        ),
      ],
    );
  }
}

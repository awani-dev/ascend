import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AthkarSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final athkar = ref.watch(settingsProvider.select((s) => s.athkar));
    void set(AthkarSettings value) =>
        ref.change((s) => s.copyWith(athkar: value));
    Widget reminder(
      String title,
      Minutes? value,
      ValueChanged<Minutes?> onChanged,
    ) => Column(
      children: [
        SettingSwitch(
          title: title,
          value: value != null,
          onChanged: (on) => onChanged(on ? const Minutes(20) : null),
        ),
        if (value != null)
          SliderTile(
            label: l10n.offset,
            value: value.value.toDouble(),
            format: (v) => format.minutes(v.round()),
            min: 0,
            max: 180,
            defaultValue: 20,
            onChanged: (v) => onChanged(Minutes(v.round())),
          ),
      ],
    );
    return SettingsColumn(
      children: [
        ChoiceTile<MorningEnd>(
          label: l10n.morningEnds,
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
        reminder(
          l10n.reminderAfter(l10n.fajr),
          athkar.morningReminder,
          (v) => set(athkar.copyWith(morningReminder: () => v)),
        ),
        reminder(
          l10n.reminderAfter(l10n.asr),
          athkar.eveningReminder,
          (v) => set(athkar.copyWith(eveningReminder: () => v)),
        ),
        SettingsHeading(l10n.textSize),
        const AthkarTextSettings(),
        SettingsHeading(l10n.counter),
        const HapticSettingsView(),
        SettingSwitch(
          title: l10n.dailyReset,
          subtitle: l10n.dailyResetHint,
          value: athkar.dailyReset,
          onChanged: (v) => set(athkar.copyWith(dailyReset: v)),
        ),
      ],
    );
  }
}

/// Al-Fatihah 2, from the Tanzil text.

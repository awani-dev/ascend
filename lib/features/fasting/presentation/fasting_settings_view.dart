import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FastingSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final fasting = ref.watch(settingsProvider.select((s) => s.fasting));
    final remindersOn = ref.watch(
      settingsProvider.select((s) => s.notifications.enabled),
    );
    void set(FastingSettings value) =>
        ref.change((s) => s.copyWith(fasting: value));
    Widget reminder({
      required String title,
      required Minutes? value,
      required Minutes initial,
      required ValueChanged<Minutes?> onChanged,
    }) => Column(
      children: [
        SettingSwitch(
          title: title,
          value: value != null,
          onChanged: (on) => onChanged(on ? initial : null),
        ),
        if (value != null)
          SliderTile(
            label: l10n.offset,
            value: value.value.toDouble(),
            format: (v) => format.minutes(v.round()),
            min: FastingSettings.minReminder.toDouble(),
            max: FastingSettings.maxReminder.toDouble(),
            defaultValue: initial.value.toDouble(),
            onChanged: (v) => onChanged(Minutes(v.round())),
          ),
      ],
    );
    const defaults = FastingSettings();
    return SettingsColumn(
      children: [
        SettingSwitch(
          title: l10n.askOnHome,
          subtitle: l10n.askOnHomeHint,
          value: fasting.askOnHome,
          onChanged: (v) => set(fasting.copyWith(askOnHome: v)),
        ),
        SettingsHeading(l10n.reminders),
        if (!remindersOn) Text(l10n.remindersOff),
        reminder(
          title: l10n.suhoorReminder,
          value: fasting.suhoorReminder,
          initial: defaults.suhoorReminder!,
          onChanged: (v) => set(fasting.copyWith(suhoorReminder: () => v)),
        ),
        reminder(
          title: l10n.iftarReminder,
          value: fasting.iftarReminder,
          initial: defaults.iftarReminder!,
          onChanged: (v) => set(fasting.copyWith(iftarReminder: () => v)),
        ),
        SettingSwitch(
          title: l10n.iftarNowReminder,
          value: fasting.remindAtIftar,
          onChanged: (v) => set(fasting.copyWith(remindAtIftar: v)),
        ),
        AlertTiles(
          delivery: fasting.delivery,
          vibration: fasting.vibration,
          soundId: fasting.soundId,
          onDelivery: (v) => set(fasting.copyWith(delivery: v)),
          onVibration: (v) => set(fasting.copyWith(vibration: v)),
          onSound: (id) => set(fasting.copyWith(soundId: id)),
        ),
        Text(l10n.fastingRemindersHint),
        SettingsHeading(l10n.fastingDays),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (day, label) in [
                (FastDay.ramadan, l10n.hijriMonth9),
                (FastDay.mondayThursday, l10n.fastMondayThursday),
                (FastDay.whiteDays, l10n.fastWhiteDays),
              ])
                FilterChip(
                  label: Text(label),
                  selected: fasting.days.contains(day),
                  onSelected: (on) => set(
                    fasting.copyWith(
                      days: on
                          ? {...fasting.days, day}
                          : fasting.days.difference({day}),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Text(l10n.fastingDaysHint),
      ],
    );
  }
}

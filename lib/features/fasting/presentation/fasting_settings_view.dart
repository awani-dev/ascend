import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_plan_screen.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/notifications/presentation/reminders_off_notice.dart';
import 'package:ascend/features/notifications/presentation/timed_reminder_tile.dart';
import 'package:ascend/features/prayer_times/domain/home_layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FastingSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fasting = ref.watch(settingsProvider.select((s) => s.fasting));
    void set(FastingSettings value) =>
        ref.change((s) => s.copyWith(fasting: value));
    const defaults = FastingSettings();
    return SettingsColumn(
      children: [
        const FastingPlanTile(padding: EdgeInsets.zero),
        SettingSwitch(
          title: l10n.askOnHome,
          subtitle: l10n.askOnHomeHint,
          value: fasting.askOnHome,
          onChanged: (v) {
            set(fasting.copyWith(askOnHome: v));
            // The card may have been hidden on home.
            if (v) {
              ref.change(
                (s) => s.copyWith(
                  home: s.home.withHidden(HomeCard.fasting, isHidden: false),
                ),
              );
            }
          },
        ),
        SettingsHeading(l10n.reminders),
        const RemindersOffNotice(),
        TimedReminderTile(
          title: l10n.suhoorReminder,
          value: fasting.suhoorReminder,
          initial: defaults.suhoorReminder!,
          min: const Minutes(FastingSettings.minReminder),
          max: const Minutes(FastingSettings.maxReminder),
          onChanged: (v) => set(fasting.copyWith(suhoorReminder: () => v)),
        ),
        TimedReminderTile(
          title: l10n.iftarReminder,
          value: fasting.iftarReminder,
          initial: defaults.iftarReminder!,
          min: const Minutes(FastingSettings.minReminder),
          max: const Minutes(FastingSettings.maxReminder),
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
      ],
    );
  }
}

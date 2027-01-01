import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DisplaySettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final display = ref.watch(settingsProvider.select((s) => s.display));
    void set(DisplaySettings value) =>
        ref.change((s) => s.copyWith(display: value));
    return SettingsColumn(
      children: [
        ChoiceTile<AppLanguage>(
          label: l10n.language,
          hint: l10n.languageHint,
          value: display.language,
          options: {for (final l in AppLanguage.values) l: l.nativeName},
          onChanged: (v) => set(display.copyWith(language: v)),
        ),
        ChoiceTile<ClockFormat>(
          label: l10n.clockFormat,
          note: l10n.showsTime(
            format.minuteOfDay(const MinuteOfDay(15 * 60 + 30)),
          ),
          value: display.clock,
          options: {
            ClockFormat.system: l10n.themeSystem,
            ClockFormat.twelveHours: l10n.use12Hour,
            ClockFormat.twentyFourHours: l10n.use24Hour,
          },
          onChanged: (v) => set(display.copyWith(clock: v)),
        ),
        SettingSwitch(
          title: l10n.arabicDigits,
          subtitle: '٠١٢٣٤٥٦٧٨٩',
          value: display.arabicDigits,
          onChanged: (v) => set(display.copyWith(arabicDigits: v)),
        ),
        ChoiceTile<int>(
          label: l10n.firstWeekday,
          hint: l10n.firstWeekdayHint,
          value: display.firstWeekday,
          options: {for (var d = 1; d <= 7; d++) d: format.weekdayLong(d)},
          onChanged: (v) => set(display.copyWith(firstWeekday: v)),
        ),
        SettingSwitch(
          title: l10n.otherTimes,
          subtitle: l10n.otherTimesHint,
          value: display.showsOtherTimes,
          onChanged: (isOn) {
            set(display.copyWith(showsOtherTimes: isOn));
            final notifications = ref.read(settingsProvider).notifications;
            if (!isOn &&
                notifications.enabled &&
                ExtraTime.values.any(notifications.hasReminder)) {
              ScaffoldMessenger.of(context).say(l10n.remindersStay);
            }
          },
        ),
      ],
    );
  }
}

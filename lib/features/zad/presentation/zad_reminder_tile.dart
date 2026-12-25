import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/reminders_off_notice.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _When { off, prayer, clock }

/// Whether and when to be reminded of what is due.
class ZadReminderTile extends ConsumerWidget {
  const new({super.key});

  /// Isha has the most quiet after it, and the evening its time.
  static const _firstPrayer = PrayerAnchor(Prayer.isha);
  static const _firstTime = ClockAnchor(MinuteOfDay(20 * 60));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final anchor = ref.watch(settingsProvider.select((s) => s.zad.reminder));
    final quiet = ref.watch(
      settingsProvider.select((s) => s.notifications.quietHours),
    );
    final schedule = ref.watch(prayerScheduleProvider);
    void set(AlarmAnchor? value) => ref.change(
      (s) => s.copyWith(zad: s.zad.copyWith(reminder: () => value)),
    );
    // Today's time stands for the days to come.
    final at = switch (anchor) {
      ClockAnchor(:final minute) => minute.value,
      PrayerAnchor(:final prayer) when schedule != null => switch (schedule
          .day(ref.watch(todayProvider))
          .valueOrNull?[prayer]) {
        final time? => _minuteOf(
          ref,
          time.add(ZadSettings.afterPrayer.duration),
          schedule.place.zoneId,
        ),
        null => null,
      },
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceTile<_When>(
          label: l10n.remindMe,
          hint: l10n.remindOnce,
          value: switch (anchor) {
            null => _When.off,
            ClockAnchor() => _When.clock,
            _ => _When.prayer,
          },
          options: {
            _When.off: l10n.off,
            // Without a city there are no prayer times to follow.
            if (schedule != null || anchor is PrayerAnchor)
              _When.prayer: l10n.remindAfterPrayer,
            _When.clock: l10n.remindAtTime,
          },
          onChanged: (when) => set(switch (when) {
            _When.off => null,
            _When.prayer => anchor is PrayerAnchor ? anchor : _firstPrayer,
            _When.clock => anchor is ClockAnchor ? anchor : _firstTime,
          }),
        ),
        if (anchor is PrayerAnchor) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final prayer in Prayer.obligatory)
                ChoiceChip(
                  label: Text(format.prayer(prayer)),
                  selected: prayer == anchor.prayer,
                  onSelected: (_) => set(PrayerAnchor(prayer)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          HintText(
            l10n.afterTime(
              format.minutes(ZadSettings.afterPrayer.value),
              format.prayer(anchor.prayer),
            ),
          ),
        ],
        if (anchor case ClockAnchor(:final minute))
          TimeTile(
            label: l10n.remindAtTime,
            value: minute,
            onChanged: (value) => set(ClockAnchor(value)),
          ),
        if (at != null && (quiet?.contains(at) ?? false)) ...[
          const SizedBox(height: 4),
          HintText(l10n.remindQuiet),
        ],
        if (anchor != null) const RemindersOffNotice(),
      ],
    );
  }

  static int _minuteOf(WidgetRef ref, DateTime at, String zoneId) {
    final wall = ref.watch(servicesProvider).zones.wallClock(at, zoneId);
    return wall.hour * 60 + wall.minute;
  }
}

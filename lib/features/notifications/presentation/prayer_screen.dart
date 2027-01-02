import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/presentation/iqama_tile.dart';
import 'package:ascend/features/notifications/presentation/reminder_rows.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:ascend/features/notifications/presentation/reminders_off_notice.dart';
import 'package:ascend/features/notifications/presentation/silence_tile.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/settings/presentation/calculation_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_link.dart';
import 'package:ascend/features/settings/presentation/settings_section.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Everything about one prayer in one place: its time, its reminders, the iqama
/// and the silence during it. The name `all` has only the reminders.
class PrayerScreen extends ConsumerWidget {
  const new(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final subject = reminderSubject(name, settings, ref.formatter(context));
    final isJumuah = name == jumuahName;
    final isAbsent = isJumuah && !settings.hasJumuah;
    final prayer = subject.prayer;
    final isSunrise = subject.extra == ExtraTime.sunrise;
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    return ScrollPage(
      title: subject.title,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (name != allPrayers) _NextTime(name),
            if (!isAbsent) const RemindersOffNotice(),
            SettingsColumn(
              children: [
                if (isJumuah)
                  SettingSwitch(
                    title: l10n.hasJumuah,
                    subtitle: l10n.hasJumuahHint,
                    value: settings.hasJumuah,
                    onChanged: (v) => ref.change(
                      (s) => s.copyWith(
                        notifications: s.notifications.copyWith(hasJumuah: v),
                      ),
                    ),
                  ),
                if (!isAbsent) ...[
                  if (isJumuah) const SettingsBreak(),
                  ...reminderRows(context, ref, name),
                  if (prayer != null) ...[
                    const SettingsBreak(),
                    if (isJumuah) const SermonTile() else IqamaTile(prayer),
                    if (isAndroid) SilenceTile(prayer, isJumuah: isJumuah),
                  ],
                  if ((prayer != null && !isJumuah) || isSunrise) ...[
                    const SettingsBreak(),
                    AdjustmentTile(
                      prayer ?? Prayer.sunrise,
                      label: l10n.adjustTime,
                    ),
                    if (prayer == Prayer.asr) const AsrSchoolTile(),
                    SettingsLink(
                      title: l10n.calculation,
                      section: SettingsSection.calculation,
                    ),
                  ],
                  if (prayer == Prayer.dhuhr && !isJumuah) ...[
                    const SettingsBreak(),
                    SettingRow(
                      label: l10n.jumuah,
                      opensPage: true,
                      onTap: () =>
                          unawaited(context.push('/prayer/$jumuahName')),
                    ),
                  ],
                  if (subject.follows case final follows?
                      when subject.isOwn) ...[
                    const SettingsBreak(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.useRuleOf(follows)),
                      trailing: const Icon(Icons.restart_alt_outlined),
                      onTap: () => ref.change(
                        (s) => s.copyWith(notifications: subject.change(null)),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// When it is the next time, as large as in the alarm editor.
class _NextTime extends ConsumerWidget {
  const new(this.name);
  final String name;

  /// The next day with this time, which for Jumu'ah is a Friday.
  ({PrayerDay day, DateTime at})? _next(
    PrayerSchedule schedule,
    NotificationSettings settings,
    ReminderSubject subject,
    DateTime now,
  ) {
    final today = schedule.dateAt(now);
    // The night of yesterday still goes on after midnight.
    for (var i = -1; i <= 7; i++) {
      final date = today.addDays(i);
      final day = schedule.day(date).valueOrNull;
      final prayer = subject.prayer;
      if (day == null) continue;
      if (prayer == Prayer.dhuhr &&
          (name == jumuahName
              ? date.weekday != DateTime.friday
              : settings.isJumuah(Prayer.dhuhr, date))) {
        continue;
      }
      final at = prayer == null ? day.extra(subject.extra!) : day[prayer];
      if (at != null && at.isAfter(now)) return (day: day, at: at);
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(prayerScheduleProvider);
    if (schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final subject = reminderSubject(name, settings, format);
    final now = ref.watch(nowProvider);
    final next = _next(schedule, settings, subject, now);
    if (next == null) return const SizedBox.shrink();
    final (:day, :at) = next;
    final zone = schedule.place.zoneId;
    final date = schedule.dateAt(at);
    final daysAway = date.differenceInDays(schedule.dateAt(now));
    final congregation = switch (subject.prayer) {
      final prayer? => settings.congregation(prayer, day, schedule),
      null => null,
    };
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final quiet = text.bodyMedium?.copyWith(color: colors.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: MergeSemantics(
        child: Column(
          children: [
            Text(
              format.time(at, zone),
              style: titleStyle(text.displaySmall)
                  ?.copyWith(color: colors.primary),
            ),
            Text(
              [
                // Nobody counts 95 hours.
                if (daysAway > 1) ...[
                  format.shortDate(date),
                  format.digits(l10n.inDays(daysAway)),
                ] else ...[
                  l10n.inDays(daysAway),
                  l10n.inTime(
                    format.shortDuration(at.difference(now).startedMinutes),
                  ),
                ],
              ].join(' · '),
              style: quiet,
              textAlign: TextAlign.center,
            ),
            if (congregation != null)
              Text(
                name == jumuahName
                    ? l10n.sermonAt(format.time(congregation, zone))
                    : l10n.iqamaAt(format.time(congregation, zone)),
                style: text.titleMedium,
              ),
          ],
        ),
      ),
    );
  }
}

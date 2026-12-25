import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/presentation/notification_previews.dart';
import 'package:ascend/features/notifications/presentation/reminder_rule_tile.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Reminders for times that are no prayers.
class OtherTimesView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    final format = ref.formatter(context);
    return SettingsColumn(
      children: [
        for (final time in ExtraTime.values)
          ReminderRuleTile(
            title: format.extra(time),
            atTime: l10n.atTimeOf(format.extra(time)),
            rule: settings.extraRule(time),
            hasAdhan: false,
            onChanged: (rule) => set(
              settings.copyWith(extras: {...settings.extras, time: rule}),
            ),
          ),
        Text(l10n.duhaHint),
      ],
    );
  }
}

/// The hours in which no reminder sounds.
class QuietHoursView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    return SettingsColumn(
      children: [
        Text(l10n.quietHoursHint),
        SettingSwitch(
          title: l10n.quietHours,
          value: settings.quietHours != null,
          onChanged: (on) => set(
            settings.copyWith(
              quietHours: () => on
                  ? (
                      start: const MinuteOfDay(23 * 60),
                      end: const MinuteOfDay(4 * 60),
                    )
                  : null,
            ),
          ),
        ),
        if (settings.quietHours case (:final start, :final end)) ...[
          TimeTile(
            label: l10n.from,
            value: start,
            onChanged: (v) =>
                set(settings.copyWith(quietHours: () => (start: v, end: end))),
          ),
          TimeTile(
            label: l10n.to,
            value: end,
            onChanged: (v) => set(
              settings.copyWith(quietHours: () => (start: start, end: v)),
            ),
          ),
        ],
      ],
    );
  }
}

/// The notification that stays and counts down to the next prayer.
class CountdownSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    final persistent = settings.persistent;
    void setPersistent(PersistentSettings value) =>
        set(settings.copyWith(persistent: value));
    return SettingsColumn(
      children: [
        Text(isAndroid ? l10n.persistentAndroidHint : l10n.persistentIosHint),
        SettingSwitch(
          title: isAndroid ? l10n.showPersistent : l10n.showLiveActivity,
          value: persistent.enabled,
          onChanged: (v) => setPersistent(persistent.copyWith(enabled: v)),
        ),
        if (isAndroid && persistent.enabled) ...[
          const CountdownPreview(),
          SettingSwitch(
            title: l10n.showCountdown,
            subtitle: l10n.timeLeftHint,
            value: persistent.showCountdown,
            onChanged: (v) =>
                setPersistent(persistent.copyWith(showCountdown: v)),
          ),
          SettingSwitch(
            title: l10n.iftarCountdown,
            subtitle: l10n.iftarCountdownHint,
            value: persistent.showFasting,
            onChanged: (v) =>
                setPersistent(persistent.copyWith(showFasting: v)),
          ),
          SettingSwitch(
            title: l10n.showHijriDate,
            value: persistent.showHijri,
            onChanged: (v) => setPersistent(persistent.copyWith(showHijri: v)),
          ),
          if (persistent.showHijri)
            SettingSwitch(
              title: l10n.showMoon,
              value: persistent.showMoon,
              onChanged: (v) => setPersistent(persistent.copyWith(showMoon: v)),
            ),
          SettingSwitch(
            title: l10n.showCity,
            value: persistent.showPlace,
            onChanged: (v) => setPersistent(persistent.copyWith(showPlace: v)),
          ),
          SettingSwitch(
            title: l10n.showAllPrayers,
            subtitle: l10n.expandHint,
            value: persistent.expanded,
            onChanged: (v) => setPersistent(persistent.copyWith(expanded: v)),
          ),
          if (persistent.expanded)
            SettingSwitch(
              title: l10n.showSunrise,
              value: persistent.showSunrise,
              onChanged: (v) =>
                  setPersistent(persistent.copyWith(showSunrise: v)),
            ),
          SettingSwitch(
            title: l10n.showOnLockScreen,
            value: persistent.showOnLockScreen,
            onChanged: (v) =>
                setPersistent(persistent.copyWith(showOnLockScreen: v)),
          ),
        ],
      ],
    );
  }
}

/// What a reminder shows, with its icon and colour.
class ReminderLookView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    final format = ref.formatter(context);
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    final look = settings.look;
    void setLook(ReminderLook value) => set(settings.copyWith(look: value));
    return SettingsColumn(
      children: [
        if (isAndroid) const ReminderPreview(),
        if (isAndroid)
          SettingSwitch(
            title: l10n.showCountdown,
            subtitle: l10n.reminderCountdownHint,
            value: look.countdown,
            onChanged: (v) => setLook(look.copyWith(countdown: v)),
          ),
        SettingSwitch(
          title: l10n.showHijriDate,
          value: look.showHijri,
          onChanged: (v) => setLook(look.copyWith(showHijri: v)),
        ),
        SettingSwitch(
          title: l10n.showCity,
          value: look.showPlace,
          onChanged: (v) => setLook(look.copyWith(showPlace: v)),
        ),
        if (isAndroid) ...[
          SettingSwitch(
            title: l10n.popUp,
            subtitle: l10n.popUpHint,
            value: look.popUp,
            onChanged: (v) => setLook(look.copyWith(popUp: v)),
          ),
          SettingSwitch(
            title: l10n.showOnLockScreen,
            value: look.onLockScreen,
            onChanged: (v) => setLook(look.copyWith(onLockScreen: v)),
          ),
          SliderTile(
            label: l10n.removeAfter,
            hint: l10n.removeAfterHint,
            value: look.minutes.toDouble(),
            format: (v) =>
                v == 0 ? l10n.keepUntilDismissed : format.minutes(v.round()),
            min: 0,
            max: ReminderLook.maxMinutes.toDouble(),
            step: 5,
            defaultValue: 0,
            onChanged: (v) => setLook(look.copyWith(minutes: v.round())),
          ),
          SettingsHeading(l10n.appearance),
          ChoiceTile<NotificationIcon>(
            label: l10n.notificationIcon,
            value: settings.icon,
            options: {
              NotificationIcon.moon: l10n.iconMoon,
              NotificationIcon.prayer: l10n.iconPrayer,
              NotificationIcon.app: l10n.iconSymbol,
            },
            onChanged: (v) => set(settings.copyWith(icon: v)),
          ),
          ChoiceTile<NotificationColor>(
            label: l10n.notificationColor,
            value: settings.color,
            options: {
              NotificationColor.amber: l10n.colorAmber,
              NotificationColor.accent: l10n.accentColor,
              NotificationColor.neutral: l10n.colorNeutral,
            },
            onChanged: (v) => set(settings.copyWith(color: v)),
          ),
          Text(l10n.notificationTextHint),
          const _TryButton(),
        ],
      ],
    );
  }
}

/// Shows a reminder for the next prayer now, with the current choices.
class _TryButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(prayerPositionProvider)?.next;
    if (next == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: FilledButton.tonalIcon(
        icon: const Icon(Icons.notifications_active_outlined),
        label: Text(l10n.tryNotification),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final services = ref.read(servicesProvider);
          final hijri = ref.read(hijriTodayProvider);
          if (!await services.device.requestNotifications()) {
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.notificationsBlocked)),
            );
            return;
          }
          // The phone draws it with the stored choices, so store them first.
          await ref.read(replanProvider.notifier).runNow();
          final settings = await services.settings.load();
          final now = services.clock.nowUtc();
          await services.scheduler.showNow(
            PlannedReminder.sample(
              prayer: next.prayer,
              prayerAt: next.at,
              now: now,
              settings: settings.notifications,
            ),
            hijri,
            settings,
          );
        },
      ),
    );
  }
}

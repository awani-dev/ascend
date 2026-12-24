import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/notifications/presentation/notification_previews.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/number_dialog.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NotificationSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final device = ref.watch(servicesProvider).device;
    final isAndroid = device.isAndroid;
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    final persistent = settings.persistent;
    void setPersistent(PersistentSettings value) =>
        set(settings.copyWith(persistent: value));
    final (offersAdhan, custom) = ref.watch(
      settingsProvider.select((s) => (s.offersAdhan, s.customSounds)),
    );
    final look = settings.look;
    void setLook(ReminderLook value) => set(settings.copyWith(look: value));

    return SettingsColumn(
      children: [
        SettingSwitch(
          title: l10n.allowReminders,
          subtitle: settings.enabled
              ? l10n.remindersOnHint
              : l10n.remindersOffHint,
          value: settings.enabled,
          onChanged: (v) => set(settings.copyWith(enabled: v)),
        ),
        // On iPhone the system alone decides about vibration.
        if (isAndroid && (ref.watch(canVibrateProvider).value ?? true))
          SettingSwitch(
            title: l10n.deliveryVibrate,
            subtitle: l10n.vibrateOnlyHint,
            value: settings.vibrateOnly,
            onChanged: (v) {
              set(settings.copyWith(vibrateOnly: v));
              if (v) {
                unawaited(
                  device.previewVibration(settings.defaults.vibration.orNormal),
                );
              }
            },
          ),
        SettingsHeading(l10n.dndPrayers),
        _RuleTile(
          title: l10n.defaultForAll,
          rule: settings.defaults,
          onChanged: (rule) => set(settings.copyWith(defaults: rule)),
        ),
        for (final prayer in Prayer.obligatory)
          _RuleTile(
            title: format.prayer(prayer),
            rule: settings.ruleFor(prayer),
            isOverride: settings.overrides.containsKey(prayer),
            onChanged: (rule) => set(
              settings.copyWith(
                overrides: {...settings.overrides, prayer: rule},
              ),
            ),
            onReset: () => set(
              settings.copyWith(
                overrides: {
                  for (final e in settings.overrides.entries)
                    if (e.key != prayer) e.key: e.value,
                },
              ),
            ),
          ),
        SettingsHeading(l10n.otherTimes),
        for (final time in ExtraTime.values)
          _RuleTile(
            title: format.extra(time),
            atTime: l10n.atTimeOf(format.extra(time)),
            rule: settings.extraRule(time),
            hasAdhan: false,
            onChanged: (rule) => set(
              settings.copyWith(extras: {...settings.extras, time: rule}),
            ),
          ),
        Text(l10n.duhaHint),
        SettingsHeading(l10n.quietHours),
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
        if (offersAdhan)
          SettingSwitch(
            title: l10n.silenceAdhan,
            subtitle: l10n.silenceAdhanHint,
            value: settings.silenceAdhan,
            onChanged: (v) => set(settings.copyWith(silenceAdhan: v)),
          ),
        SettingsHeading(l10n.persistentNotification),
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
        SettingsHeading(l10n.reminderLook),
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
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.phoneNotificationSettings),
            subtitle: Text(l10n.phoneNotificationSettingsHint),
            trailing: const Icon(Icons.open_in_new_outlined),
            onTap: () => unawaited(
              device.openSettings(SystemSettingsTarget.notifications),
            ),
          ),
          if (offersAdhan) ...[
            SettingsHeading(l10n.sound),
            VolumeTile(
              label: l10n.adhanVolume,
              hint: format.digits(l10n.ownSoundsHint),
              value: settings.adhanVolume,
              min: NotificationSettings.minAdhanVolume,
              soundId: custom.containsKey(settings.defaults.soundId)
                  ? settings.defaults.soundId
                  : custom.keys.firstOrNull ?? 'adhan',
              onChanged: (v) => set(settings.copyWith(adhanVolume: v)),
            ),
          ],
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

class _RuleTile extends ConsumerWidget {
  const new({
    required this.title,
    required this.rule,
    required this.onChanged,
    this.isOverride = false,
    this.hasAdhan = true,
    this.atTime,
    this.onReset,
  });

  final String title;

  /// Names the moment itself, unless it is a prayer.
  final String? atTime;
  final ReminderRule rule;
  final bool isOverride;

  /// False for times that no adhan announces.
  final bool hasAdhan;
  final ValueChanged<ReminderRule> onChanged;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final atTime = this.atTime ?? l10n.atTime;
    String minutes(int count) => format.digits(l10n.minutesShort(count));
    final summary = [
      if (!rule.enabled)
        l10n.off
      else ...[
        for (final m in rule.before.toList()..sort((a, b) => b - a))
          l10n.offsetBefore(minutes(m)),
        if (rule.atTime) atTime,
        for (final m in rule.after.toList()..sort())
          l10n.offsetAfter(minutes(m)),
      ],
    ].join(' · ');
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      shape: const Border(),
      title: Text(title),
      subtitle: Text(
        onReset != null && !isOverride ? l10n.usesDefault : summary,
      ),
      children: [
        SettingSwitch(
          title: l10n.enabled,
          value: rule.enabled,
          onChanged: (v) => onChanged(rule.copyWith(enabled: v)),
        ),
        if (rule.enabled) ...[
          _Offsets(
            label: l10n.before,
            values: rule.before,
            onChanged: (v) => onChanged(rule.copyWith(before: v)),
          ),
          SettingSwitch(
            title: atTime,
            value: rule.atTime,
            onChanged: (v) => onChanged(rule.copyWith(atTime: v)),
          ),
          _Offsets(
            label: l10n.after,
            values: rule.after,
            onChanged: (v) => onChanged(rule.copyWith(after: v)),
          ),
          AlertTiles(
            delivery: rule.delivery,
            vibration: rule.vibration,
            soundId: rule.soundId,
            hasAdhan: hasAdhan,
            onDelivery: (v) => onChanged(rule.copyWith(delivery: v)),
            onVibration: (v) => onChanged(rule.copyWith(vibration: v)),
            onSound: (id) => onChanged(rule.copyWith(soundId: id)),
          ),
        ],
        if (isOverride)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onReset, child: Text(l10n.useDefault)),
          ),
      ],
    );
  }
}

class _Offsets extends ConsumerWidget {
  const new({
    required this.label,
    required this.values,
    required this.onChanged,
  });

  static const _choices = [5, 10, 15, 20, 30, 45, 60];

  final String label;
  final Set<int> values;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final minutes in {..._choices, ...values}.toList()..sort())
              FilterChip(
                label: Text(format.minutes(minutes)),
                showCheckmark: false,
                selected: values.contains(minutes),
                onSelected: (on) => onChanged(
                  on ? {...values, minutes} : values.difference({minutes}),
                ),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_outlined),
              label: Text(context.l10n.custom),
              onPressed: () async {
                final minutes = await askNumber(
                  context,
                  title: label,
                  unit: context.l10n.minutesUnit,
                  value: 25,
                  min: 1,
                  max: ReminderRule.maxOffset,
                );
                if (minutes != null) onChanged({...values, minutes});
              },
            ),
          ],
        ),
      ],
    );
  }
}

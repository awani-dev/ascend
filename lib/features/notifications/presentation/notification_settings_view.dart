import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/haptic_player.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/presentation/reminder_rule_tile.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/settings_link.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Which reminders arrive and how. What is needed less often has pages of its
/// own, each with its state in the row that leads there.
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
    final (offersAdhan, custom) = ref.watch(
      settingsProvider.select((s) => (s.offersAdhan, s.customSounds)),
    );
    final look = settings.look;
    final otherTimes = [
      for (final time in ExtraTime.values)
        if (settings.hasReminder(time)) format.extra(time),
    ];
    final shown = [
      if (isAndroid && look.countdown) l10n.showCountdown,
      if (look.showHijri) l10n.showHijriDate,
      if (look.showPlace) l10n.showCity,
    ];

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
        ReminderRuleTile(
          title: l10n.defaultForAll,
          rule: settings.defaults,
          onChanged: (rule) => set(settings.copyWith(defaults: rule)),
        ),
        for (final prayer in Prayer.obligatory)
          _PrayerRule(prayer, settings: settings, onChanged: set),
        const SettingsBreak(),
        SettingsLink(
          title: l10n.otherTimes,
          value: otherTimes.isEmpty ? l10n.off : otherTimes.join(' · '),
          section: SettingsSection.otherTimes,
        ),
        SettingsLink(
          title: l10n.quietHours,
          value: switch (settings.quietHours) {
            (:final start, :final end) =>
              '${format.minuteOfDay(start)} – ${format.minuteOfDay(end)}',
            null => l10n.off,
          },
          section: SettingsSection.quietHours,
        ),
        SettingsLink(
          title: l10n.persistentNotification,
          value: settings.persistent.enabled ? l10n.on : l10n.off,
          section: SettingsSection.countdown,
        ),
        SettingsLink(
          title: l10n.reminderLook,
          value: shown.isEmpty ? null : shown.join(' · '),
          section: SettingsSection.reminderLook,
        ),
        if (offersAdhan) ...[
          SettingsHeading(l10n.sound),
          SettingSwitch(
            title: l10n.silenceAdhan,
            subtitle: l10n.silenceAdhanHint,
            value: settings.silenceAdhan,
            onChanged: (v) => set(settings.copyWith(silenceAdhan: v)),
          ),
          if (isAndroid)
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
        if (isAndroid) ...[
          const SettingsBreak(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.phoneNotificationSettings),
            subtitle: Text(l10n.phoneNotificationSettingsHint),
            trailing: const Icon(Icons.open_in_new_outlined),
            onTap: () => unawaited(
              device.openSettings(SystemSettingsTarget.notifications),
            ),
          ),
        ],
      ],
    );
  }
}

/// How one prayer differs from the rule for all.
class _PrayerRule extends ConsumerWidget {
  const new(this.prayer, {required this.settings, required this.onChanged});

  final Prayer prayer;
  final NotificationSettings settings;
  final ValueChanged<NotificationSettings> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ReminderRuleTile(
    title: ref.formatter(context).prayer(prayer),
    rule: settings.ruleFor(prayer),
    isOverride: settings.overrides.containsKey(prayer),
    onChanged: (rule) => onChanged(
      settings.copyWith(overrides: {...settings.overrides, prayer: rule}),
    ),
    onReset: () => onChanged(
      settings.copyWith(
        overrides: {
          for (final e in settings.overrides.entries)
            if (e.key != prayer) e.key: e.value,
        },
      ),
    ),
  );
}

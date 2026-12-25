import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:material_ui/material_ui.dart';

/// What is in the way, and what it leads to if the title does not say it.
typedef DeliveryProblem = ({IconData icon, String title, String? why});

/// What keeps reminders from arriving in time. Null while the phone reports
/// nothing.
DeliveryProblem? reminderProblem(
  AppLocalizations l10n,
  DeviceStatus status, {
  required bool isAndroid,
}) => !status.notifications
    ? (
        icon: Icons.notifications_off_outlined,
        title: l10n.notificationsBlocked,
        why: l10n.permissionNotificationsWhy,
      )
    : isAndroid && !status.exactAlarms
    ? (
        icon: Icons.alarm_off_outlined,
        title: l10n.permissionExactWhy,
        why: null,
      )
    : null;

/// What keeps an alarm from being heard or seen, the worst first.
DeliveryProblem? alarmProblem(
  AppLocalizations l10n,
  DeviceStatus status, {
  required bool isAndroid,
}) {
  final shared = reminderProblem(l10n, status, isAndroid: isAndroid);
  if (!isAndroid || !status.notifications) return shared;
  if (status.alarmVolumeLow) {
    return (
      icon: Icons.volume_off_outlined,
      title: l10n.alarmVolumeLow,
      why: l10n.alarmVolumeLowWhy,
    );
  }
  if (status.alarmsSilenced) {
    return (
      icon: Icons.do_not_disturb_on_outlined,
      title: l10n.alarmsSilenced,
      why: l10n.alarmsSilencedWhy,
    );
  }
  if (shared != null) return shared;
  if (status.alarmScreenBlocked || !status.fullScreen) {
    return (
      icon: Icons.screen_lock_portrait_outlined,
      title: l10n.alarmScreenBlockedWhy,
      why: null,
    );
  }
  return null;
}

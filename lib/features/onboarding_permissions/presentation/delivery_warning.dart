import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shown only while something keeps reminders or alarms from arriving, with
/// the way to fix it.
class DeliveryWarning extends ConsumerStatefulWidget {
  const new({this.onlyAlarms = false, super.key});

  /// For the page of the alarms, which has nothing to do with reminders.
  final bool onlyAlarms;

  @override
  ConsumerState<DeliveryWarning> createState() => _DeliveryWarningState();
}

class _DeliveryWarningState extends ConsumerState<DeliveryWarning> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // It may have been fixed, or blocked, in the phone's settings.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(deviceStatusProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(deviceStatusProvider).value;
    final hasReminders = ref.watch(
      settingsProvider.select((s) => s.notifications.enabled),
    );
    final hasAlarms =
        ref.watch(alarmsProvider).value?.any((alarm) => alarm.enabled) ?? false;
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    final hasFailed = ref.watch(planFailedProvider);
    final (icon, text) = switch (status) {
      _ when hasFailed => (Icons.sync_problem_outlined, l10n.planFailed),
      final s? when !s.notifications => (
        Icons.notifications_off_outlined,
        l10n.notificationsBlocked,
      ),
      final s? when isAndroid && !s.exactAlarms => (
        Icons.alarm_off_outlined,
        l10n.permissionExactWhy,
      ),
      _ => (null, ''),
    };
    final isAwaited = hasAlarms || (hasReminders && !widget.onlyAlarms);
    if (icon == null || !(hasFailed || isAwaited)) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: colors.errorContainer,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          textColor: colors.onErrorContainer,
          iconColor: colors.onErrorContainer,
          leading: Icon(icon),
          title: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: hasFailed ? Text(l10n.planFailedHint) : null,
          trailing: Icon(
            hasFailed ? Icons.refresh_outlined : Icons.chevron_right_outlined,
          ),
          onTap: () async {
            if (hasFailed) {
              await ref.read(replanProvider.notifier).runNow();
              return;
            }
            await context.push('/reliability');
            if (mounted) ref.invalidate(deviceStatusProvider);
          },
        ),
      ),
    );
  }
}

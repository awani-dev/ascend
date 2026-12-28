import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/alarm_problem.dart';
import 'package:ascend/features/onboarding_permissions/presentation/device_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What keeps reminders or alarms from arriving, if anything does.
({IconData icon, String title, String? why})? deliveryProblem(
  BuildContext context,
  WidgetRef ref, {
  bool onlyAlarms = false,
}) {
  final l10n = context.l10n;
  final status = ref.watch(deviceStatusProvider).value;
  final hasReminders = ref.watch(
    settingsProvider.select((s) => s.notifications.enabled),
  );
  final hasAlarms =
      ref.watch(alarmsProvider).value?.any((alarm) => alarm.enabled) ?? false;
  final isAndroid = ref.watch(servicesProvider).device.isAndroid;
  final hasFailed = ref.watch(planFailedProvider);
  return hasFailed
      ? (
          icon: Icons.sync_problem_outlined,
          title: l10n.planFailed,
          why: l10n.planFailedHint,
        )
      : status == null
      ? null
      : onlyAlarms
      ? (hasAlarms ? alarmProblem(l10n, status, isAndroid: isAndroid) : null)
      : !hasAlarms && !hasReminders
      ? null
      : reminderProblem(l10n, status, isAndroid: isAndroid);
}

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
    final hasFailed = ref.watch(planFailedProvider);
    final problem = deliveryProblem(
      context,
      ref,
      onlyAlarms: widget.onlyAlarms,
    );
    if (problem == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: colors.errorContainer,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          textColor: colors.onErrorContainer,
          iconColor: colors.onErrorContainer,
          leading: Icon(problem.icon),
          title: Text(
            problem.title,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          subtitle: problem.why == null ? null : Text(problem.why!),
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

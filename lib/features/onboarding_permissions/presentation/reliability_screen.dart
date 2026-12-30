import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/onboarding_permissions/presentation/trigger_label.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final pendingTriggersProvider =
    FutureProvider.autoDispose<List<PendingTrigger>>((ref) {
      // A finished re-plan changes what is scheduled.
      ref.watch(replanProvider);
      return ref.watch(servicesProvider).device.pending();
    });

/// Permission status, a manual re-plan, and what the system has scheduled.
class ReliabilityScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final zone = ref.watch(settingsProvider.select((s) => s.place?.zoneId));
    final zones = ref.watch(servicesProvider).zones;
    final loaded = ref.watch(pendingTriggersProvider);
    final pending = loaded.value ?? const [];
    final alarms = ref.watch(alarmsProvider).value ?? const [];
    final AppServices(:device, :log) = ref.watch(servicesProvider);
    return ScrollPage(
      title: l10n.reliability,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SettingsColumn(
              children: [
                Text(
                  device.isAndroid
                      ? l10n.reliabilityAndroid
                      : l10n.reliabilityIos,
                ),
                SettingsHeading(l10n.permissions),
                const PermissionList(),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final report = await ref
                        .read(replanProvider.notifier)
                        .runNow();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          report == null
                              ? l10n.planFailed
                              : format.digits(
                                  l10n.rescheduled(
                                    report.reminders,
                                    report.alarms,
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.refresh_outlined),
                  label: Text(l10n.rescheduleNow),
                ),
                Text(l10n.rescheduleHint),
                SettingsHeading(l10n.diagnostics),
                if (!loaded.hasValue)
                  Unread.row(
                    hasFailed: loaded.hasError,
                    onRetry: () => ref.invalidate(pendingTriggersProvider),
                  )
                else if (pending.isEmpty)
                  Text(l10n.nothingScheduled)
                else
                  Text(format.digits(l10n.scheduledCount(pending.length))),
                for (final trigger in pending.take(40))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: 48,
                    leading: switch (trigger.kind) {
                      PendingKind.reminder => const IconBadge(
                        Icons.notifications_outlined,
                        hue: Hue.amber,
                      ),
                      PendingKind.alarm => const IconBadge(
                        Icons.alarm_outlined,
                        hue: Hue.orange,
                      ),
                      PendingKind.snooze => const IconBadge(
                        Icons.snooze_outlined,
                        hue: Hue.violet,
                      ),
                      PendingKind.refresh => const IconBadge(
                        Icons.sync_outlined,
                        hue: Hue.blue,
                      ),
                      PendingKind.silence => const IconBadge(
                        Icons.do_not_disturb_on_outlined,
                        hue: Hue.violet,
                      ),
                    },
                    title: Text(
                      [
                        format.shortDate(
                          zones.dateAt(trigger.at, zone ?? 'UTC'),
                        ),
                        format.time(trigger.at, zone ?? 'UTC'),
                      ].join(', '),
                    ),
                    subtitle: Text(triggerLabel(trigger, format, alarms)),
                  ),
                if (log.read() case final text when text.isNotEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.share_outlined),
                    title: Text(l10n.errorLog),
                    subtitle: Text(l10n.errorLogHint),
                    onTap: () => unawaited(shareText(text)),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final deviceStatusProvider = FutureProvider.autoDispose<DeviceStatus>(
  (ref) => ref.watch(servicesProvider).device.status(),
);

/// Every permission, why it matters, and a button that fixes it.
class PermissionList extends ConsumerStatefulWidget {
  const new({this.onlyDoNotDisturb = false, super.key});

  /// Shows just the access that prayer Do Not Disturb needs.
  final bool onlyDoNotDisturb;

  @override
  ConsumerState<PermissionList> createState() => _PermissionListState();
}

class _PermissionListState extends ConsumerState<PermissionList> {
  late final AppLifecycleListener _lifecycle;

  /// Phone makers known to stop background apps (dontkillmyapp.com).
  static const _aggressive = {
    'xiaomi',
    'redmi',
    'poco',
    'huawei',
    'honor',
    'oppo',
    'realme',
    'vivo',
    'samsung',
    'oneplus',
  };

  @override
  void initState() {
    super.initState();
    // The user comes back here from system settings.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    ref
      ..invalidate(deviceStatusProvider)
      ..read(replanProvider.notifier).request();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final device = ref.watch(servicesProvider).device;
    final status = ref.watch(deviceStatusProvider).value;
    if (status == null) return const SizedBox.shrink();
    Future<void> open(SettingsScreen screen) => device.openSettings(screen);
    final maker = status.manufacturer;
    final usesDnd = ref.watch(
      settingsProvider.select((s) => s.doNotDisturb.enabled),
    );
    final doNotDisturb = _PermissionTile(
      title: l10n.permissionDnd,
      reason: l10n.permissionDndWhy,
      granted: status.doNotDisturb,
      onFix: () => open(SettingsScreen.doNotDisturb),
    );
    if (widget.onlyDoNotDisturb) return doNotDisturb;
    return Column(
      children: [
        _PermissionTile(
          title: l10n.permissionNotifications,
          reason: l10n.permissionNotificationsWhy,
          granted: status.notifications,
          onFix: () async {
            if (!await device.requestNotifications()) {
              await open(SettingsScreen.notifications);
            }
            _refresh();
          },
        ),
        if (device.isAndroid) ...[
          _PermissionTile(
            title: l10n.permissionExact,
            reason: l10n.permissionExactWhy,
            granted: status.exactAlarms,
            onFix: () => open(SettingsScreen.exactAlarms),
          ),
          _PermissionTile(
            title: l10n.permissionFullScreen,
            reason: l10n.permissionFullScreenWhy,
            granted: status.fullScreen,
            onFix: () => open(SettingsScreen.fullScreen),
          ),
          _PermissionTile(
            title: l10n.battery,
            reason: l10n.batteryWhy,
            granted: status.background,
            onFix: () => open(SettingsScreen.battery),
          ),
          // Only asked for once it is needed.
          if (usesDnd) doNotDisturb,
          if (_aggressive.contains(maker))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone_android_outlined),
              title: Text(
                l10n.makerSettings(maker[0].toUpperCase() + maker.substring(1)),
              ),
              subtitle: Text(l10n.makerSettingsWhy),
              trailing: TextButton(
                onPressed: () => unawaited(open(SettingsScreen.manufacturer)),
                child: Text(l10n.open),
              ),
            ),
        ] else ...[
          _PermissionTile(
            title: l10n.permissionSystemAlarms,
            reason: l10n.permissionSystemAlarmsWhy,
            granted: status.systemAlarms,
            onFix: () async {
              if (!await device.requestAlarms()) await open(SettingsScreen.app);
              _refresh();
            },
          ),
          _PermissionTile(
            title: l10n.backgroundRefresh,
            reason: l10n.backgroundRefreshWhy,
            granted: status.background,
            onFix: () => open(SettingsScreen.app),
          ),
        ],
      ],
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const new({
    required this.title,
    required this.reason,
    required this.granted,
    required this.onFix,
  });

  final String title;
  final String reason;
  final bool granted;
  final Future<void> Function() onFix;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        granted ? Icons.check_circle_outlined : Icons.error_outlined,
        color: granted ? colors.primary : colors.error,
      ),
      title: Text(title),
      subtitle: Text(reason),
      trailing: granted
          ? Text(context.l10n.allowed)
          : FilledButton.tonal(
              onPressed: () => unawaited(onFix()),
              child: Text(context.l10n.allow),
            ),
    );
  }
}

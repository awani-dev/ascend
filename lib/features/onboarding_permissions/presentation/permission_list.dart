import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final deviceStatusProvider = FutureProvider.autoDispose<DeviceStatus>(
  (ref) => ref.watch(servicesProvider).device.status(),
);

/// Every permission, why it matters, and a button that fixes it.
class PermissionList extends ConsumerStatefulWidget {
  const new({
    this.onlyDoNotDisturb = false,
    this.onlyProblems = false,
    super.key,
  });

  /// Shows just the access that prayer Do Not Disturb needs.
  final bool onlyDoNotDisturb;

  /// Leaves out what is fine already.
  final bool onlyProblems;

  @override
  ConsumerState<PermissionList> createState() => _PermissionListState();
}

class _PermissionListState extends ConsumerState<PermissionList> {
  late final AppLifecycleListener _lifecycle;

  /// Phone makers known to stop background apps (dontkillmyapp.com).
  static const _restrictiveMakers = {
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
    final loaded = ref.watch(deviceStatusProvider);
    final status = loaded.value;
    if (status == null) {
      return Unread.row(
        hasFailed: loaded.hasError,
        onRetry: () => ref.invalidate(deviceStatusProvider),
      );
    }
    Future<void> open(SystemSettingsTarget target) =>
        device.openSettings(target);
    final maker = status.manufacturer;
    final usesDnd = ref.watch(
      settingsProvider.select((s) => s.doNotDisturb.enabled),
    );
    final doNotDisturb = _PermissionTile(
      title: l10n.permissionDnd,
      reason: l10n.permissionDndWhy,
      granted: status.doNotDisturb,
      onFix: () => open(SystemSettingsTarget.doNotDisturb),
    );
    if (widget.onlyDoNotDisturb) return doNotDisturb;
    final tiles = [
      _PermissionTile(
        title: l10n.permissionNotifications,
        reason: l10n.permissionNotificationsWhy,
        granted: status.notifications,
        onFix: () async {
          if (!await device.requestNotifications()) {
            await open(SystemSettingsTarget.notifications);
          }
          _refresh();
        },
      ),
      if (device.isAndroid) ...[
        _PermissionTile(
          title: l10n.permissionExact,
          reason: l10n.permissionExactWhy,
          granted: status.exactAlarms,
          onFix: () => open(SystemSettingsTarget.exactAlarms),
        ),
        _PermissionTile(
          title: l10n.permissionFullScreen,
          reason: l10n.permissionFullScreenWhy,
          granted: status.fullScreen,
          onFix: () => open(SystemSettingsTarget.fullScreen),
        ),
        _PermissionTile(
          title: l10n.battery,
          reason: l10n.batteryWhy,
          granted: status.background,
          onFix: () => open(SystemSettingsTarget.battery),
        ),
        // Only asked for once it is needed.
        if (usesDnd && !widget.onlyProblems) doNotDisturb,
        // These are the phone's own, and named only while they are in the way.
        for (final (isWrong, title, reason, screen) in [
          (
            status.alarmVolumeLow,
            l10n.alarmVolumeLow,
            l10n.alarmVolumeLowWhy,
            SystemSettingsTarget.alarmVolume,
          ),
          (
            status.alarmsSilenced,
            l10n.alarmsSilenced,
            l10n.alarmsSilencedWhy,
            SystemSettingsTarget.alarmSilence,
          ),
          (
            status.alarmScreenBlocked,
            l10n.alarmScreenBlocked,
            l10n.alarmScreenBlockedWhy,
            SystemSettingsTarget.alarmChannel,
          ),
        ])
          if (isWrong)
            _PermissionTile(
              title: title,
              reason: reason,
              granted: false,
              action: l10n.openSettings,
              onFix: () => open(screen),
            ),
      ] else ...[
        _PermissionTile(
          title: l10n.permissionSystemAlarms,
          reason: l10n.permissionSystemAlarmsWhy,
          granted: status.systemAlarms,
          onFix: () async {
            if (!await device.requestAlarms()) {
              await open(SystemSettingsTarget.app);
            }
            _refresh();
          },
        ),
        _PermissionTile(
          title: l10n.backgroundRefresh,
          reason: l10n.backgroundRefreshWhy,
          granted: status.background,
          onFix: () => open(SystemSettingsTarget.app),
        ),
      ],
    ];
    final shown = widget.onlyProblems
        ? tiles.where((tile) => !tile.granted)
        : tiles;
    return Column(
      children: [
        if (shown.isEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.check_circle_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(l10n.noAlarmProblems),
          ),
        ...shown,
        // Whether the phone lets the app start by itself cannot be read.
        if (device.isAndroid && _restrictiveMakers.contains(maker))
          _FixTile(
            leading: const Icon(Icons.phone_android_outlined),
            title: l10n.makerSettings(
              maker[0].toUpperCase() + maker.substring(1),
            ),
            reason: l10n.makerSettingsWhy,
            fix: TextButton(
              onPressed: () =>
                  unawaited(open(SystemSettingsTarget.manufacturer)),
              child: Text(l10n.openSettings),
            ),
            isWide: true,
          ),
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
    this.action,
  });

  final String title;
  final String reason;
  final bool granted;
  final Future<void> Function() onFix;

  /// What the button says, unless it allows something.
  final String? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _FixTile(
      leading: Icon(
        granted ? Icons.check_circle_outlined : Icons.error_outline_outlined,
        color: granted ? colors.primary : colors.error,
      ),
      title: title,
      reason: reason,
      fix: granted
          ? Text(context.l10n.allowed)
          : FilledButton.tonal(
              onPressed: () => unawaited(onFix()),
              child: Text(action ?? context.l10n.allow),
            ),
      isWide: action != null,
    );
  }
}

/// A problem, why it matters, and what fixes it.
class _FixTile extends StatelessWidget {
  const new({
    required this.leading,
    required this.title,
    required this.reason,
    required this.fix,
    required this.isWide,
  });

  final Widget leading;
  final String title;
  final String reason;
  final Widget fix;

  /// Whether [fix] says more than one word.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    // Beside a long button or large text, the words have too little room.
    final isBelow = isWide || MediaQuery.textScalerOf(context).scale(10) > 13;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: leading,
      title: Text(title),
      subtitle: isBelow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(reason), const SizedBox(height: 8), fix],
            )
          : Text(reason),
      trailing: isBelow ? null : fix,
    );
  }
}

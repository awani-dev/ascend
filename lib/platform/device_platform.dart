import 'dart:convert';
import 'dart:io';

import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/surfaces.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/platform/native_vibration.dart';
import 'package:ascend_native/ascend_native.dart' as native;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

typedef DeviceStatus = ({
  bool notifications,
  bool exactAlarms,
  bool fullScreen,
  bool background,
  bool systemAlarms,
  bool doNotDisturb,
  bool alarmVolumeLow,
  bool alarmsSilenced,
  bool alarmScreenBlocked,
  String manufacturer,
});

enum SettingsScreen {
  app,
  notifications,
  exactAlarms,
  fullScreen,
  battery,
  manufacturer,
  doNotDisturb,
  alarmVolume,
  alarmSilence,
  alarmChannel,
}

enum PendingKind { reminder, alarm, snooze, refresh, silence }

typedef PendingTrigger = ({String id, DateTime at, PendingKind kind});

/// Device capabilities the UI needs, with no plugin types exposed.
abstract interface class DevicePlatform {
  bool get isAndroid;
  Future<DeviceStatus> status();
  Future<bool> requestNotifications();
  Future<bool> requestAlarms();
  Future<void> openSettings(SettingsScreen screen);
  Future<List<PendingTrigger>> pending();

  /// [volume] is a percentage of the phone's media volume.
  Future<void> previewSound(
    String soundId, {
    String? customPath,
    int volume = 100,
  });
  Future<void> stopPreview();

  /// Gives a short vibration. [strength] is 1 to 100. With [followSystem],
  /// only while touch vibration is on in the system settings.
  Future<void> vibrate(
    HapticCue cue,
    int strength, {
    required bool followSystem,
  });

  /// Lets the user feel how a reminder vibrates.
  Future<void> previewVibration(ReminderVibration vibration);
  Future<bool> canVibrate();
  Future<void> keepScreenOn({required bool enabled});

  /// The app icon in use. Null where the user cannot choose one.
  Future<AppIcon?> appIcon();
  Future<void> setAppIcon(AppIcon icon);
  Future<void> showStatusBar({required bool visible});
  Stream<CompassSample> headings();

  /// Null where the system has no model of the Earth's field.
  Future<MagneticField?> magneticField(GeoPoint at);

  /// Asks the launcher to add a widget. False when it cannot.
  Future<bool> addWidget(HomeWidget widget);
  Future<void> registerBackground(int callbackHandle);
  Future<void> backgroundFinished({required bool success});
}

final class NativeDevicePlatform implements DevicePlatform {
  new(this._host);
  final native.AscendHostApi _host;

  @override
  bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<DeviceStatus> status() async {
    final status = await _host.status();
    return (
      notifications: status.notificationsAllowed,
      exactAlarms: status.exactAlarmsAllowed,
      fullScreen: status.fullScreenAllowed,
      background: status.batteryUnrestricted,
      systemAlarms: status.systemAlarmsSupported,
      doNotDisturb: status.doNotDisturbAllowed,
      alarmVolumeLow: status.alarmVolumeLow,
      alarmsSilenced: status.alarmsSilenced,
      alarmScreenBlocked: status.alarmScreenBlocked,
      manufacturer: status.manufacturer,
    );
  }

  @override
  Future<bool> requestNotifications() => _host.requestNotificationPermission();

  @override
  Future<bool> requestAlarms() => _host.requestAlarmPermission();

  @override
  Future<void> openSettings(SettingsScreen screen) => _host.openSettings(
    switch (screen) {
      SettingsScreen.app => native.NativeSettingsTarget.app,
      SettingsScreen.notifications => native.NativeSettingsTarget.notifications,
      SettingsScreen.exactAlarms => native.NativeSettingsTarget.exactAlarms,
      SettingsScreen.fullScreen => native.NativeSettingsTarget.fullScreenIntent,
      SettingsScreen.battery => native.NativeSettingsTarget.battery,
      SettingsScreen.manufacturer => native.NativeSettingsTarget.manufacturer,
      SettingsScreen.doNotDisturb => native.NativeSettingsTarget.doNotDisturb,
      SettingsScreen.alarmVolume => native.NativeSettingsTarget.alarmVolume,
      SettingsScreen.alarmSilence => native.NativeSettingsTarget.alarmSilence,
      SettingsScreen.alarmChannel => native.NativeSettingsTarget.alarmChannel,
    },
  );

  @override
  Future<List<PendingTrigger>> pending() async => [
    for (final trigger in await _host.pendingTriggers())
      (
        id: trigger.id,
        at: DateTime.fromMillisecondsSinceEpoch(trigger.atMs, isUtc: true),
        kind: switch (trigger.kind) {
          native.NativeTriggerKind.reminder => PendingKind.reminder,
          native.NativeTriggerKind.alarm => PendingKind.alarm,
          native.NativeTriggerKind.snooze => PendingKind.snooze,
          native.NativeTriggerKind.refresh => PendingKind.refresh,
          native.NativeTriggerKind.silence => PendingKind.silence,
        },
      ),
  ];

  @override
  Future<void> previewSound(
    String soundId, {
    String? customPath,
    int volume = 100,
  }) => _host.previewSound(soundId, customPath, volume);

  @override
  Future<void> previewVibration(ReminderVibration vibration) =>
      _host.previewVibration(vibration.native);

  @override
  Future<void> vibrate(
    HapticCue cue,
    int strength, {
    required bool followSystem,
  }) => _host.vibrate(
    switch (cue) {
      HapticCue.count => native.NativePulse.count,
      HapticCue.change => native.NativePulse.change,
      HapticCue.milestone => native.NativePulse.milestone,
      HapticCue.complete => native.NativePulse.complete,
    },
    strength,
    followSystem,
  );

  @override
  Future<bool> canVibrate() => _host.canVibrate();

  @override
  Future<void> stopPreview() => _host.stopPreview();

  @override
  Future<AppIcon?> appIcon() async => AppIcon.named(await _host.appIcon());

  @override
  Future<void> setAppIcon(AppIcon icon) => _host.setAppIcon(icon.name);

  @override
  Future<void> keepScreenOn({required bool enabled}) =>
      _host.setKeepScreenOn(enabled);

  @override
  Future<void> showStatusBar({required bool visible}) => isAndroid
      ? _host.showStatusBar(visible)
      : SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: [if (visible) SystemUiOverlay.top, SystemUiOverlay.bottom],
        );

  @override
  Stream<CompassSample> headings() => _host.headings().map(
    (heading) => (
      degrees: heading.degrees,
      isTrueNorth: heading.isTrueNorth,
      errorDegrees: heading.errorDegrees,
      calibration: switch (heading.calibration) {
        native.NativeCalibration.unknown => Calibration.unknown,
        native.NativeCalibration.poor => Calibration.poor,
        native.NativeCalibration.fair => Calibration.fair,
        native.NativeCalibration.good => Calibration.good,
      },
      field: heading.fieldMicrotesla,
    ),
  );

  @override
  Future<MagneticField?> magneticField(GeoPoint at) async {
    final field = await _host.magneticField(at.latitude, at.longitude);
    return field == null
        ? null
        : (declination: field.declination, strength: field.strengthMicrotesla);
  }

  @override
  Future<bool> addWidget(HomeWidget widget) =>
      _host.requestPinWidget(switch (widget) {
        HomeWidget.next => native.NativeWidgetKind.next,
        HomeWidget.day => native.NativeWidgetKind.day,
      });

  @override
  Future<void> registerBackground(int callbackHandle) =>
      _host.registerBackgroundCallback(callbackHandle);

  @override
  Future<void> backgroundFinished({required bool success}) =>
      _host.backgroundWorkFinished(success);
}

typedef PickedSound = ({String id, String name});

/// Copies user-chosen audio and settings files in and out of app storage.
final class UserFiles {
  const new(this._directory);
  final Directory _directory;

  String soundPath(String id) => p.join(_directory.path, 'sounds', id);

  Future<PickedSound?> pickSound() async {
    final file = await FilePicker.pickFile(type: FileType.audio);
    final source = file?.path;
    if (file == null || source == null) return null;
    // The extension must survive: iOS uses it to recognize the format.
    final id =
        'custom_${DateTime.now().millisecondsSinceEpoch}'
        '${p.extension(source)}';
    final target = File(soundPath(id));
    await target.parent.create(recursive: true);
    await File(source).copy(target.path);
    return (id: id, name: p.basenameWithoutExtension(file.name));
  }

  Future<bool> export(String json) async {
    final path = await FilePicker.saveFile(
      fileName: 'ascend-backup.json',
      mimeType: 'application/json',
      bytes: utf8.encode(json),
    );
    return path != null;
  }

  Future<String?> import() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = picked?.path;
    if (path == null) return null;
    try {
      return await File(path).readAsString();
    } on FileSystemException {
      return '';
    }
  }
}

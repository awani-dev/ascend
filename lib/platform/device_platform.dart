import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/north_finder.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/platform/native_vibration.dart';
import 'package:ascend_native/ascend_native.dart' as native;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

enum SystemSettingsTarget {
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

  /// Whether the phone writes times of day with 24 hours.
  Future<bool> uses24Hours();
  Future<void> openSettings(SystemSettingsTarget target);

  /// Opens [link], which stands without `https://`, in the browser. Throws a
  /// [PlatformException] when there is none.
  Future<void> openLink(String link);

  /// Offers a file to other apps, through the phone's own share sheet.
  Future<void> shareFile(String name, String type, Uint8List bytes);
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

  /// Where the phone points. [earth] is asked for the Earth's field at this
  /// place, which tells a good reading from one beside a magnet.
  Stream<CompassSample> headings({required MagneticField? Function() earth});

  /// The receiver is on while something listens. Asks for no permission.
  Stream<SatelliteReading> satellites();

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
  Future<bool> uses24Hours() => _host.uses24Hours();

  @override
  Future<void> openLink(String link) => _host.openLink('https://$link');

  @override
  Future<void> shareFile(String name, String type, Uint8List bytes) =>
      _host.shareFile(name, type, bytes);

  @override
  Future<void> openSettings(
    SystemSettingsTarget target,
  ) => _host.openSettings(switch (target) {
    SystemSettingsTarget.app => native.NativeSettingsTarget.app,
    SystemSettingsTarget.notifications =>
      native.NativeSettingsTarget.notifications,
    SystemSettingsTarget.exactAlarms => native.NativeSettingsTarget.exactAlarms,
    SystemSettingsTarget.fullScreen =>
      native.NativeSettingsTarget.fullScreenIntent,
    SystemSettingsTarget.battery => native.NativeSettingsTarget.battery,
    SystemSettingsTarget.manufacturer =>
      native.NativeSettingsTarget.manufacturer,
    SystemSettingsTarget.doNotDisturb =>
      native.NativeSettingsTarget.doNotDisturb,
    SystemSettingsTarget.alarmVolume => native.NativeSettingsTarget.alarmVolume,
    SystemSettingsTarget.alarmSilence =>
      native.NativeSettingsTarget.alarmSilence,
    SystemSettingsTarget.alarmChannel =>
      native.NativeSettingsTarget.alarmChannel,
  });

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
  Stream<CompassSample> headings({required MagneticField? Function() earth}) {
    final finder = NorthFinder();
    return _host.headings().expand(
      (heading) => [?_sample(heading, finder, earth())],
    );
  }

  static CompassSample? _sample(
    native.NativeHeading heading,
    NorthFinder finder,
    MagneticField? earth,
  ) {
    final calibration = switch (heading.calibration) {
      native.NativeCalibration.unknown => Calibration.unknown,
      native.NativeCalibration.poor => Calibration.poor,
      native.NativeCalibration.fair => Calibration.fair,
      native.NativeCalibration.good => Calibration.good,
    };
    if (heading.motion case final motion?) {
      return finder.add(
        (
          seconds: motion.seconds,
          rotation: motion.rotation,
          knowsNorth: motion.knowsNorth,
          screenDegrees: motion.screenDegrees,
          field: motion.field,
          bias: motion.bias,
        ),
        calibration,
        earth,
        phoneError: heading.errorDegrees,
      );
    }
    return switch (heading.degrees) {
      final degrees? => (
        degrees: degrees,
        isTrueNorth: heading.isTrueNorth,
        errorDegrees: heading.errorDegrees,
        calibration: calibration,
        isDisturbed: false,
      ),
      null => null,
    };
  }

  @override
  Stream<SatelliteReading> satellites() => _host.satellites().map(
    (reading) => SatelliteReading(
      access: switch (reading.state) {
        native.NativeSatelliteState.on => SatelliteAccess.on,
        native.NativeSatelliteState.notAllowed => SatelliteAccess.notAllowed,
        native.NativeSatelliteState.turnedOff => SatelliteAccess.turnedOff,
        native.NativeSatelliteState.unavailable => SatelliteAccess.unavailable,
      },
      used: reading.used,
      inView: reading.inView,
      fix: switch ((reading.latitude, reading.longitude)) {
        (final latitude?, final longitude?) => (
          point: GeoPoint(latitude, longitude),
          accuracyMeters: reading.accuracyMeters,
        ),
        _ => null,
      },
      age: Duration(seconds: reading.ageSeconds ?? 0),
    ),
  );

  @override
  Future<MagneticField?> magneticField(GeoPoint at) async {
    final field = await _host.magneticField(at.latitude, at.longitude);
    return field == null
        ? null
        : (
            declination: field.declination,
            inclination: field.inclination,
            strength: field.strengthMicrotesla,
          );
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

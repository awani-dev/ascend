import AVFoundation
import CoreHaptics
import CoreLocation
import Flutter
import UIKit
import UserNotifications
import WidgetKit

public final class AscendNativePlugin: NSObject, FlutterPlugin, AscendHostApi {
    private var preview: AVAudioPlayer?
    private var strings: NativeStrings?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let plugin = AscendNativePlugin()
        AscendHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: plugin)
        registrar.addApplicationDelegate(plugin)
        registrar.publish(plugin)
    }

    func registerBackgroundCallback(callbackHandle: Int64) throws {
        BackgroundReplan.callbackHandle = callbackHandle
        BackgroundReplan.scheduleNext()
    }

    func backgroundWorkFinished(success: Bool) throws {
        BackgroundReplan.finished(success)
    }

    func applyPlan(plan: NativePlan, completion: @escaping (Result<Void, Error>) -> Void) {
        strings = plan.strings
        let systemAlarms = SystemAlarms.isReady
        ReminderCenter.shared.apply(plan, includeAlarms: !systemAlarms)
        if systemAlarms { SystemAlarms.apply(plan) }
        SharedPlanStore.save(plan)
        WidgetCenter.shared.reloadAllTimelines()
        PrayerActivityController.sync(plan)
        PendingRecord.save(plan)
        completion(.success(()))
    }

    func startAlarmTest(
        alarm: NativeAlarm, completion: @escaping (Result<Void, Error>) -> Void
    ) {
        SystemAlarms.cancelTest()
        if SystemAlarms.isReady, let strings {
            ReminderCenter.shared.replaceTest(with: nil)
            SystemAlarms.startTest(alarm, strings: strings)
        } else {
            ReminderCenter.shared.replaceTest(with: alarm)
        }
        PendingRecord.saveTest(alarm)
        completion(.success(()))
    }

    func cancelAlarmTest(completion: @escaping (Result<Void, Error>) -> Void) {
        SystemAlarms.cancelTest()
        ReminderCenter.shared.replaceTest(with: nil)
        PendingRecord.saveTest(nil)
        completion(.success(()))
    }

    func pendingTriggers(completion: @escaping (Result<[NativePending], Error>) -> Void) {
        completion(.success(PendingRecord.load()))
    }

    func status(completion: @escaping (Result<NativeStatus, Error>) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(
                    .success(
                        NativeStatus(
                            notificationsAllowed: settings.authorizationStatus == .authorized,
                            exactAlarmsAllowed: true,
                            fullScreenAllowed: true,
                            batteryUnrestricted:
                                UIApplication.shared.backgroundRefreshStatus == .available,
                            systemAlarmsSupported: SystemAlarms.isReady,
                            doNotDisturbAllowed: false,
                            alarmVolumeLow: false,
                            alarmsSilenced: false,
                            alarmScreenBlocked: false,
                            manufacturer: "apple"
                        )))
            }
        }
    }

    func requestNotificationPermission(completion: @escaping (Result<Bool, Error>) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) {
            granted, _ in
            DispatchQueue.main.async { completion(.success(granted)) }
        }
    }

    func requestAlarmPermission(completion: @escaping (Result<Bool, Error>) -> Void) {
        Task { @MainActor in completion(.success(await SystemAlarms.requestPermission())) }
    }

    func openSettings(target: NativeSettingsTarget) throws {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func openLink(url: String) throws {
        guard let url = URL(string: url) else { return }
        UIApplication.shared.open(url)
    }

    func shareFile(name: String, mimeType: String, bytes: FlutterStandardTypedData) throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try bytes.data.write(to: file)
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        guard var top = scene?.windows.first(where: \.isKeyWindow)?.rootViewController else { return }
        while let next = top.presentedViewController { top = next }
        let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        // An iPad shows it as a bubble, which has to come from somewhere.
        sheet.popoverPresentationController?.sourceView = top.view
        sheet.popoverPresentationController?.sourceRect = CGRect(
            x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        top.present(sheet, animated: true)
    }

    func previewSound(soundId: String, customSoundPath: String?, volume: Int64) throws {
        guard let url = SoundLibrary.url(id: soundId, customPath: customSoundPath) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
        preview = try? AVAudioPlayer(contentsOf: url)
        preview?.volume = Float(volume) / 100
        preview?.play()
    }

    func stopPreview() throws {
        preview?.stop()
        preview = nil
    }

    /// iOS always applies its own haptics setting.
    func vibrate() throws {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    /// iOS alone decides how notifications vibrate.
    func previewVibration(vibration: NativeVibration) throws {}

    /// Only the Android settings offer this.
    func showReminder(reminder: NativeReminder) throws {}

    func canVibrate() throws -> Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    /// The pattern for the hour has an "a" where AM and PM are written.
    func uses24Hours() throws -> Bool {
        DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)?
            .contains("a") == false
    }

    /// iOS calls the default nil, and the others as in the asset catalog.
    private static let defaultIcon = "dome_black"

    func appIcon() throws -> String? {
        guard UIApplication.shared.supportsAlternateIcons else { return nil }
        return UIApplication.shared.alternateIconName ?? Self.defaultIcon
    }

    func setAppIcon(name: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let icon = name == Self.defaultIcon ? nil : name
        UIApplication.shared.setAlternateIconName(icon) { error in
            DispatchQueue.main.async {
                completion(error.map { .failure($0) } ?? .success(()))
            }
        }
    }

    /// Flutter does this itself on iOS.
    func showStatusBar(visible: Bool) throws {}

    /// iOS lets only the user add widgets.
    func requestPinWidget(kind: NativeWidgetKind) throws -> Bool { false }

    /// iOS corrects headings to true north itself.
    func magneticField(latitude: Double, longitude: Double) throws -> NativeMagneticField? { nil }

    func headings(sink: MessagesPigeonEventSink<NativeHeading>) -> (() -> Void)? {
        guard CLLocationManager.headingAvailable() else {
            sink.error(code: "no_compass", message: "This device has no compass sensor.")
            return nil
        }
        let source = HeadingSource { sink.success($0) }
        source.start()
        // The closure keeps the source alive until the stream is cancelled.
        return { source.stop() }
    }

    func satellites(sink: MessagesPigeonEventSink<NativeSatellites>) -> (() -> Void)? {
        let source = PositionSource { sink.success($0) }
        source.start()
        // The closure keeps the source alive until the stream is cancelled.
        return { source.stop() }
    }

    // Flutter forwards UNUserNotificationCenterDelegate calls to plugins.

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        _ = ReminderCenter.shared.handle(response)
        completionHandler()
    }
}

/// The scheduled window as shown on the diagnostics screen.
private enum PendingRecord {
    private static let key = "ascend.pending"
    private static let testKey = "ascend.pending.test"

    /// Written beside the plan, which never knows about it.
    static func saveTest(_ alarm: NativeAlarm?) {
        let row = alarm.map { ["a", $0.id, String($0.atMs)] }
        UserDefaults.standard.set(row, forKey: testKey)
    }

    static func save(_ plan: NativePlan) {
        let rows =
            plan.reminders.map { ["r", $0.id, String($0.atMs)] }
            + plan.alarms.map { ["a", $0.id, String($0.atMs)] }
        UserDefaults.standard.set(rows, forKey: key)
    }

    static func load() -> [NativePending] {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        var rows = UserDefaults.standard.array(forKey: key) as? [[String]] ?? []
        if let test = UserDefaults.standard.stringArray(forKey: testKey) { rows.append(test) }
        return
            rows
            .compactMap { row -> NativePending? in
                guard row.count == 3, let at = Int64(row[2]), at > now else { return nil }
                return NativePending(id: row[1], atMs: at, kind: row[0] == "a" ? .alarm : .reminder)
            }
            .sorted { $0.atMs < $1.atMs }
    }
}

/// The position and how exact it is. iOS does not tell apps about satellites.
private final class PositionSource: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let onReading: (NativeSatellites) -> Void

    init(onReading: @escaping (NativeSatellites) -> Void) {
        self.onReading = onReading
    }

    func start() {
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // Setting the delegate reports the permission, and that starts it.
        manager.delegate = self
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.delegate = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            guard manager.accuracyAuthorization == .fullAccuracy else {
                return report(.notAllowed)
            }
            report(.on)
            manager.startUpdatingLocation()
        default:
            report(.notAllowed)
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // Negative when the position is not valid.
        guard let last = locations.last, last.horizontalAccuracy >= 0 else { return }
        report(.on, last)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // It goes on searching by itself. A refusal is reported above.
    }

    private func report(_ state: NativeSatelliteState, _ last: CLLocation? = nil) {
        onReading(
            NativeSatellites(
                state: state,
                used: nil,
                inView: nil,
                latitude: last?.coordinate.latitude,
                longitude: last?.coordinate.longitude,
                accuracyMeters: last?.horizontalAccuracy,
                ageSeconds: last.map { max(0, Int64(-$0.timestamp.timeIntervalSinceNow)) }))
    }
}

private final class HeadingSource: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let onHeading: (NativeHeading) -> Void

    init(onHeading: @escaping (NativeHeading) -> Void) {
        self.onHeading = onHeading
    }

    func start() {
        manager.delegate = self
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let isTrue = newHeading.trueHeading >= 0
        // Negative when the heading cannot be trusted at all.
        let isValid = newHeading.headingAccuracy >= 0
        onHeading(
            NativeHeading(
                degrees: isTrue ? newHeading.trueHeading : newHeading.magneticHeading,
                isTrueNorth: isTrue,
                calibration: isValid ? .unknown : .poor,
                errorDegrees: isValid ? newHeading.headingAccuracy : nil))
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }
}

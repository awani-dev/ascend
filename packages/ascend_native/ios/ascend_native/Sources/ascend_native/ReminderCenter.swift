import Foundation
import UserNotifications

/// Replaces the pending window of local notifications with the given plan.
/// iOS holds at most 64; the Dart planner already limits reminders, and this
/// class enforces the cap once the alarm fallback has been added.
final class ReminderCenter: NSObject {
    static let shared = ReminderCenter()
    static let hardCap = 64
    private static let alarmCategory = "ascend.alarm"

    /// For an alarm that may not be snoozed, or not again.
    private static let lastAlarmCategory = "ascend.alarm.last"
    private static let snoozeAction = "ascend.snooze"

    /// On systems without AlarmKit each alarm becomes a chain of alerts.
    private static let chainLength = 4
    private static let chainSpacing: TimeInterval = 40
    private static let maxChainedAlarms = 3

    /// Dart gives the alarm of a test an id that begins with "test|".
    private static let testPrefix = "alarm|test|"

    private let center = UNUserNotificationCenter.current()
    private let plans = OneByOne()

    func apply(_ plan: NativePlan, includeAlarms: Bool) {
        registerCategories(plan.strings)
        let now = Date()
        var requests: [(Date, UNNotificationRequest)] = []
        if includeAlarms {
            for alarm in plan.alarms.prefix(Self.maxChainedAlarms) {
                requests += chain(for: alarm)
            }
        }
        let room = Self.hardCap - requests.count
        requests += plan.reminders
            .map { (Self.date($0.atMs), request(for: $0)) }
            .filter { $0.0 > now }
            .prefix(max(0, room))
        // A pending snooze or test was asked for by the user and must survive.
        let wanted = requests.map(\.1)
        plans.run { [center] in
            let stale = await center.pendingNotificationRequests().map(\.identifier).filter {
                !$0.hasPrefix("snooze|") && !$0.hasPrefix(Self.testPrefix)
            }
            center.removePendingNotificationRequests(withIdentifiers: stale)
            for request in wanted { try? await center.add(request) }
        }
    }

    func replaceTest(with alarm: NativeAlarm?) {
        let requests = alarm.map { chain(for: $0) } ?? []
        // Adds only once the old test is gone, or it could remove the new one.
        center.getPendingNotificationRequests { [center] pending in
            let old = pending.map(\.identifier).filter {
                $0.hasPrefix(Self.testPrefix) || $0.hasPrefix("snooze|test|")
            }
            center.removePendingNotificationRequests(withIdentifiers: old)
            for (_, request) in requests { center.add(request) }
        }
    }

    private func request(for reminder: NativeReminder) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body
        content.interruptionLevel = reminder.delivery == .silent ? .passive : .timeSensitive
        content.threadIdentifier = "reminders"
        if reminder.delivery != .silent {
            let id = reminder.delivery == .adhan ? "adhan" : reminder.soundId
            content.sound = SoundLibrary.notificationSound(id: id, customPath: reminder.customSoundPath)
        }
        return Self.request(id: "reminder|\(reminder.id)", content: content, at: Self.date(reminder.atMs))
    }

    private func chain(for alarm: NativeAlarm) -> [(Date, UNNotificationRequest)] {
        let first = Self.date(alarm.atMs)
        return (0..<Self.chainLength).map { index in
            let at = first.addingTimeInterval(Double(index) * Self.chainSpacing)
            let content = alarmContent(alarm)
            return (at, Self.request(id: "alarm|\(alarm.id)|\(index)", content: content, at: at))
        }
    }

    private func alarmContent(_ alarm: NativeAlarm) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = alarm.title
        content.body = alarm.body
        content.interruptionLevel = .timeSensitive
        content.relevanceScore = 1
        content.sound = SoundLibrary.notificationSound(id: alarm.soundId, customPath: alarm.customSoundPath)
        content.categoryIdentifier = alarm.maxSnoozes > 0 ? Self.alarmCategory : Self.lastAlarmCategory
        content.threadIdentifier = "alarm|\(alarm.id)"
        content.userInfo = [
            "alarm": alarm.id, "snooze": alarm.snoozeMinutes, "snoozesLeft": alarm.maxSnoozes,
        ]
        if let moment = alarm.moment {
            content.userInfo["label"] = alarm.label
            content.userInfo["moment"] = moment.text
        }
        return content
    }

    private func registerCategories(_ strings: NativeStrings) {
        let snooze = UNNotificationAction(identifier: Self.snoozeAction, title: strings.snooze)
        center.setNotificationCategories([
            UNNotificationCategory(
                identifier: Self.alarmCategory,
                actions: [snooze],
                intentIdentifiers: [],
                options: [.customDismissAction]
            ),
            UNNotificationCategory(
                identifier: Self.lastAlarmCategory,
                actions: [],
                intentIdentifiers: [],
                options: [.customDismissAction]
            ),
        ])
    }

    /// Any response to one alert in an alarm chain cancels the rest of it.
    func handle(_ response: UNNotificationResponse) -> Bool {
        let original = response.notification.request.content
        guard let alarmId = original.userInfo["alarm"] as? String else { return false }
        let rest = (0..<Self.chainLength).map { "alarm|\(alarmId)|\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: rest)
        if response.actionIdentifier == Self.snoozeAction,
            let minutes = original.userInfo["snooze"] as? Int64,
            let copy = original.mutableCopy() as? UNMutableNotificationContent
        {
            // "30 minutes before Fajr" is wrong by then, "Fajr · 5:40" is not.
            if let moment = original.userInfo["moment"] as? String {
                let label = original.userInfo["label"] as? String ?? ""
                copy.title = label.isEmpty ? moment : label
                copy.body = label.isEmpty ? "" : moment
            }
            // Missing in alarms that were set before an update.
            if let left = original.userInfo["snoozesLeft"] as? Int64 {
                copy.userInfo["snoozesLeft"] = left - 1
                if left <= 1 { copy.categoryIdentifier = Self.lastAlarmCategory }
            }
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: Double(minutes) * 60, repeats: false)
            center.add(
                UNNotificationRequest(
                    identifier: "snooze|\(alarmId)", content: copy, trigger: trigger))
        }
        return true
    }

    private static func request(
        id: String, content: UNNotificationContent, at date: Date
    ) -> UNNotificationRequest {
        // Explicit UTC keeps the instant fixed if the device changes zone.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        var parts = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute, .second], from: date)
        parts.timeZone = calendar.timeZone
        return UNNotificationRequest(
            identifier: id,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        )
    }

    static func date(_ milliseconds: Int64) -> Date {
        Date(timeIntervalSince1970: Double(milliseconds) / 1000)
    }
}

/// iOS plays custom sounds only from the main bundle or Library/Sounds, and
/// only when they last 30 seconds or less.
enum SoundLibrary {
    private static let files = [
        "chime": "ascend_chime",
        "soft": "ascend_soft",
        "dawn": "ascend_dawn",
        "adhan": "ascend_adhan_placeholder",
    ]

    static func url(id: String, customPath: String?) -> URL? {
        if let customPath, FileManager.default.fileExists(atPath: customPath) {
            return URL(fileURLWithPath: customPath)
        }
        return resourceBundle.url(forResource: files[id] ?? "ascend_chime", withExtension: "wav")
    }

    static func notificationSound(id: String, customPath: String?) -> UNNotificationSound {
        guard let name = installedName(id: id, customPath: customPath) else { return .default }
        return UNNotificationSound(named: UNNotificationSoundName(name))
    }

    /// Copies the sound into Library/Sounds when needed and returns its name.
    static func installedName(id: String, customPath: String?) -> String? {
        guard let source = url(id: id, customPath: customPath),
            let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first
        else { return nil }
        let folder = library.appendingPathComponent("Sounds", isDirectory: true)
        let target = folder.appendingPathComponent(source.lastPathComponent)
        if !FileManager.default.fileExists(atPath: target.path) {
            do {
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                try FileManager.default.copyItem(at: source, to: target)
            } catch {
                return nil
            }
        }
        return target.lastPathComponent
    }

    private static var resourceBundle: Bundle {
        #if SWIFT_PACKAGE
            return Bundle.module
        #else
            let host = Bundle(for: ReminderCenter.self)
            return host.url(forResource: "ascend_native_ascend_native", withExtension: "bundle")
                .flatMap(Bundle.init(url:)) ?? host
        #endif
    }
}

import Foundation
import SwiftUI

#if canImport(AlarmKit)
    import AlarmKit

    @available(iOS 26.0, *)
    private struct AscendAlarmMetadata: AlarmMetadata {}
#endif

/// System alarms through AlarmKit on iOS 26 and later. These ring through
/// silent mode and Focus. Earlier systems use `ReminderCenter`'s alert chain.
enum SystemAlarms {
    private static let idsKey = "ascend.alarmkit.ids"
    private static let testKey = "ascend.alarmkit.test"
    private static let plans = OneByOne()

    static var isReady: Bool {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                return AlarmManager.shared.authorizationState == .authorized
            }
        #endif
        return false
    }

    static func requestPermission() async -> Bool {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                let state = try? await AlarmManager.shared.requestAuthorization()
                return state == .authorized
            }
        #endif
        return false
    }

    static func apply(_ plan: NativePlan) {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                plans.run { await schedule(plan) }
            }
        #endif
    }

    /// Its id is kept apart, so a new plan leaves the test alone.
    static func startTest(_ alarm: NativeAlarm, strings: NativeStrings) {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                let id = UUID()
                UserDefaults.standard.set(id.uuidString, forKey: testKey)
                Task {
                    _ = try? await AlarmManager.shared.schedule(
                        id: id,
                        configuration: configuration(
                            for: alarm, at: ReminderCenter.date(alarm.atMs), strings: strings)
                    )
                }
            }
        #endif
    }

    static func cancelTest() {
        #if canImport(AlarmKit)
            if #available(iOS 26.0, *) {
                let saved = UserDefaults.standard.string(forKey: testKey)
                if let id = saved.flatMap(UUID.init(uuidString:)) {
                    try? AlarmManager.shared.cancel(id: id)
                }
                UserDefaults.standard.removeObject(forKey: testKey)
            }
        #endif
    }

    #if canImport(AlarmKit)
        @available(iOS 26.0, *)
        private static func schedule(_ plan: NativePlan) async {
            let manager = AlarmManager.shared
            let defaults = UserDefaults.standard
            for id in (defaults.stringArray(forKey: idsKey) ?? []).compactMap(UUID.init(uuidString:)) {
                // Leave an alarm that is ringing or snoozed alone.
                let current = (try? manager.alarms)?.first { $0.id == id }
                if current == nil || current?.state == .scheduled { try? manager.cancel(id: id) }
            }
            var scheduled: [String] = []
            for alarm in plan.alarms {
                let date = ReminderCenter.date(alarm.atMs)
                guard date > Date() else { continue }
                let id = UUID()
                do {
                    _ = try await manager.schedule(
                        id: id,
                        configuration: configuration(for: alarm, at: date, strings: plan.strings)
                    )
                    scheduled.append(id.uuidString)
                } catch {
                    // The system limit was reached; the next re-plan tops up.
                    break
                }
            }
            defaults.set(scheduled, forKey: idsKey)
        }

        @available(iOS 26.0, *)
        private static func configuration(
            for alarm: NativeAlarm, at date: Date, strings: NativeStrings
        ) -> AlarmManager.AlarmConfiguration<AscendAlarmMetadata> {
            let stop = AlarmButton(
                text: LocalizedStringResource(stringLiteral: strings.dismiss),
                textColor: .white,
                systemImageName: "stop.circle"
            )
            let snooze = AlarmButton(
                text: LocalizedStringResource(stringLiteral: strings.snooze),
                textColor: .white,
                systemImageName: "zzz"
            )
            let allowsSnooze = alarm.maxSnoozes > 0
            let alert = AlarmPresentation.Alert(
                title: LocalizedStringResource(stringLiteral: alarm.title),
                stopButton: stop,
                secondaryButton: allowsSnooze ? snooze : nil,
                secondaryButtonBehavior: allowsSnooze ? .countdown : nil
            )
            let sound = SoundLibrary.installedName(id: alarm.soundId, customPath: alarm.customSoundPath)
            return .init(
                countdownDuration: allowsSnooze
                    ? .init(preAlert: nil, postAlert: Double(alarm.snoozeMinutes) * 60) : nil,
                schedule: .fixed(date),
                attributes: AlarmAttributes(
                    presentation: AlarmPresentation(alert: alert),
                    metadata: AscendAlarmMetadata(),
                    tintColor: Color(red: 0.17, green: 0.43, blue: 0.39)
                ),
                sound: sound.map { .named($0) } ?? .default
            )
        }
    #endif
}

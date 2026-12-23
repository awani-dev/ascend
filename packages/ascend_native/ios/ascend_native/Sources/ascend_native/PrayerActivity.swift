import ActivityKit
import Foundation

/// ActivityKit matches app and extension by this type's name and coding, so
/// `ios/AscendWidget/AscendWidget.swift` declares an identical copy.
@available(iOS 16.1, *)
struct AscendPrayerAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var nextLabel: String
        var prayerName: String
        var timeText: String
        var hijri: String
        var start: Date
        var end: Date
    }

    var place: String
}

/// Shows the next prayer on the Lock Screen and in the Dynamic Island.
/// iOS ends activities by itself after about eight hours, and only lets an app
/// start one from the foreground, so this restarts whenever the app is opened.
enum PrayerActivityController {
    static func sync(_ plan: NativePlan) {
        guard #available(iOS 16.2, *) else { return }
        Task { await update(plan) }
    }

    @available(iOS 16.2, *)
    private static func update(_ plan: NativePlan) async {
        let now = Date()
        let points = plan.timeline.map { ($0, Date(timeIntervalSince1970: Double($0.atMs) / 1000)) }
        guard plan.persistentEnabled,
            ActivityAuthorizationInfo().areActivitiesEnabled,
            let next = points.first(where: { $0.1 > now })
        else {
            for activity in Activity<AscendPrayerAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            return
        }
        let hijri = plan.hijri.last {
            Date(timeIntervalSince1970: Double($0.fromMs) / 1000) <= now
        }
        let state = AscendPrayerAttributes.ContentState(
            nextLabel: plan.strings.next,
            prayerName: next.0.name,
            timeText: next.0.timeText,
            hijri: hijri?.text ?? "",
            start: points.last(where: { $0.1 <= now })?.1 ?? now,
            end: next.1
        )
        let content = ActivityContent(state: state, staleDate: next.1)
        if let running = Activity<AscendPrayerAttributes>.activities.first {
            await running.update(content)
        } else {
            _ = try? Activity.request(
                attributes: AscendPrayerAttributes(place: plan.placeName),
                content: content,
                pushType: nil
            )
        }
    }
}

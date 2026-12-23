import Foundation

/// What the widget extension reads from the App Group container.
/// `ios/AscendWidget/AscendWidget.swift` declares the same JSON shape.
struct SharedPlan: Codable {
    struct Entry: Codable {
        let id: String
        let name: String
        let time: String
        let at: Double
        let day: String
    }

    struct Hijri: Codable {
        let from: Double
        let text: String
    }

    struct Fast: Codable {
        let start: Double
        let end: Double
    }

    struct Texts: Codable {
        let iftar: String
        let chooseCity: String
        let needsUpdate: String
        let tapToOpen: String
    }

    let next: String
    let place: String
    let rtl: Bool
    let timeline: [Entry]
    let hijri: [Hijri]
    let fasts: [Fast]
    let texts: Texts
}

enum SharedPlanStore {
    /// Must match the App Group in both targets' entitlements.
    static let appGroup = "group.app.ascend.shared"
    private static let fileName = "plan.json"

    private static var url: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: appGroup)?
            .appendingPathComponent(fileName)
    }

    static func save(_ plan: NativePlan) {
        // Without the App Group capability there is no container to write to.
        guard let url else { return }
        let shared = SharedPlan(
            next: plan.strings.next,
            place: plan.placeName,
            rtl: plan.rightToLeft,
            timeline: plan.timeline.map {
                .init(
                    id: $0.prayerId, name: $0.name, time: $0.timeText,
                    at: Double($0.atMs) / 1000, day: $0.day)
            },
            hijri: plan.hijri.map { .init(from: Double($0.fromMs) / 1000, text: $0.text) },
            fasts: plan.fasts.map {
                .init(start: Double($0.startMs) / 1000, end: Double($0.endMs) / 1000)
            },
            texts: .init(
                iftar: plan.strings.iftar,
                chooseCity: plan.strings.chooseCity,
                needsUpdate: plan.strings.needsUpdate,
                tapToOpen: plan.strings.tapToOpen)
        )
        if let data = try? JSONEncoder().encode(shared) {
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }
}

import ActivityKit
import SwiftUI
import WidgetKit

// MARK: Shared data

/// Same JSON shape as `SharedPlan.swift` in the ascend_native package.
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

    let next: String
    let place: String
    let rtl: Bool
    let timeline: [Entry]
    let hijri: [Hijri]

    static func load() -> SharedPlan? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.app.ascend.shared")
            .flatMap { try? Data(contentsOf: $0.appendingPathComponent("plan.json")) }
            .flatMap { try? JSONDecoder().decode(SharedPlan.self, from: $0) }
    }
}

// MARK: Widgets

struct PrayerEntry: TimelineEntry {
    let date: Date
    let nextLabel: String
    let next: SharedPlan.Entry?
    let hijri: String
    let place: String
    let rtl: Bool

    static let empty = PrayerEntry(
        date: .now, nextLabel: "", next: nil, hijri: "", place: "", rtl: false)
}

struct PrayerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry { .empty }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(entries().first ?? .empty)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let entries = entries()
        completion(Timeline(entries: entries.isEmpty ? [.empty] : entries, policy: .atEnd))
    }

    /// One entry now and one per prayer. Maghrib is among them, so the Hijri
    /// date flips on time with no background run.
    private func entries() -> [PrayerEntry] {
        guard let plan = SharedPlan.load() else { return [] }
        let now = Date.now
        let changes = plan.timeline.map { Date(timeIntervalSince1970: $0.at) }.filter { $0 > now }
        return ([now] + changes.prefix(24)).map { date in
            let seconds = date.timeIntervalSince1970
            return PrayerEntry(
                date: date,
                nextLabel: plan.next,
                next: plan.timeline.first { $0.at > seconds },
                hijri: plan.hijri.last { $0.from <= seconds }?.text ?? "",
                place: plan.place,
                rtl: plan.rtl
            )
        }
    }
}

struct PrayerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PrayerEntry

    var body: some View {
        Group {
            if let next = entry.next {
                content(next, at: Date(timeIntervalSince1970: next.at))
            } else {
                Text("Ascend")
            }
        }
        .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
        .ascendBackground()
    }

    @ViewBuilder
    private func content(_ next: SharedPlan.Entry, at date: Date) -> some View {
        switch family {
        case .accessoryInline:
            Text("\(next.name) \(next.time)")
        case .accessoryCircular:
            VStack(spacing: 0) {
                Text(next.name).font(.caption2).minimumScaleFactor(0.6)
                Text(next.time).font(.headline).minimumScaleFactor(0.6)
            }
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Text("\(entry.nextLabel) \(next.name)").font(.headline)
                Text(date, style: .timer).monospacedDigit()
                Text(entry.hijri).font(.caption2)
            }
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text("\(entry.nextLabel) \(next.name)").font(.headline)
                Text(next.time).font(.title).bold()
                Text(date, style: .timer).monospacedDigit().foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text(entry.hijri).font(.caption)
                Text(entry.place).font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension View {
    @ViewBuilder
    fileprivate func ascendBackground() -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(.background, for: .widget)
        } else {
            padding()
        }
    }
}

struct PrayerWidget: Widget {
    private var families: [WidgetFamily] {
        if #available(iOS 16.0, *) {
            return [
                .systemSmall, .systemMedium,
                .accessoryInline, .accessoryCircular, .accessoryRectangular,
            ]
        }
        return [.systemSmall, .systemMedium]
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AscendPrayer", provider: PrayerProvider()) {
            PrayerWidgetView(entry: $0)
        }
        .configurationDisplayName("Ascend")
        .supportedFamilies(families)
    }
}

// MARK: Live Activity

/// Identical to `PrayerActivity.swift` in the ascend_native package.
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

@available(iOS 16.1, *)
struct PrayerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AscendPrayerAttributes.self) { context in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(context.state.nextLabel) \(context.state.prayerName)").font(.headline)
                    Spacer()
                    Text(context.state.timeText).font(.headline)
                }
                ProgressView(timerInterval: context.state.start...context.state.end) {
                    EmptyView()
                } currentValueLabel: {
                    countdown(context.state)
                }
                Text(context.state.hijri).font(.caption).foregroundStyle(.secondary)
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(context.state.prayerName) }
                DynamicIslandExpandedRegion(.trailing) { Text(context.state.timeText) }
                DynamicIslandExpandedRegion(.bottom) { countdown(context.state) }
            } compactLeading: {
                Text(context.state.prayerName)
            } compactTrailing: {
                countdown(context.state).frame(maxWidth: 56)
            } minimal: {
                Image(systemName: "moon.fill")
            }
        }
    }

    private func countdown(_ state: AscendPrayerAttributes.ContentState) -> some View {
        Text(timerInterval: state.start...state.end, countsDown: true).monospacedDigit()
    }
}

@main
struct AscendWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerWidget()
        if #available(iOS 16.1, *) {
            PrayerLiveActivity()
        }
    }
}

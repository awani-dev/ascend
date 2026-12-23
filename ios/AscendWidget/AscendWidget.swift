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

    // Missing in plans stored before an update.
    let fasts: [Fast]?
    let texts: Texts?

    static func load() -> SharedPlan? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.app.ascend.shared")
            .flatMap { try? Data(contentsOf: $0.appendingPathComponent("plan.json")) }
            .flatMap { try? JSONDecoder().decode(SharedPlan.self, from: $0) }
    }
}

// MARK: Timeline

/// The prayers as they stand at one moment.
struct PrayerMoment {
    let next: SharedPlan.Entry
    /// When the prayer before it began, for the ring on the Lock Screen.
    let since: Date
    let prayers: [SharedPlan.Entry]
    let nextLabel: String
    let hijri: String
    let place: String
    /// The Maghrib that ends the current fast.
    let iftar: SharedPlan.Entry?
    let iftarLabel: String

    var nextDate: Date { Date(timeIntervalSince1970: next.at) }
    /// One countdown is enough when both end at Maghrib.
    var endsFast: Bool { iftar?.at == next.at }
    var title: String { endsFast ? "\(iftarLabel) \u{B7} \(next.name)" : next.name }
    var details: String {
        [hijri, place].filter { !$0.isEmpty }.joined(separator: " \u{B7} ")
    }

    static let sample: PrayerMoment = {
        let now = Date.now.timeIntervalSince1970
        let times = [
            ("fajr", "Fajr", "05:53", -21000.0), ("dhuhr", "Dhuhr", "12:16", 1980.0),
            ("asr", "Asr", "14:48", 11100.0), ("maghrib", "Maghrib", "17:06", 19380.0),
            ("isha", "Isha", "18:39", 24960.0),
        ].map { SharedPlan.Entry(id: $0.0, name: $0.1, time: $0.2, at: now + $0.3, day: "") }
        return PrayerMoment(
            next: times[1], since: Date(timeIntervalSince1970: times[0].at), prayers: times,
            nextLabel: "Next:", hijri: "14 Rajab 1448 AH", place: "Tunis", iftar: nil,
            iftarLabel: "Iftar")
    }()
}

struct PrayerEntry: TimelineEntry {
    enum Content {
        case prayers(PrayerMoment)
        /// The app has no city yet.
        case noCity(SharedPlan.Texts?)
        /// The stored times have run out.
        case outOfDate(SharedPlan.Texts?)
    }

    let date: Date
    let content: Content
    var rtl = false

    var hasPrayers: Bool {
        if case .prayers = content { return true }
        return false
    }
}

struct PrayerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(date: .now, content: .prayers(.sample))
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        let current = entry(at: .now, from: SharedPlan.load())
        // The widget gallery shows what a widget is for, even before setup.
        if context.isPreview, !current.hasPrayers {
            completion(placeholder(in: context))
        } else {
            completion(current)
        }
    }

    /// One entry now and one per prayer. Maghrib is among them, so the Hijri
    /// date changes on time without a run in the background.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let plan = SharedPlan.load()
        let now = Date.now
        let changes = (plan?.timeline ?? [])
            .map { Date(timeIntervalSince1970: $0.at) }
            .filter { $0 > now }
        let entries = ([now] + changes.prefix(24)).map { entry(at: $0, from: plan) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(at date: Date, from plan: SharedPlan?) -> PrayerEntry {
        guard let plan, !plan.place.isEmpty else {
            return PrayerEntry(date: date, content: .noCity(plan?.texts), rtl: plan?.rtl ?? false)
        }
        let seconds = date.timeIntervalSince1970
        guard let next = plan.timeline.first(where: { $0.at > seconds }) else {
            return PrayerEntry(date: date, content: .outOfDate(plan.texts), rtl: plan.rtl)
        }
        let fast = plan.fasts?.first { $0.start <= seconds && seconds < $0.end }
        let before = plan.timeline.last { $0.at <= seconds }?.at ?? seconds
        let moment = PrayerMoment(
            next: next,
            since: Date(timeIntervalSince1970: before),
            prayers: plan.timeline.filter { $0.day == next.day && $0.id != "sunrise" },
            nextLabel: plan.next,
            hijri: plan.hijri.last { $0.from <= seconds }?.text ?? "",
            place: plan.place,
            iftar: fast.flatMap { fast in plan.timeline.first { $0.at == fast.end } },
            iftarLabel: plan.texts?.iftar ?? "Iftar"
        )
        return PrayerEntry(date: date, content: .prayers(moment), rtl: plan.rtl)
    }
}

// MARK: Pieces

extension Color {
    /// The app's own green, dark on light and light on dark.
    fileprivate static let ascend = Color(
        UIColor {
            $0.userInterfaceStyle == .dark
                ? UIColor(red: 0.51, green: 0.84, blue: 0.77, alpha: 1)
                : UIColor(red: 0, green: 0.42, blue: 0.36, alpha: 1)
        })
}

extension SharedPlan.Entry {
    fileprivate var symbol: String {
        switch id {
        case "fajr": return "sunrise"
        case "dhuhr": return "sun.max"
        case "asr": return "sun.min"
        case "maghrib": return "sunset"
        default: return "moon"
        }
    }
}

/// The time left. iOS counts it down without waking the app.
private struct Countdown: View {
    let from: Date
    let to: Date

    var body: some View {
        Text(timerInterval: min(from, to)...to, countsDown: true)
            .monospacedDigit()
            .foregroundStyle(Color.ascend)
            .widgetAccentable()
    }
}

/// The next prayer on the left and the time left on the right.
private struct Header: View {
    let moment: PrayerMoment
    let now: Date
    let details: String

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(moment.title) \u{B7} \(moment.next.time)").font(.headline)
                if !details.isEmpty {
                    Text(details).font(.caption).foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            // A timer takes all the width it is offered.
            Countdown(from: now, to: moment.nextDate)
                .font(.title3.bold())
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 92, alignment: .trailing)
        }
    }
}

/// Behind the next prayer. Faint enough for the tinted and clear styles too.
private struct Highlight: View {
    let isOn: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.ascend.opacity(isOn ? 0.16 : 0))
            .widgetAccentable()
    }
}

/// Before a city is chosen, or once the times have run out.
private struct Message: View {
    @Environment(\.widgetFamily) private var family
    let title: Text
    let hint: Text

    var body: some View {
        switch family {
        case .accessoryInline:
            title
        case .accessoryCircular:
            Image(systemName: "location")
        default:
            VStack(alignment: .leading, spacing: 2) {
                title.font(.headline)
                hint.font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    init(noCity texts: SharedPlan.Texts?) {
        title = texts.map { Text($0.chooseCity) } ?? Text("Choose your city")
        hint = texts.map { Text($0.tapToOpen) } ?? Text("Tap to open Ascend")
    }

    init(outOfDate texts: SharedPlan.Texts?) {
        title = texts.map { Text($0.needsUpdate) } ?? Text("Times need an update")
        hint = texts.map { Text($0.tapToOpen) } ?? Text("Tap to open Ascend")
    }
}

/// What both widgets share: the three states, the direction and the link.
private struct WidgetFrame<Content: View>: View {
    let entry: PrayerEntry
    @ViewBuilder let content: (PrayerMoment) -> Content

    var body: some View {
        Group {
            switch entry.content {
            case .prayers(let moment): content(moment)
            case .noCity(let texts): Message(noCity: texts)
            case .outOfDate(let texts): Message(outOfDate: texts)
            }
        }
        .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
        .widgetURL(URL(string: "ascend://open/"))
        .ascendBackground()
    }
}

extension View {
    @ViewBuilder
    fileprivate func ascendBackground() -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(.background, for: .widget)
        } else {
            modifier(OlderPadding())
        }
    }
}

/// Since iOS 17 the system adds the margins itself.
private struct OlderPadding: ViewModifier {
    @Environment(\.widgetFamily) private var family

    func body(content: Content) -> some View {
        switch family {
        case .systemSmall, .systemMedium, .systemLarge: content.padding()
        default: content
        }
    }
}

// MARK: Next prayer

struct NextPrayerView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PrayerEntry

    var body: some View {
        WidgetFrame(entry: entry) { moment in
            switch family {
            case .accessoryInline:
                Label("\(moment.next.name) \(moment.next.time)", systemImage: moment.next.symbol)
            case .accessoryCircular:
                circle(moment)
            case .accessoryRectangular:
                rectangle(moment)
            default:
                small(moment)
            }
        }
    }

    /// A ring that empties until the prayer, around its time.
    private func circle(_ moment: PrayerMoment) -> some View {
        ProgressView(
            timerInterval: moment.since...moment.nextDate, countsDown: true
        ) {
            EmptyView()
        } currentValueLabel: {
            VStack(spacing: 0) {
                Image(systemName: moment.next.symbol).font(.caption2)
                Text(moment.next.time)
                    .font(.caption.bold())
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
            }
        }
        .progressViewStyle(.circular)
        .widgetAccentable()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(moment.nextLabel) \(moment.next.name), \(moment.next.time)")
    }

    private func rectangle(_ moment: PrayerMoment) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Label("\(moment.title) \(moment.next.time)", systemImage: moment.next.symbol)
                .font(.headline)
                .widgetAccentable()
            Countdown(from: entry.date, to: moment.nextDate).font(.body)
            if !moment.hijri.isEmpty {
                Text(moment.hijri).font(.caption).foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func small(_ moment: PrayerMoment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: moment.next.symbol)
                .font(.title3)
                .foregroundStyle(Color.ascend)
                .widgetAccentable()
                .accessibilityHidden(true)
                .padding(.bottom, 4)
            Text(moment.title).font(.headline)
            Text(moment.next.time).font(.largeTitle).monospacedDigit()
            Countdown(from: entry.date, to: moment.nextDate).font(.headline)
            Spacer(minLength: 2)
            Text(moment.hijri).font(.caption).foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The kind is part of every widget already placed.
struct NextPrayerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AscendPrayer", provider: PrayerProvider()) {
            NextPrayerView(entry: $0)
        }
        .configurationDisplayName("Next prayer")
        .description("The next prayer, its time and how long is left.")
        .supportedFamilies([
            .systemSmall, .accessoryInline, .accessoryCircular, .accessoryRectangular,
        ])
    }
}

// MARK: Today's prayers

struct DayView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PrayerEntry

    var body: some View {
        WidgetFrame(entry: entry) { moment in
            if family == .systemLarge {
                large(moment)
            } else {
                medium(moment)
            }
        }
    }

    /// Side by side. During a fast, iftar takes the place of the date.
    private func medium(_ moment: PrayerMoment) -> some View {
        VStack(spacing: 8) {
            Header(moment: moment, now: entry.date, details: fastLine(moment) ?? moment.details)
            HStack(spacing: 2) {
                ForEach(moment.prayers, id: \.id) { prayer in
                    let isNext = prayer.at == moment.next.at
                    VStack(spacing: 3) {
                        Image(systemName: prayer.symbol)
                            .font(.body)
                            .foregroundStyle(isNext ? Color.ascend : Color.secondary)
                        Text(prayer.name).font(.caption2)
                        Text(prayer.time).font(.caption.weight(.semibold)).monospacedDigit()
                    }
                    .foregroundStyle(isNext ? Color.ascend : Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Highlight(isOn: isNext))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(prayer, moment))
                }
            }
        }
    }

    private func fastLine(_ moment: PrayerMoment) -> String? {
        guard let iftar = moment.iftar, !moment.endsFast else { return nil }
        return "\(moment.iftarLabel) \u{B7} \(iftar.time)"
    }

    private func large(_ moment: PrayerMoment) -> some View {
        VStack(spacing: 8) {
            Header(moment: moment, now: entry.date, details: moment.details)
            VStack(spacing: 2) {
                ForEach(moment.prayers, id: \.id) { prayer in
                    let isNext = prayer.at == moment.next.at
                    HStack(spacing: 12) {
                        Image(systemName: prayer.symbol)
                            .frame(width: 24)
                            .foregroundStyle(isNext ? Color.ascend : Color.secondary)
                        Text(prayer.name)
                        Spacer()
                        Text(prayer.time).monospacedDigit()
                    }
                    .font(isNext ? .body.weight(.semibold) : .body)
                    .foregroundStyle(isNext ? Color.ascend : Color.primary)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Highlight(isOn: isNext))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(prayer, moment))
                }
            }
            if let iftar = moment.iftar, let line = fastLine(moment) {
                HStack(spacing: 12) {
                    Image(systemName: "sunset").frame(width: 24)
                        .foregroundStyle(Color.ascend)
                    Text(line)
                    Spacer()
                    Countdown(from: entry.date, to: Date(timeIntervalSince1970: iftar.at))
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 84, alignment: .trailing)
                }
                .font(.callout.weight(.medium))
                .lineLimit(1)
                .padding(.horizontal, 12)
            }
        }
    }

    private func spoken(_ prayer: SharedPlan.Entry, _ moment: PrayerMoment) -> String {
        let label = "\(prayer.name), \(prayer.time)"
        return prayer.at == moment.next.at ? "\(moment.nextLabel) \(label)" : label
    }
}

struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AscendDay", provider: PrayerProvider()) {
            DayView(entry: $0)
        }
        .configurationDisplayName("Today\u{2019}s prayers")
        .description("All five prayer times, with the next one marked.")
        .supportedFamilies([.systemMedium, .systemLarge])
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
        NextPrayerWidget()
        DayWidget()
        if #available(iOS 16.1, *) {
            PrayerLiveActivity()
        }
    }
}

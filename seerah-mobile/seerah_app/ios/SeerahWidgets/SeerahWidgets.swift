import AppIntents
import SwiftUI
import WidgetKit

// Home-screen widgets for The Muslim Man (iOS).
//
// The Flutter app works out every word (language, theme, progress) and saves
// it as plain strings in the shared App Group: hw_<kind>_label / _title /
// _sub / _foot, plus the colors hw_bg / hw_accent / hw_text / hw_muted. This
// file only shows them. The prayer widget also reads hw_prayer_json so the
// countdown keeps running and moves to the next prayer without the app open.
//
// The Android widgets (android/app/src/main/kotlin/.../widgets) read the very
// same keys, so both platforms always say the same thing.

private let appGroup = "group.com.themuslimman.seerah"
private let urlScheme = "seerahwidget"

// MARK: - Shared data

private struct PrayerTime {
    let name: String
    let at: Date
    let label: String
}

struct SeerahEntry: TimelineEntry {
    let date: Date
    let kind: String
    let label: String
    let title: String
    let sub: String
    let foot: String
    let progress: Double?
    let countdownTo: Date?
    let rtl: Bool
    let bg: Color
    let accent: Color
    let text: Color
    let muted: Color
}

private extension Color {
    /// Reads "AARRGGBB" (what the Flutter app writes). Falls back if it is bad.
    init(hex: String?, fallback: String) {
        let raw = (hex ?? fallback).trimmingCharacters(in: .whitespaces)
        var value: UInt64 = 0
        if raw.count == 8, Scanner(string: raw).scanHexInt64(&value) {
            // ok
        } else {
            _ = Scanner(string: fallback).scanHexInt64(&value)
        }
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: Double((value >> 24) & 0xFF) / 255
        )
    }
}

private func readPrayers(_ defaults: UserDefaults?) -> [PrayerTime] {
    guard let json = defaults?.string(forKey: "hw_prayer_json"),
          let data = json.data(using: .utf8),
          let raw = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
    else { return [] }
    return raw.compactMap { item in
        guard let name = item["n"] as? String else { return nil }
        let ms: Double
        if let n = item["t"] as? NSNumber {
            ms = n.doubleValue
        } else {
            return nil
        }
        return PrayerTime(
            name: name,
            at: Date(timeIntervalSince1970: ms / 1000),
            label: (item["l"] as? String) ?? ""
        )
    }.sorted { $0.at < $1.at }
}

private func makeEntry(kind: String, at date: Date, prayer: PrayerTime? = nil) -> SeerahEntry {
    let d = UserDefaults(suiteName: appGroup)
    func s(_ key: String) -> String { d?.string(forKey: key) ?? "" }

    var label = s("hw_\(kind)_label")
    var title = s("hw_\(kind)_title")
    var sub = s("hw_\(kind)_sub")
    let foot = s("hw_\(kind)_foot")
    var countdown: Date? = nil

    if label.isEmpty {
        label = SeerahDefaults.label(kind)
    }

    if kind == "prayer" {
        if let prayer = prayer {
            title = prayer.name
            sub = prayer.label
            countdown = prayer.at
        } else {
            let json = d?.string(forKey: "hw_prayer_json")
            title = (json == nil || json == "[]") ? s("hw_prayer_empty") : s("hw_prayer_stale")
            sub = ""
        }
    }

    var progress: Double? = nil
    if kind == "seerah", let p = Double(s("hw_seerah_progress")) {
        progress = min(max(p, 0), 1)
    }

    return SeerahEntry(
        date: date,
        kind: kind,
        label: label,
        title: title,
        sub: sub,
        foot: foot,
        progress: progress,
        countdownTo: countdown,
        rtl: s("hw_rtl") == "1",
        bg: Color(hex: d?.string(forKey: "hw_bg"), fallback: "FF141414"),
        accent: Color(hex: d?.string(forKey: "hw_accent"), fallback: "FFD4A017"),
        text: Color(hex: d?.string(forKey: "hw_text"), fallback: "FFFFFFFF"),
        muted: Color(hex: d?.string(forKey: "hw_muted"), fallback: "FF9A9A9A")
    )
}

private enum SeerahDefaults {
    static func label(_ kind: String) -> String {
        switch kind {
        case "prayer": return "Next prayer"
        case "quran": return "Continue reading"
        case "dua": return "Du'a for today"
        case "loved": return "Make du'a for"
        case "name": return "Name of Allah"
        case "seerah": return "Daily Seerah"
        case "tasbeeh": return "Tasbeeh"
        default: return ""
        }
    }
}

// MARK: - Timeline

struct SeerahProvider: TimelineProvider {
    let kind: String

    func placeholder(in context: Context) -> SeerahEntry {
        makeEntry(kind: kind, at: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (SeerahEntry) -> Void) {
        completion(entries(from: Date()).first ?? makeEntry(kind: kind, at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SeerahEntry>) -> Void) {
        let now = Date()
        let list = entries(from: now)
        if kind == "prayer", let last = readPrayers(UserDefaults(suiteName: appGroup)).last, last.at > now {
            // After the last saved prayer there is nothing newer to show. Ask for
            // fresh data then (the app also pushes new data whenever it opens).
            completion(Timeline(entries: list, policy: .after(last.at.addingTimeInterval(60))))
        } else {
            completion(Timeline(entries: list, policy: .after(now.addingTimeInterval(30 * 60))))
        }
    }

    /// One entry now, plus (for prayer) one at the moment each prayer begins,
    /// so the widget switches to the next prayer on its own.
    private func entries(from now: Date) -> [SeerahEntry] {
        guard kind == "prayer" else {
            return [makeEntry(kind: kind, at: now)]
        }
        let upcoming = readPrayers(UserDefaults(suiteName: appGroup)).filter { $0.at > now }
        guard let first = upcoming.first else {
            return [makeEntry(kind: kind, at: now)]
        }
        var out = [makeEntry(kind: kind, at: now, prayer: first)]
        // Cap the count so the timeline stays small.
        for (i, prayer) in upcoming.prefix(12).enumerated() {
            let next = i + 1 < upcoming.count ? upcoming[i + 1] : nil
            if let next = next {
                out.append(makeEntry(kind: kind, at: prayer.at.addingTimeInterval(1), prayer: next))
            }
        }
        return out
    }
}

// MARK: - Views

private extension View {
    /// Home-screen widgets get the app's theme color. Lock Screen widgets keep
    /// the system's own look, so they get no colored panel.
    @ViewBuilder
    func seerahBackground(_ color: Color, lockScreen: Bool = false) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(lockScreen ? Color.clear : color, for: .widget)
        } else if lockScreen {
            self
        } else {
            self.background(color)
        }
    }
}

struct SeerahWidgetView: View {
    let entry: SeerahEntry
    @Environment(\.widgetFamily) private var family

    private var centered: Bool { entry.kind == "name" }
    private var arabicTitle: Bool {
        entry.kind == "name" || entry.kind == "tasbeeh" || entry.kind == "dua"
    }

    private var titleSize: CGFloat {
        let small = family == .systemSmall
        switch entry.kind {
        case "name": return small ? 30 : 36
        case "tasbeeh", "dua": return small ? 17 : 22
        default: return small ? 19 : 24
        }
    }

    var body: some View {
        linked(content)
            .environment(\.layoutDirection, entry.rtl ? .rightToLeft : .leftToRight)
            .seerahBackground(entry.bg, lockScreen: onLockScreen)
    }

    private var onLockScreen: Bool {
        family == .accessoryInline
            || family == .accessoryCircular
            || family == .accessoryRectangular
    }

    @ViewBuilder
    private var content: some View {
        if family == .accessoryInline {
            Text(entry.title.isEmpty ? entry.label : entry.title)
                .lineLimit(1)
        } else if family == .accessoryCircular {
            VStack(spacing: 1) {
                Text(entry.label)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(entry.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(entry.title.isEmpty ? entry.sub : entry.title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(entry.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if family == .accessoryRectangular {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(entry.accent)
                    .lineLimit(1)
                Text(entry.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(entry.text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .environment(\.layoutDirection, entry.kind == "tasbeeh" ? .rightToLeft : (entry.rtl ? .rightToLeft : .leftToRight))
                if !entry.sub.isEmpty {
                    Text(entry.sub)
                        .font(.system(size: 12))
                        .foregroundColor(entry.muted)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            homeScreen
        }
    }

    private var homeScreen: some View {
        VStack(alignment: centered ? .center : .leading, spacing: 4) {
            Text(entry.label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(entry.accent)
                .lineLimit(1)

            if !entry.title.isEmpty {
                let title = Text(entry.title)
                    .font(.system(size: titleSize, weight: .bold))
                    .foregroundColor(entry.text)
                    .lineLimit(entry.kind == "tasbeeh" ? 8 : (arabicTitle ? 3 : 2))
                    .minimumScaleFactor(entry.kind == "tasbeeh" ? 0.4 : 0.7)
                if entry.kind == "tasbeeh" {
                    // Arabic reads from the right, even when the rest of the
                    // widget follows a left-to-right app language.
                    title
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .environment(\.layoutDirection, .rightToLeft)
                } else {
                    title.multilineTextAlignment(centered ? .center : .leading)
                }
            }

            if let target = entry.countdownTo {
                Text(target, style: .timer)
                    .font(.system(size: family == .systemSmall ? 22 : 26, weight: .semibold).monospacedDigit())
                    .foregroundColor(entry.accent)
                    .lineLimit(1)
            }

            if !entry.sub.isEmpty {
                Text(entry.sub)
                    .font(.system(size: 14))
                    .foregroundColor(entry.muted)
                    .lineLimit(entry.kind == "dua" ? 3 : 2)
                    .multilineTextAlignment(centered ? .center : .leading)
            }

            if let progress = entry.progress {
                ProgressView(value: progress)
                    .tint(entry.accent)
            }

            if !entry.foot.isEmpty {
                Text(entry.foot)
                    .font(.system(size: 12))
                    .foregroundColor(entry.muted)
                    .lineLimit(entry.kind == "tasbeeh" ? 2 : 1)
                    .minimumScaleFactor(entry.kind == "tasbeeh" ? 0.8 : 1)
                    .multilineTextAlignment(centered ? .center : .leading)
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: centered ? .center : .leading
        )
    }

    /// Tasbeeh counts in place. Every other widget opens its page.
    /// The `homeWidget` query is required: without it iOS drops the tap.
    @ViewBuilder
    private func linked<V: View>(_ view: V) -> some View {
        // Counting needs the dhikr list the app shares. Until the app has been
        // opened once after an update there is none, so the tap opens the app.
        // Counting from the widget is Premium: without it, a tap opens the app.
        let shared = UserDefaults(suiteName: appGroup)
        let canCount = shared?.string(forKey: "hw_tasbeeh_state") != nil
            && shared?.string(forKey: "hw_premium") == "1"
        if entry.kind == "tasbeeh" && canCount {
            if #available(iOS 17.0, *) {
                Button(intent: TasbeehTapIntent()) {
                    view.frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)
            } else {
                view.widgetURL(SeerahLinks.open("tasbeeh"))
            }
        } else {
            view.widgetURL(SeerahLinks.open(entry.kind))
        }
    }
}

private enum SeerahLinks {
    static func open(_ kind: String) -> URL? {
        URL(string: "\(urlScheme)://\(kind)?homeWidget=1")
    }
}

/// Counts one dhikr from a widget tap and, at the goal, moves to the next.
private enum TasbeehCounter {
    private static var lastTap = Date.distantPast

    static func tap() {
        let now = Date()
        if now.timeIntervalSince(lastTap) < 0.12 { return }
        lastTap = now
        let defaults = UserDefaults(suiteName: appGroup)
        // A tap queued from before Premium ended must not count.
        guard defaults?.string(forKey: "hw_premium") == "1" else { return }
        guard let raw = defaults?.string(forKey: "hw_tasbeeh_state"),
              let data = raw.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return }
        var json = parsed
        let order = (json["order"] as? [Any] ?? []).compactMap { $0 as? String }
        guard !order.isEmpty else { return }
        var id = json["dhikrId"] as? String ?? order[0]
        if !order.contains(id) { id = order[0] }
        var counts = intMap(json["counts"])
        let goals = intMap(json["goals"])
        var rounds = intMap(json["rounds"])
        let already = goals[id] ?? 33
        if already > 0 && (counts[id] ?? 0) >= already {
            if (counts[id] ?? 0) > already { counts[id] = already }
            let at = order.firstIndex(of: id) ?? 0
            id = order[(at + 1) % order.count]
        }
        let started = id
        let goal = goals[started] ?? 33
        var count = (counts[started] ?? 0) + 1
        if goal > 0 && count > goal { count = goal }
        counts[started] = count
        if goal > 0 && count >= goal {
            rounds[started] = (rounds[started] ?? 0) + 1
            let at = order.firstIndex(of: started) ?? 0
            id = order[(at + 1) % order.count]
            let nextGoal = goals[id] ?? 33
            if nextGoal > 0 && (counts[id] ?? 0) >= nextGoal { counts[id] = 0 }
        }
        let clock = Int64(Date().timeIntervalSince1970 * 1000)
        let current = (json["rev"] as? NSNumber)?.int64Value ?? 0
        json["rev"] = max(clock, current + 1)
        json["dhikrId"] = id
        json["counts"] = counts
        json["rounds"] = rounds
        guard let out = try? JSONSerialization.data(withJSONObject: json),
              let text = String(data: out, encoding: .utf8)
        else { return }
        defaults?.set(text, forKey: "hw_tasbeeh_state")
        let arabic = stringMap(json["arabic"])[id] ?? ""
        let foot = stringMap(json["foot"])[id] ?? ""
        let shown = counts[id] ?? 0
        let shownGoal = goals[id] ?? 33
        defaults?.set(arabic, forKey: "hw_tasbeeh_title")
        defaults?.set(shownGoal > 0 ? "\(shown) / \(shownGoal)" : "\(shown)", forKey: "hw_tasbeeh_sub")
        defaults?.set(foot, forKey: "hw_tasbeeh_foot")
        WidgetCenter.shared.reloadTimelines(ofKind: "SeerahTasbeehWidget")
    }

    private static func stringMap(_ raw: Any?) -> [String: String] {
        guard let map = raw as? [String: Any] else { return [:] }
        var out: [String: String] = [:]
        for (key, value) in map {
            if let text = value as? String {
                out[key] = text
            }
        }
        return out
    }

    private static func intMap(_ raw: Any?) -> [String: Int] {
        guard let map = raw as? [String: Any] else { return [:] }
        var out: [String: Int] = [:]
        for (key, value) in map {
            if let number = value as? NSNumber {
                out[key] = number.intValue
            }
        }
        return out
    }
}

@available(iOS 17.0, *)
private struct TasbeehTapIntent: AppIntent {
    static let title: LocalizedStringResource = "Count tasbeeh"
    static let isDiscoverable: Bool = false
    static let openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        TasbeehCounter.tap()
        return .result()
    }
}

// MARK: - Widgets

private func seerahConfig(
    kind: String,
    dataKind: String,
    name: String,
    description: String
) -> some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: SeerahProvider(kind: dataKind)) { entry in
        SeerahWidgetView(entry: entry)
    }
    .configurationDisplayName(name)
    .description(description)
    .supportedFamilies([
        .systemSmall,
        .systemMedium,
        .accessoryInline,
        .accessoryCircular,
        .accessoryRectangular,
    ])
}

// The `kind` strings must match the iOS names in home_widget_service.dart.

struct SeerahPrayerWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahPrayerWidget", dataKind: "prayer",
            name: "Next prayer",
            description: "The next prayer and a countdown to it."
        )
    }
}

struct SeerahQuranWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahQuranWidget", dataKind: "quran",
            name: "Continue reading",
            description: "Pick up the Qur'an where you stopped."
        )
    }
}

struct SeerahDuaWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahDuaWidget", dataKind: "dua",
            name: "Du'a for today",
            description: "A new du'a each day."
        )
    }
}

struct SeerahLovedWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahLovedWidget", dataKind: "loved",
            name: "Remember a loved one",
            description: "A gentle reminder to make du'a for someone you love."
        )
    }
}

struct SeerahNameWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahNameWidget", dataKind: "name",
            name: "Name of Allah",
            description: "One of the 99 Names each day."
        )
    }
}

struct SeerahSeerahWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahSeerahWidget", dataKind: "seerah",
            name: "Daily Seerah",
            description: "Your next lesson and how far you have come."
        )
    }
}

struct SeerahTasbeehWidget: Widget {
    var body: some WidgetConfiguration {
        seerahConfig(
            kind: "SeerahTasbeehWidget", dataKind: "tasbeeh",
            name: "Quick tasbeeh",
            description: "Tap to count. It moves to the next dhikr when you finish. Also on the Lock Screen."
        )
    }
}

@main
struct SeerahWidgetsBundle: WidgetBundle {
    var body: some Widget {
        SeerahPrayerWidget()
        SeerahQuranWidget()
        SeerahDuaWidget()
        SeerahLovedWidget()
        SeerahNameWidget()
        SeerahSeerahWidget()
        SeerahTasbeehWidget()
    }
}

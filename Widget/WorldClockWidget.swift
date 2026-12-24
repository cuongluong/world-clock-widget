import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Configuration

struct WorldClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "World Clock"
    static var description = IntentDescription("Choose your cities. Small shows 4 and large 6. Medium holds 12 and shows 4 at a time.")

    @Parameter(title: "Cities", size: [
        .systemSmall: IntentCollectionSize(min: 1, max: 4),
        .systemMedium: IntentCollectionSize(min: 1, max: 12),
        .systemLarge: IntentCollectionSize(min: 1, max: 6),
    ])
    var cities: [CityEntity]?

    init() {}
}

// MARK: - Next four cities

/// Flips a medium widget with more than four cities to its next group.
struct NextCitiesIntent: AppIntent {
    static var title: LocalizedStringResource = "Show Next Cities"
    static var isDiscoverable = false

    @Parameter(title: "City List")
    var listKey: String

    init() {}
    init(listKey: String) { self.listKey = listKey }

    func perform() async throws -> some IntentResult {
        PageStore.advance(listKey)
        return .result()
    }
}

/// Remembers which group each list of cities is on. Widgets with the same
/// cities share a group; iOS reloads them after the button runs.
enum PageStore {
    static func turns(_ listKey: String) -> Int { UserDefaults.standard.integer(forKey: listKey) }
    static func advance(_ listKey: String) { UserDefaults.standard.set((turns(listKey) + 1) % 6, forKey: listKey) }
}

struct CityPage {
    let cities: [CityEntity]
    let index: Int
    let count: Int
    let slots: Int
}

// MARK: - Timeline

struct ClockEntry: TimelineEntry {
    let date: Date
    let cities: [CityEntity]
    var turns = 0

    var listKey: String { "page|" + cities.map(\.id).joined(separator: "|") }

    /// The cities to show now. Only the medium widget is split into groups.
    func page(for family: WidgetFamily) -> CityPage {
        let size = family == .systemMedium ? 4 : max(cities.count, 1)
        let count = max(1, (cities.count + size - 1) / size)
        let index = turns % count
        let shown = Array(cities.dropFirst(index * size).prefix(size))
        // Two columns, so an odd number of cities leaves one empty cell.
        let slots = count > 1 ? size : max(1, shown.count)
        return CityPage(cities: shown, index: index, count: count, slots: slots)
    }
}

struct ClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: .now, cities: Self.cities(from: [], family: context.family))
    }

    func snapshot(for configuration: WorldClockIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: .now, cities: Self.cities(from: configuration.cities ?? [], family: context.family))
    }

    /// One entry per minute for the next hour, then iOS asks for a new timeline.
    func timeline(for configuration: WorldClockIntent, in context: Context) async -> Timeline<ClockEntry> {
        let cities = Self.cities(from: configuration.cities ?? [], family: context.family)
        let start = Calendar.current.dateInterval(of: .minute, for: .now)?.start ?? .now
        let turns = PageStore.turns(ClockEntry(date: start, cities: cities).listKey)
        let entries = (0..<60).map { minute in
            ClockEntry(date: start.addingTimeInterval(Double(minute) * 60), cities: cities, turns: turns)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    static func cities(from chosen: [CityEntity], family: WidgetFamily) -> [CityEntity] {
        let capacity: Int
        switch family {
        case .systemLarge: capacity = 6
        case .systemMedium: capacity = 12
        default: capacity = 4
        }
        // Until cities are chosen, a medium widget shows just one group.
        return chosen.isEmpty
            ? Array(CityCatalog.defaults.prefix(min(capacity, family == .systemLarge ? 6 : 4)))
            : Array(chosen.prefix(capacity))
    }
}

// MARK: - Widget

struct WorldClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WorldClock", intent: WorldClockIntent.self, provider: ClockProvider()) { entry in
            WorldClockView(entry: entry)
                .containerBackground(for: .widget) { WorldClockBackground(entry: entry) }
        }
        .configurationDisplayName("World Clock")
        .description("The time in up to 12 cities, each colored by its time of day.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

@main
struct WorldClockBundle: WidgetBundle {
    var body: some Widget {
        WorldClockWidget()
    }
}

// MARK: - Previews

#Preview("Small", as: .systemSmall) {
    WorldClockWidget()
} timeline: {
    ClockEntry(date: .now, cities: ClockProvider.cities(from: [], family: .systemSmall))
}

#Preview("Medium", as: .systemMedium) {
    WorldClockWidget()
} timeline: {
    ClockEntry(date: .now, cities: ClockProvider.cities(from: [], family: .systemMedium))
}

#Preview("Large", as: .systemLarge) {
    WorldClockWidget()
} timeline: {
    ClockEntry(date: .now, cities: ClockProvider.cities(from: [], family: .systemLarge))
}

#Preview("Medium, two groups", as: .systemMedium) {
    WorldClockWidget()
} timeline: {
    ClockEntry(date: .now, cities: Array(CityCatalog.featured.prefix(7)))
    ClockEntry(date: .now, cities: Array(CityCatalog.featured.prefix(7)), turns: 1)
}

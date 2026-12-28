import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Timeline

struct ClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: .now, cities: Self.cities(from: [], family: context.family))
    }

    func snapshot(for configuration: WorldClockIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: .now, cities: Self.cities(for: configuration, family: context.family))
    }

    /// One entry per minute for the next hour, then iOS asks for a new timeline.
    func timeline(for configuration: WorldClockIntent, in context: Context) async -> Timeline<ClockEntry> {
        let cities = Self.cities(for: configuration, family: context.family)
        let start = Calendar.current.dateInterval(of: .minute, for: .now)?.start ?? .now
        let turns = PageStore.turns(ClockEntry(date: start, cities: cities).listKey)
        let entries = (0..<60).map { minute in
            ClockEntry(date: start.addingTimeInterval(Double(minute) * 60), cities: cities, turns: turns)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    /// The app's list, else the widget's own list, else the defaults.
    static func cities(for configuration: WorldClockIntent, family: WidgetFamily) -> [CityEntity] {
        let own = configuration.cities ?? []
        let chosen = configuration.usesAppCities ? CityStore.load() ?? own : own
        return cities(from: chosen, family: family)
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
        AppIntentConfiguration(kind: widgetKind, intent: WorldClockIntent.self, provider: ClockProvider()) { entry in
            WidgetFace(entry: entry)
        }
        .configurationDisplayName("World Clock")
        .description("The time in up to 12 cities, each shown as a window onto its sky.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

private struct WidgetFace: View {
    @Environment(\.widgetFamily) private var family
    let entry: ClockEntry

    var body: some View {
        WorldClockView(entry: entry, family: family)
            .containerBackground(for: .widget) { WorldClockBackground(entry: entry, family: family) }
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

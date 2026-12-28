import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Configuration

struct WorldClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "World Clock"
    static var description = IntentDescription("Choose your cities. Small shows 2, medium 4 and large 6.")

    @Parameter(title: "Cities", size: [.systemSmall: 2, .systemMedium: 4, .systemLarge: 6])
    var cities: [CityEntity]?

    init() {}
}

// MARK: - Timeline

struct ClockEntry: TimelineEntry {
    let date: Date
    let cities: [CityEntity]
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
        let entries = (0..<60).map { minute in
            ClockEntry(date: start.addingTimeInterval(Double(minute) * 60), cities: cities)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    static func cities(from chosen: [CityEntity], family: WidgetFamily) -> [CityEntity] {
        let capacity: Int
        switch family {
        case .systemLarge: capacity = 6
        case .systemMedium: capacity = 4
        default: capacity = 2
        }
        return Array((chosen.isEmpty ? CityCatalog.defaults : chosen).prefix(capacity))
    }
}

// MARK: - Widget

struct WorldClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WorldClock", intent: WorldClockIntent.self, provider: ClockProvider()) { entry in
            WorldClockView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName("World Clock")
        .description("The time in up to 6 cities, each shown as a window onto its sky.")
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

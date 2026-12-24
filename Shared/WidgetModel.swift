import AppIntents
import SwiftUI
import WidgetKit

let widgetKind = "WorldClock"

// MARK: - Configuration

struct WorldClockIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "World Clock"
    static var description = IntentDescription("Use the cities from the app, or choose different ones for this widget.")

    @Parameter(title: "Use Cities From the App", default: true)
    var usesAppCities: Bool

    @Parameter(title: "Cities", size: [
        .systemSmall: IntentCollectionSize(min: 1, max: 4),
        .systemMedium: IntentCollectionSize(min: 1, max: 12),
        .systemLarge: IntentCollectionSize(min: 1, max: 6),
    ])
    var cities: [CityEntity]?

    init() {}

    /// The widget's own list only shows once the app's list is switched off.
    static var parameterSummary: some ParameterSummary {
        When(\.$usesAppCities, .equalTo, true) {
            Summary { \.$usesAppCities }
        } otherwise: {
            Summary {
                \.$usesAppCities
                \.$cities
            }
        }
    }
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

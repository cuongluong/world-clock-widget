import Foundation

/// The cities chosen in the app, kept where the widget can read them.
enum CityStore {
    static let limit = 12
    private static let key = "cities"

    /// The app and the widget share this through the App Group in project.yml.
    private static let shared: UserDefaults? = {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String else { return nil }
        return UserDefaults(suiteName: group)
    }()

    /// nil until cities have been chosen in the app.
    static func load() -> [CityEntity]? {
        guard let ids = shared?.stringArray(forKey: key) else { return nil }
        let cities = ids.compactMap(CityCatalog.city(id:))
        return cities.isEmpty ? nil : cities
    }

    static func save(_ cities: [CityEntity]) {
        shared?.set(cities.map(\.id), forKey: key)
    }
}

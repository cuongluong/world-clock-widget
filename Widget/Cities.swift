import AppIntents
import Foundation

/// A city the widget can show. The id joins the time zone and the city name,
/// so two cities in the same zone (New York and Boston) stay distinct.
/// Latitude and longitude place the sun in that city's sky.
struct CityEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "City"
    static let defaultQuery = CityQuery()

    let id: String
    let name: String
    let timeZoneID: String
    let latitude: Double
    let longitude: Double

    init(name: String, zone: String, latitude: Double, longitude: Double) {
        self.id = "\(zone)#\(name)"
        self.name = name
        self.timeZoneID = zone
        self.latitude = latitude
        self.longitude = longitude
    }

    /// For time zones without known coordinates: longitude from the zone's
    /// offset (15° per hour) and a latitude guessed from its region.
    init(name: String, approximateZone zone: String) {
        let tz = TimeZone(identifier: zone) ?? .current
        let southern = ["Australia/", "Antarctica/", "America/Argentina", "America/Santiago",
                        "America/Sao_Paulo", "America/Montevideo", "Africa/Johannesburg",
                        "Africa/Maputo", "Africa/Harare", "Indian/", "Pacific/Auckland",
                        "Pacific/Fiji", "Pacific/Tahiti"]
        let isSouth = southern.contains { zone.hasPrefix($0) }
        self.init(name: name, zone: zone,
                  latitude: isSouth ? -30 : 30,
                  longitude: Double(tz.secondsFromGMT()) / 240)
    }

    var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .current }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(offsetText)")
    }

    /// "GMT+9", "GMT−4:30" for the edit sheet.
    var offsetText: String {
        let seconds = timeZone.secondsFromGMT()
        let sign = seconds < 0 ? "−" : "+"
        let h = abs(seconds) / 3600
        let m = (abs(seconds) % 3600) / 60
        return m == 0 ? "GMT\(sign)\(h)" : "GMT\(sign)\(h):\(String(format: "%02d", m))"
    }
}

struct CityQuery: EntityStringQuery {
    func entities(for identifiers: [CityEntity.ID]) async throws -> [CityEntity] {
        identifiers.compactMap(CityCatalog.city(id:))
    }

    func entities(matching string: String) async throws -> [CityEntity] {
        let query = string.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return CityCatalog.featured }
        return CityCatalog.all.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.timeZoneID.localizedCaseInsensitiveContains(query)
        }
    }

    func suggestedEntities() async throws -> [CityEntity] {
        CityCatalog.featured
    }
}

enum CityCatalog {
    /// Shown first in the edit sheet.
    static let featured: [CityEntity] = featuredList.map {
        CityEntity(name: $0.0, zone: $0.1, latitude: $0.2, longitude: $0.3)
    }

    private static let featuredList: [(String, String, Double, Double)] = [
        ("New York", "America/New_York", 40.71, -74.01),
        ("Boston", "America/New_York", 42.36, -71.06),
        ("Chicago", "America/Chicago", 41.88, -87.63),
        ("Dallas", "America/Chicago", 32.78, -96.80),
        ("Denver", "America/Denver", 39.74, -104.99),
        ("Phoenix", "America/Phoenix", 33.45, -112.07),
        ("Los Angeles", "America/Los_Angeles", 34.05, -118.24),
        ("San Francisco", "America/Los_Angeles", 37.77, -122.42),
        ("Seattle", "America/Los_Angeles", 47.61, -122.33),
        ("Anchorage", "America/Anchorage", 61.22, -149.90),
        ("Honolulu", "Pacific/Honolulu", 21.31, -157.86),
        ("Toronto", "America/Toronto", 43.65, -79.38),
        ("Vancouver", "America/Vancouver", 49.28, -123.12),
        ("Mexico City", "America/Mexico_City", 19.43, -99.13),
        ("São Paulo", "America/Sao_Paulo", -23.55, -46.63),
        ("Buenos Aires", "America/Argentina/Buenos_Aires", -34.60, -58.38),
        ("London", "Europe/London", 51.51, -0.13),
        ("Dublin", "Europe/Dublin", 53.35, -6.26),
        ("Paris", "Europe/Paris", 48.86, 2.35),
        ("Berlin", "Europe/Berlin", 52.52, 13.40),
        ("Munich", "Europe/Berlin", 48.14, 11.58),
        ("Amsterdam", "Europe/Amsterdam", 52.37, 4.90),
        ("Madrid", "Europe/Madrid", 40.42, -3.70),
        ("Rome", "Europe/Rome", 41.90, 12.50),
        ("Zurich", "Europe/Zurich", 47.38, 8.54),
        ("Stockholm", "Europe/Stockholm", 59.33, 18.07),
        ("Warsaw", "Europe/Warsaw", 52.23, 21.01),
        ("Athens", "Europe/Athens", 37.98, 23.73),
        ("Istanbul", "Europe/Istanbul", 41.01, 28.98),
        ("Moscow", "Europe/Moscow", 55.76, 37.62),
        ("Cairo", "Africa/Cairo", 30.04, 31.24),
        ("Johannesburg", "Africa/Johannesburg", -26.20, 28.05),
        ("Lagos", "Africa/Lagos", 6.52, 3.38),
        ("Nairobi", "Africa/Nairobi", -1.29, 36.82),
        ("Dubai", "Asia/Dubai", 25.20, 55.27),
        ("Tel Aviv", "Asia/Jerusalem", 32.09, 34.78),
        ("Mumbai", "Asia/Kolkata", 19.08, 72.88),
        ("Bangalore", "Asia/Kolkata", 12.97, 77.59),
        ("Bangkok", "Asia/Bangkok", 13.76, 100.50),
        ("Hanoi", "Asia/Bangkok", 21.03, 105.85),
        ("Ho Chi Minh City", "Asia/Ho_Chi_Minh", 10.82, 106.63),
        ("Kuala Lumpur", "Asia/Kuala_Lumpur", 3.14, 101.69),
        ("Singapore", "Asia/Singapore", 1.35, 103.82),
        ("Manila", "Asia/Manila", 14.60, 120.98),
        ("Jakarta", "Asia/Jakarta", -6.21, 106.85),
        ("Hong Kong", "Asia/Hong_Kong", 22.32, 114.17),
        ("Shanghai", "Asia/Shanghai", 31.23, 121.47),
        ("Beijing", "Asia/Shanghai", 39.90, 116.41),
        ("Shenzhen", "Asia/Shanghai", 22.54, 114.06),
        ("Taipei", "Asia/Taipei", 25.03, 121.57),
        ("Seoul", "Asia/Seoul", 37.57, 126.98),
        ("Tokyo", "Asia/Tokyo", 35.68, 139.69),
        ("Osaka", "Asia/Tokyo", 34.69, 135.50),
        ("Perth", "Australia/Perth", -31.95, 115.86),
        ("Sydney", "Australia/Sydney", -33.87, 151.21),
        ("Melbourne", "Australia/Melbourne", -37.81, 144.96),
        ("Auckland", "Pacific/Auckland", -36.85, 174.76),
    ]

    /// Featured cities plus one entry for every other time zone iOS knows.
    static let all: [CityEntity] = {
        let featuredZones = Set(featured.map(\.timeZoneID))
        let others = TimeZone.knownTimeZoneIdentifiers
            .filter { $0.contains("/") && !$0.hasPrefix("Etc/") && !featuredZones.contains($0) }
            .map { id -> CityEntity in
                let last = id.split(separator: "/").last.map(String.init) ?? id
                return CityEntity(name: last.replacingOccurrences(of: "_", with: " "), approximateZone: id)
            }
        return (featured + others).sorted { $0.name < $1.name }
    }()

    private static let byID: [String: CityEntity] =
        Dictionary(all.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

    static func city(id: String) -> CityEntity? {
        if let city = byID[id] { return city }
        let parts = id.split(separator: "#", maxSplits: 1).map(String.init)
        guard parts.count == 2, TimeZone(identifier: parts[0]) != nil else { return nil }
        return CityEntity(name: parts[1], approximateZone: parts[0])
    }

    /// Used until you pick your own cities.
    static let defaults: [CityEntity] = [
        "New York", "Tokyo", "London", "Singapore", "Los Angeles", "Berlin",
    ].compactMap { name in featured.first { $0.name == name } }
}

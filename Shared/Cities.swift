import AppIntents
import Foundation

/// A city the widget can show. The id joins the time zone and the city name,
/// so two cities in the same zone (New York and Boston) stay distinct.
struct CityEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "City"
    static let defaultQuery = CityQuery()

    let id: String
    let name: String
    let timeZoneID: String
    /// "Germany", in the phone's language. Empty when it isn't known.
    let country: String

    init(name: String, zone: String, country: String = "") {
        self.id = "\(zone)#\(name)"
        self.name = name
        self.timeZoneID = zone
        self.country = country
    }

    var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .current }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(country.isEmpty ? offsetText : "\(country), \(offsetText)")")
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
        string.trimmingCharacters(in: .whitespaces).isEmpty ? CityCatalog.featured : CityCatalog.search(string)
    }

    func suggestedEntities() async throws -> [CityEntity] {
        CityCatalog.featured
    }
}

enum CityCatalog {
    /// Shown first in the edit sheet.
    static let featured: [CityEntity] = featuredPairs.map {
        byID["\($0.1)#\($0.0)"] ?? CityEntity(name: $0.0, zone: $0.1)
    }

    private static let featuredPairs: [(String, String)] = [
        ("New York", "America/New_York"), ("Boston", "America/New_York"),
        ("Chicago", "America/Chicago"), ("Dallas", "America/Chicago"),
        ("Denver", "America/Denver"), ("Phoenix", "America/Phoenix"),
        ("Los Angeles", "America/Los_Angeles"), ("San Francisco", "America/Los_Angeles"),
        ("Seattle", "America/Los_Angeles"), ("Anchorage", "America/Anchorage"),
        ("Honolulu", "Pacific/Honolulu"), ("Toronto", "America/Toronto"),
        ("Vancouver", "America/Vancouver"), ("Mexico City", "America/Mexico_City"),
        ("São Paulo", "America/Sao_Paulo"), ("Buenos Aires", "America/Argentina/Buenos_Aires"),
        ("London", "Europe/London"), ("Dublin", "Europe/Dublin"),
        ("Paris", "Europe/Paris"), ("Berlin", "Europe/Berlin"),
        ("Munich", "Europe/Berlin"), ("Amsterdam", "Europe/Amsterdam"),
        ("Madrid", "Europe/Madrid"), ("Rome", "Europe/Rome"),
        ("Zurich", "Europe/Zurich"), ("Stockholm", "Europe/Stockholm"),
        ("Warsaw", "Europe/Warsaw"), ("Athens", "Europe/Athens"),
        ("Istanbul", "Europe/Istanbul"), ("Moscow", "Europe/Moscow"),
        ("Cairo", "Africa/Cairo"), ("Johannesburg", "Africa/Johannesburg"),
        ("Lagos", "Africa/Lagos"), ("Nairobi", "Africa/Nairobi"),
        ("Dubai", "Asia/Dubai"), ("Tel Aviv", "Asia/Jerusalem"),
        ("Mumbai", "Asia/Kolkata"), ("Bangalore", "Asia/Kolkata"),
        ("Bangkok", "Asia/Bangkok"), ("Hanoi", "Asia/Bangkok"),
        ("Ho Chi Minh City", "Asia/Ho_Chi_Minh"), ("Kuala Lumpur", "Asia/Kuala_Lumpur"),
        ("Singapore", "Asia/Singapore"), ("Manila", "Asia/Manila"),
        ("Jakarta", "Asia/Jakarta"), ("Hong Kong", "Asia/Hong_Kong"),
        ("Shanghai", "Asia/Shanghai"), ("Beijing", "Asia/Shanghai"),
        ("Shenzhen", "Asia/Shanghai"), ("Taipei", "Asia/Taipei"),
        ("Seoul", "Asia/Seoul"), ("Tokyo", "Asia/Tokyo"),
        ("Osaka", "Asia/Tokyo"), ("Perth", "Australia/Perth"),
        ("Sydney", "Australia/Sydney"), ("Melbourne", "Australia/Melbourne"),
        ("Auckland", "Pacific/Auckland"),
    ]

    /// The built-in cities, each with the text a search looks through.
    private static let listed: [(city: CityEntity, countryNames: String)] = CityData.lines
        .split(separator: "\n")
        .flatMap { line -> [(city: CityEntity, countryNames: String)] in
            let parts = line.split(separator: "|").map(String.init)
            guard parts.count == 3 else { return [] }
            let country = Locale.current.localizedString(forRegionCode: parts[0]) ?? ""
            let english = Locale(identifier: "en").localizedString(forRegionCode: parts[0]) ?? ""
            let names = [country, english, CityData.otherNames[parts[0]] ?? ""].joined(separator: " ")
            return parts[2].split(separator: ",").map {
                (CityEntity(name: String($0), zone: parts[1], country: country), names)
            }
        }

    /// The built-in cities plus one entry for every other time zone iOS knows.
    private static let searchable: [(city: CityEntity, countryNames: String)] = {
        let listedZones = Set(listed.map(\.city.timeZoneID))
        let others = TimeZone.knownTimeZoneIdentifiers
            .filter { $0.contains("/") && !$0.hasPrefix("Etc/") && !listedZones.contains($0) }
            .map { id -> (city: CityEntity, countryNames: String) in
                let last = id.split(separator: "/").last.map(String.init) ?? id
                return (CityEntity(name: last.replacingOccurrences(of: "_", with: " "), zone: id), "")
            }
        return listed + others
    }()

    /// Finds cities by name, by country, or both ("Bremen", "Germany",
    /// "Bremen Germany"). Accents and capitals don't matter. Best match first.
    static func search(_ text: String) -> [CityEntity] {
        let words = plain(text).split(whereSeparator: { $0 == " " || $0 == "," }).map(String.init)
        guard !words.isEmpty else { return [] }
        let phrase = words.joined(separator: " ")
        return searchable
            .compactMap { item -> (rank: Int, city: CityEntity)? in
                let name = plain(item.city.name)
                let country = plain(item.countryNames)
                guard words.allSatisfy({ name.contains($0) || country.contains($0) }) else { return nil }
                if name.hasPrefix(phrase) { return (0, item.city) }
                let starts = (name + " " + country).split(separator: " ")
                let startsWords = words.allSatisfy { word in starts.contains { $0.hasPrefix(word) } }
                return (startsWords ? 1 : 2, item.city)
            }
            .sorted { ($0.rank, $0.city.name) < ($1.rank, $1.city.name) }
            .map(\.city)
    }

    private static func plain(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "\u{2019}", with: "'")
    }

    private static let byID: [String: CityEntity] =
        Dictionary(searchable.map { ($0.city.id, $0.city) }, uniquingKeysWith: { first, _ in first })

    static func city(id: String) -> CityEntity? {
        if let city = byID[id] { return city }
        let parts = id.split(separator: "#", maxSplits: 1).map(String.init)
        guard parts.count == 2, TimeZone(identifier: parts[0]) != nil else { return nil }
        return CityEntity(name: parts[1], zone: parts[0])
    }

    /// Used until you pick your own cities.
    static let defaults: [CityEntity] = [
        "New York", "Tokyo", "London", "Singapore", "Los Angeles", "Berlin",
    ].compactMap { name in featured.first { $0.name == name } }
}

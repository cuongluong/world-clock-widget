import SwiftUI
import WidgetKit

// MARK: - Time of day

/// Each city's color follows its own local hour.
enum DayPart {
    case morning, evening, night

    init(hour: Int) {
        switch hour {
        case 5..<12: self = .morning
        case 12..<20: self = .evening
        default: self = .night
        }
    }

    var symbol: String { self == .night ? "moon" : "sun.max" }

    var gradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .morning: colors = [Color(hex: 0x4F93DA), Color(hex: 0x2B68B4)]
        case .evening: colors = [Color(hex: 0xA384D0), Color(hex: 0x7450A6)]
        case .night: colors = [Color(hex: 0x1F2348), Color(hex: 0x0E1026)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Reading the clock for one city

struct ClockReading {
    let time: String      // "12:50"
    let period: String    // "PM", or "" where the phone uses 24-hour time
    let part: DayPart
    let dayOffset: Int    // +1 when the city is already on tomorrow
    let offsetMinutes: Int // difference from the phone's own time

    init(timeZone: TimeZone, at date: Date) {
        var cityCalendar = Calendar(identifier: .gregorian)
        cityCalendar.timeZone = timeZone
        part = DayPart(hour: cityCalendar.component(.hour, from: date))
        offsetMinutes = (timeZone.secondsFromGMT(for: date) - TimeZone.current.secondsFromGMT(for: date)) / 60

        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate("jmm")
        if formatter.dateFormat.contains("a") {
            formatter.dateFormat = "h:mm"
            time = formatter.string(from: date)
            formatter.dateFormat = "a"
            period = formatter.string(from: date)
        } else {
            time = formatter.string(from: date)
            period = ""
        }

        var localCalendar = Calendar(identifier: .gregorian)
        localCalendar.timeZone = .current
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC") ?? .current
        let there = cityCalendar.dateComponents([.year, .month, .day], from: date)
        let here = localCalendar.dateComponents([.year, .month, .day], from: date)
        if let a = utc.date(from: here), let b = utc.date(from: there) {
            dayOffset = utc.dateComponents([.day], from: a, to: b).day ?? 0
        } else {
            dayOffset = 0
        }
    }

    /// "+1d" when the city is on another day, else nil.
    var shortDay: String? {
        dayOffset == 0 ? nil : "\(dayOffset > 0 ? "+" : "−")\(abs(dayOffset))d"
    }

    /// "+5h", "+10:30" or "Same time".
    var difference: String {
        guard offsetMinutes != 0 else { return "Same time" }
        let sign = offsetMinutes > 0 ? "+" : "−"
        let hours = abs(offsetMinutes) / 60
        let minutes = abs(offsetMinutes) % 60
        return minutes == 0 ? "\(sign)\(hours)h" : "\(sign)\(hours):\(String(format: "%02d", minutes))"
    }

    /// What follows the city name. Long names get the short form so they fit.
    func detail(for name: String) -> String {
        switch dayOffset {
        case 0: return difference
        case 1 where name.count <= 11: return "Tomorrow"
        case -1 where name.count <= 11: return "Yesterday"
        default: return shortDay ?? difference
        }
    }
}

// MARK: - Layout

/// Equal cells, two across. The cities and their colors both use it, so they
/// always line up. The next-cities strip takes the right edge when there is one.
private struct CityGrid<Cell: View, Strip: View>: View {
    static var stripWidth: CGFloat { 30 }

    let count: Int
    let showsStrip: Bool
    @ViewBuilder let cell: (Int) -> Cell
    @ViewBuilder let strip: () -> Strip

    var body: some View {
        let columns = count > 1 ? 2 : 1
        let rows = (count + columns - 1) / columns
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<columns, id: \.self) { column in
                            cell(row * columns + column)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                }
            }
            if showsStrip {
                strip().frame(width: Self.stripWidth).frame(maxHeight: .infinity)
            }
        }
    }
}

struct WorldClockView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ClockEntry

    var body: some View {
        let page = entry.page(for: family)
        CityGrid(count: page.slots, showsStrip: page.count > 1) { index in
            if index < page.cities.count {
                let city = page.cities[index]
                CityCell(
                    name: city.name,
                    reading: ClockReading(timeZone: city.timeZone, at: entry.date),
                    small: family == .systemSmall
                )
            } else {
                Color.clear
            }
        } strip: {
            NextCitiesButton(page: page, listKey: entry.listKey)
        }
        .foregroundStyle(.white)
    }
}

/// The colors sit behind the widget, so iOS can swap them for glass when the
/// Home Screen is set to clear or tinted icons.
struct WorldClockBackground: View {
    @Environment(\.widgetFamily) private var family
    let entry: ClockEntry

    var body: some View {
        let page = entry.page(for: family)
        CityGrid(count: page.slots, showsStrip: page.count > 1) { index in
            if index < page.cities.count {
                Rectangle().fill(ClockReading(timeZone: page.cities[index].timeZone, at: entry.date).part.gradient)
            } else {
                Color(hex: 0x2A3338)
            }
        } strip: {
            Color(hex: 0x1B222B)
        }
    }
}

/// Big time on top, city and difference underneath.
private struct CityCell: View {
    let name: String
    let reading: ClockReading
    let small: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: small ? 1 : 2) {
            HStack(alignment: .firstTextBaseline, spacing: small ? 1 : 2) {
                Text(reading.time)
                    .font(.system(size: small ? 15 : 28, weight: .bold, design: .rounded))
                    .monospacedDigit()
                if !reading.period.isEmpty {
                    Text(reading.period)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                }
                if !small {
                    Image(systemName: reading.part.symbol)
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.leading, 3)
                        .accessibilityHidden(true)
                }
            }
            .minimumScaleFactor(0.7)
            .widgetAccentable()

            if small {
                Text(name).font(.system(size: 11, weight: .semibold, design: .rounded))
                // Always there, so the cells in a row stay level.
                Text(reading.shortDay ?? " ")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .accessibilityHidden(reading.shortDay == nil)
            } else {
                HStack(spacing: 4) {
                    Text(name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .minimumScaleFactor(0.8)
                    Text(reading.detail(for: name))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .opacity(0.92)
                        .fixedSize()
                }
            }
        }
        .lineLimit(1)
        .padding(.leading, small ? 11 : 16)
        .padding(.trailing, small ? 4 : 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The strip on the right edge: dots for the groups of four, and an arrow.
private struct NextCitiesButton: View {
    let page: CityPage
    let listKey: String

    var body: some View {
        Button(intent: NextCitiesIntent(listKey: listKey)) {
            VStack(spacing: 7) {
                ForEach(0..<page.count, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index == page.index ? 1 : 0.35))
                        .frame(width: 6, height: 6)
                }
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Next cities")
        .accessibilityValue("Group \(page.index + 1) of \(page.count)")
    }
}

import SwiftUI
import WidgetKit

// MARK: - Sky phase

/// The band color follows the local hour in each city.
enum SkyPhase {
    case dawn, day, dusk, night

    init(hour: Int) {
        switch hour {
        case 5..<7: self = .dawn
        case 7..<17: self = .day
        case 17..<19: self = .dusk
        default: self = .night
        }
    }

    var symbol: String {
        switch self {
        case .dawn: return "sunrise.fill"
        case .day: return "sun.max.fill"
        case .dusk: return "sunset.fill"
        case .night: return "moon.fill"
        }
    }

    var gradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .dawn: colors = [Color(hex: 0x5A6AA8), Color(hex: 0x9A6F93)]
        case .day: colors = [Color(hex: 0x3A8BD2), Color(hex: 0x2164A8)]
        case .dusk: colors = [Color(hex: 0x7D5594), Color(hex: 0x45307A)]
        case .night: colors = [Color(hex: 0x24276B), Color(hex: 0x16174A)]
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
    let phase: SkyPhase
    let dayOffset: Int    // +1 when the city is already on tomorrow

    init(timeZone: TimeZone, at date: Date) {
        var cityCalendar = Calendar(identifier: .gregorian)
        cityCalendar.timeZone = timeZone
        phase = SkyPhase(hour: cityCalendar.component(.hour, from: date))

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

    var dayLabel: String {
        switch dayOffset {
        case 0: return "Today"
        case 1: return "Tomorrow"
        case -1: return "Yesterday"
        default: return dayOffset > 0 ? "+\(dayOffset) days" : "\(dayOffset) days"
        }
    }
}

// MARK: - Layout

private struct Item {
    let index: Int
    let city: CityEntity
    let reading: ClockReading
}

struct WorldClockView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ClockEntry

    private var items: [Item] {
        entry.cities.enumerated().map { index, city in
            Item(index: index, city: city, reading: ClockReading(timeZone: city.timeZone, at: entry.date))
        }
    }

    var body: some View {
        let items = self.items
        Group {
            switch family {
            case .systemLarge:
                VStack(spacing: 2) {
                    ForEach(items, id: \.index) { ClockRow(item: $0) }
                }
            case .systemMedium:
                // 2 columns; 2 cities sit side by side, 3 or 4 make a grid.
                VStack(spacing: 2) {
                    ForEach(Array(stride(from: 0, to: items.count, by: 2)), id: \.self) { start in
                        HStack(spacing: 2) {
                            ForEach(items[start..<min(start + 2, items.count)], id: \.index) {
                                ClockTile(item: $0, compact: true)
                            }
                        }
                    }
                }
            default:
                VStack(spacing: 2) {
                    ForEach(items, id: \.index) { ClockTile(item: $0, compact: false) }
                }
            }
        }
        .foregroundStyle(.white)
    }
}

/// Small and medium: city on top, big time underneath.
private struct ClockTile: View {
    let item: Item
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 5) {
                Text(item.city.name)
                    .font(.system(size: compact ? 13 : 15, weight: .semibold, design: .rounded))
                    .opacity(0.92)
                    .lineLimit(1)
                if item.reading.dayOffset != 0 {
                    Text(item.reading.dayOffset > 0 ? "+1" : "−1")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 6))
                }
                Spacer(minLength: 4)
                Image(systemName: item.reading.phase.symbol)
                    .font(.system(size: compact ? 13 : 15, weight: .semibold))
            }
            Spacer(minLength: 0)
            TimeText(reading: item.reading, size: compact ? 25 : 31)
        }
        .padding(.horizontal, compact ? 12 : 14)
        .padding(.vertical, compact ? 9 : 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(item.reading.phase.gradient)
    }
}

/// Large: one full-width row per city.
private struct ClockRow: View {
    let item: Item

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.city.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                Text(item.reading.dayLabel)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .opacity(0.75)
            }
            Spacer(minLength: 8)
            TimeText(reading: item.reading, size: 28)
            Image(systemName: item.reading.phase.symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 20)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(item.reading.phase.gradient)
    }
}

/// "12:50" large with a smaller "PM" beside it.
private struct TimeText: View {
    let reading: ClockReading
    let size: CGFloat

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.12) {
            Text(reading.time)
                .font(.system(size: size, weight: .bold, design: .rounded))
                .monospacedDigit()
            if !reading.period.isEmpty {
                Text(reading.period)
                    .font(.system(size: size * 0.58, weight: .bold, design: .rounded))
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .widgetAccentable()
    }
}

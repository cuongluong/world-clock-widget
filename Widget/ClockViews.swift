import SwiftUI
import WidgetKit

// MARK: - The sun

enum Sun {
    /// Height of the sun above the horizon in degrees; negative once it has set.
    /// Accurate to a few minutes of sunrise and sunset, which is plenty for color.
    static func elevation(latitude: Double, longitude: Double, at date: Date) -> Double {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let dayOfYear = Double(utc.ordinality(of: .day, in: .year, for: date) ?? 1)
        let time = utc.dateComponents([.hour, .minute], from: date)
        let hours = Double(time.hour ?? 0) + Double(time.minute ?? 0) / 60

        let rad = Double.pi / 180
        let declination = 23.44 * sin(2 * Double.pi * (284 + dayOfYear) / 365) * rad
        let sunLongitude = (12 - hours) * 15
        let lat = latitude * rad
        let s = sin(lat) * sin(declination)
            + cos(lat) * cos(declination) * cos((longitude - sunLongitude) * rad)
        return asin(max(-1, min(1, s))) / rad
    }
}

// MARK: - Sky colors

private struct RGB {
    let r, g, b: Double

    init(_ hex: UInt32) {
        r = Double((hex >> 16) & 0xFF) / 255
        g = Double((hex >> 8) & 0xFF) / 255
        b = Double(hex & 0xFF) / 255
    }

    init(r: Double, g: Double, b: Double) {
        self.r = r; self.g = g; self.b = b
    }

    func mixed(with other: RGB, _ t: Double) -> RGB {
        RGB(r: r + (other.r - r) * t, g: g + (other.g - g) * t, b: b + (other.b - b) * t)
    }

    var color: Color { Color(red: r, green: g, blue: b) }
}

/// What the sky looks like for a given sun height.
struct Sky {
    let top: Color
    let bottom: Color
    let starOpacity: Double
    let showsSun: Bool
    let moonOpacity: Double

    /// Sun height in degrees, then the sky's top and bottom color.
    private static let keyframes: [(Double, UInt32, UInt32)] = [
        (-18, 0x060A22, 0x10173F),  // night
        (-9, 0x111A4C, 0x272D6E),   // late twilight
        (-4, 0x27306F, 0x6E4C86),   // blue hour
        (-1, 0x384F93, 0xD9805F),   // first light
        (3, 0x4876BF, 0xF3B27E),    // sunrise glow
        (9, 0x3F88D4, 0xA6D3F3),    // morning
        (25, 0x2B79CD, 0x74BDF2),   // day
        (90, 0x1F6CC4, 0x5AAEF0),   // high noon
    ]

    init(elevation el: Double) {
        let k = Sky.keyframes
        var top = RGB(k[0].1), bottom = RGB(k[0].2)
        if el >= k[k.count - 1].0 {
            top = RGB(k[k.count - 1].1); bottom = RGB(k[k.count - 1].2)
        } else if el > k[0].0 {
            for i in 1..<k.count where el <= k[i].0 {
                let t = (el - k[i - 1].0) / (k[i].0 - k[i - 1].0)
                top = RGB(k[i - 1].1).mixed(with: RGB(k[i].1), t)
                bottom = RGB(k[i - 1].2).mixed(with: RGB(k[i].2), t)
                break
            }
        }
        self.top = top.color
        self.bottom = bottom.color

        let night = min(1, max(0, (-el - 4) / 8))
        starOpacity = night
        showsSun = el > -3
        moonOpacity = el < 0 ? min(1, night * 1.5) : 0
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
    let time: String         // "12:50"
    let period: String       // "PM", or "" where the phone uses 24-hour time
    let dayOffset: Int       // +1 when the city is already on tomorrow
    let hoursOffset: Double  // difference from the phone's own time zone
    let dayFraction: Double  // 0 at midnight, 0.5 at noon, in the city
    let elevation: Double    // sun height in degrees
    let sky: Sky

    init(city: CityEntity, at date: Date) {
        let timeZone = city.timeZone
        var cityCalendar = Calendar(identifier: .gregorian)
        cityCalendar.timeZone = timeZone
        let clock = cityCalendar.dateComponents([.hour, .minute], from: date)
        dayFraction = Double((clock.hour ?? 0) * 60 + (clock.minute ?? 0)) / 1440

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
        utc.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        let there = cityCalendar.dateComponents([.year, .month, .day], from: date)
        let here = localCalendar.dateComponents([.year, .month, .day], from: date)
        if let a = utc.date(from: here), let b = utc.date(from: there) {
            dayOffset = utc.dateComponents([.day], from: a, to: b).day ?? 0
        } else {
            dayOffset = 0
        }
        hoursOffset = Double(timeZone.secondsFromGMT(for: date) - TimeZone.current.secondsFromGMT(for: date)) / 3600

        elevation = Sun.elevation(latitude: city.latitude, longitude: city.longitude, at: date)
        sky = Sky(elevation: elevation)
    }

    /// "Tomorrow, +9 hr", "Today, same time"
    var subtitle: String {
        let day: String
        switch dayOffset {
        case 0: day = "Today"
        case 1: day = "Tomorrow"
        case -1: day = "Yesterday"
        default: day = dayOffset > 0 ? "+\(dayOffset) days" : "\(dayOffset) days"
        }
        if hoursOffset == 0 { return "\(day), same time" }
        let sign = hoursOffset > 0 ? "+" : "−"
        let amount = abs(hoursOffset)
        let hours = amount == amount.rounded() ? "\(Int(amount))" : String(format: "%g", amount)
        return "\(day), \(sign)\(hours) hr"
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
            Item(index: index, city: city, reading: ClockReading(city: city, at: entry.date))
        }
    }

    var body: some View {
        let items = self.items
        switch family {
        case .systemLarge:
            VStack(spacing: 4) {
                ForEach(items, id: \.index) { SkyWindow(item: $0, style: .row) }
            }
            .padding(6)
        case .systemMedium:
            // 2 columns; 2 cities sit side by side, 3 or 4 make a grid.
            VStack(spacing: 5) {
                ForEach(Array(stride(from: 0, to: items.count, by: 2)), id: \.self) { start in
                    HStack(spacing: 5) {
                        ForEach(items[start..<min(start + 2, items.count)], id: \.index) {
                            SkyWindow(item: $0, style: .compactTile)
                        }
                    }
                }
            }
            .padding(5)
        default:
            VStack(spacing: 5) {
                ForEach(items, id: \.index) { SkyWindow(item: $0, style: .tile) }
            }
            .padding(5)
        }
    }
}

/// One city: its sky behind, its name and time in front.
private struct SkyWindow: View {
    enum Style { case tile, compactTile, row }

    let item: Item
    let style: Style
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        content
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background {
                SkyBackdrop(
                    reading: item.reading,
                    lane: style == .row ? 0.38...0.64 : 0.62...0.92,
                    fullColor: renderingMode == .fullColor
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: style == .row ? 13 : 18, style: .continuous))
    }

    @ViewBuilder private var content: some View {
        switch style {
        case .row:
            HStack(spacing: 8) {
                labels
                Spacer(minLength: 8)
                TimeText(reading: item.reading, size: 24)
            }
            .padding(.horizontal, 16)
        case .tile, .compactTile:
            VStack(alignment: .leading, spacing: 0) {
                labels
                Spacer(minLength: 0)
                TimeText(reading: item.reading, size: style == .tile ? 26 : 23)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
        }
    }

    private var labels: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(item.city.name)
                .font(.system(size: style == .row ? 15 : 14, weight: .semibold))
                .lineLimit(1)
            Text(item.reading.subtitle)
                .font(.system(size: 11, weight: .medium))
                .opacity(0.8)
                .lineLimit(1)
        }
        .shadow(color: .black.opacity(0.2), radius: 1.5, y: 1)
    }
}

/// The sky gradient with the sun, moon and stars placed by the time of day.
private struct SkyBackdrop: View {
    let reading: ClockReading
    /// The horizontal strip, as fractions of the width, that the sun and moon
    /// travel across, kept clear of the text.
    let lane: ClosedRange<Double>
    let fullColor: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let sky = reading.sky
            let el = reading.elevation
            ZStack {
                if fullColor {
                    LinearGradient(colors: [sky.top, sky.bottom], startPoint: .top, endPoint: .bottom)
                } else {
                    Color.white.opacity(0.14)  // Tinted and Clear Home Screens
                }
                Stars().opacity(sky.starOpacity)
                if sky.showsSun {
                    SunGlow()
                        .frame(width: 44, height: 44)
                        .position(x: w * laneX(reading.dayFraction),
                                  y: h * clamp(0.80 - el * 0.012, 0.18, 1.10))
                }
                if sky.moonOpacity > 0 {
                    Moon()
                        .frame(width: 13, height: 13)
                        .position(x: w * laneX((reading.dayFraction + 0.5).truncatingRemainder(dividingBy: 1)),
                                  y: h * clamp(0.80 + el * 0.011, 0.22, 1.10))
                        .opacity(sky.moonOpacity)
                }
            }
        }
    }

    private func laneX(_ fraction: Double) -> Double {
        lane.lowerBound + (lane.upperBound - lane.lowerBound) * fraction
    }

    private func clamp(_ v: Double, _ lo: Double, _ hi: Double) -> Double {
        min(hi, max(lo, v))
    }
}

private struct SunGlow: View {
    var body: some View {
        Circle().fill(
            RadialGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(hex: 0xFFF6D6), location: 0),
                    .init(color: Color(hex: 0xFFF6D6), location: 0.35),
                    .init(color: Color(hex: 0xFFD36B), location: 0.45),
                    .init(color: Color(hex: 0xFFB54A).opacity(0.33), location: 0.62),
                    .init(color: .clear, location: 0.72),
                ]),
                center: .center, startRadius: 0, endRadius: 22
            )
        )
    }
}

private struct Moon: View {
    var body: some View {
        Circle()
            .fill(Color(hex: 0xF4F1E8))
            .overlay(Circle().fill(.black.opacity(0.18)).offset(x: 4, y: 1))
            .clipShape(Circle())
            .shadow(color: .white.opacity(0.3), radius: 5)
    }
}

private struct Stars: View {
    /// Fixed positions (fractions of width and height) and radii.
    private static let points: [(CGFloat, CGFloat, CGFloat)] = [
        (0.12, 0.30, 0.6), (0.38, 0.18, 0.6), (0.64, 0.42, 0.6), (0.82, 0.22, 0.6),
        (0.52, 0.70, 0.75), (0.24, 0.64, 0.6), (0.92, 0.66, 0.6),
    ]

    var body: some View {
        Canvas { context, size in
            for (x, y, r) in Self.points {
                let rect = CGRect(x: x * size.width - r, y: y * size.height - r, width: r * 2, height: r * 2)
                context.fill(Path(ellipseIn: rect), with: .color(.white))
            }
        }
    }
}

/// "12:50" large with a smaller "PM" beside it.
private struct TimeText: View {
    let reading: ClockReading
    let size: CGFloat

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.08) {
            Text(reading.time)
                .font(.system(size: size, weight: .semibold))
                .monospacedDigit()
            if !reading.period.isEmpty {
                Text(reading.period)
                    .font(.system(size: size * 0.55, weight: .semibold))
                    .opacity(0.75)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .shadow(color: .black.opacity(0.2), radius: 1.5, y: 1)
        .widgetAccentable()
    }
}

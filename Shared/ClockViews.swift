import SwiftUI
import UIKit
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

// MARK: - The sky over one city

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

/// What a city's sky looks like right now: its colors, and where the sun and
/// moon are. Driven by the sun's real height there, so dawn and dusk follow
/// the seasons.
struct Sky {
    let top: Color
    let bottom: Color
    let elevation: Double     // sun height in degrees
    let dayFraction: Double   // 0 at midnight, 0.5 at noon, in the city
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

    init(city: CityEntity, at date: Date) {
        let place = CityCoordinates.coordinate(for: city)
        let el = Sun.elevation(latitude: place.latitude, longitude: place.longitude, at: date)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = city.timeZone
        let clock = calendar.dateComponents([.hour, .minute], from: date)
        self.init(elevation: el, dayFraction: Double((clock.hour ?? 0) * 60 + (clock.minute ?? 0)) / 1440)
    }

    init(elevation el: Double, dayFraction: Double) {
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
        self.elevation = el
        self.dayFraction = dayFraction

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
    let time: String      // "12:50"
    let period: String    // "PM", or "" where the phone uses 24-hour time
    let dayOffset: Int    // +1 when the city is already on tomorrow
    let offsetMinutes: Int // difference from the phone's own time

    init(timeZone: TimeZone, at date: Date) {
        var cityCalendar = Calendar(identifier: .gregorian)
        cityCalendar.timeZone = timeZone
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

    /// "Tomorrow, +14h", or just "+14h" when it's the same day.
    var detail: String {
        switch dayOffset {
        case 0: return difference
        case 1: return "Tomorrow, \(difference)"
        case -1: return "Yesterday, \(difference)"
        default: return "\(shortDay ?? ""), \(difference)"
        }
    }
}

// MARK: - Layout

/// Sky tiles with thin seams, two across. The text and the skies both use it,
/// so they always line up. The next-cities strip takes the right edge when
/// there is one. The grid is clipped to the widget's own shape, so the outer
/// corners follow the widget's rounding while the inner corners stay tight:
/// one widget split into skies, not separate pills.
private struct CityGrid<Cell: View, Strip: View>: View {
    static var stripWidth: CGFloat { 26 }
    static var gap: CGFloat { 3 }
    static var inset: CGFloat { 4 }

    let count: Int
    let showsStrip: Bool
    @ViewBuilder let cell: (Int) -> Cell
    @ViewBuilder let strip: () -> Strip

    var body: some View {
        let columns = count > 1 ? 2 : 1
        let rows = (count + columns - 1) / columns
        HStack(spacing: Self.gap) {
            VStack(spacing: Self.gap) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: Self.gap) {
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
        .clipShape(ContainerRelativeShape())
        .padding(Self.inset)
    }
}

/// The corners where tiles meet. The outer corners come from the widget's
/// shape (see `CityGrid`).
private func tileShape(small: Bool) -> RoundedRectangle {
    RoundedRectangle(cornerRadius: small ? 4 : 5, style: .continuous)
}

/// The text: city, difference and time on each sky.
struct WorldClockView: View {
    let entry: ClockEntry
    let family: WidgetFamily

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
    }
}

/// The skies sit behind the widget, so iOS can swap them for glass when the
/// Home Screen is set to clear or tinted icons.
struct WorldClockBackground: View {
    let entry: ClockEntry
    let family: WidgetFamily

    var body: some View {
        let page = entry.page(for: family)
        let small = family == .systemSmall
        CityGrid(count: page.slots, showsStrip: page.count > 1) { index in
            if index < page.cities.count {
                SkyBackdrop(sky: Sky(city: page.cities[index], at: entry.date), small: small)
                    .clipShape(tileShape(small: small))
            } else {
                tileShape(small: small).fill(Color(.tertiarySystemFill))
            }
        } strip: {
            tileShape(small: true).fill(Color(.tertiarySystemFill))
        }
        .background(Color(.systemBackground))
    }
}

/// City and difference on top, big time underneath.
private struct CityCell: View {
    let name: String
    let reading: ClockReading
    let small: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name)
                .font(.system(size: small ? 11 : 14, weight: .semibold))
                .minimumScaleFactor(0.8)
            if small {
                // Always there, so the cells in a row stay level.
                Text(reading.shortDay ?? " ")
                    .font(.system(size: 10, weight: .medium))
                    .opacity(0.8)
                    .accessibilityHidden(reading.shortDay == nil)
            } else {
                Text(reading.detail)
                    .font(.system(size: 11, weight: .medium))
                    .opacity(0.8)
            }
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: small ? 1 : 2) {
                Text(reading.time)
                    .font(.system(size: small ? 16 : 26, weight: .semibold))
                    .monospacedDigit()
                if !reading.period.isEmpty {
                    Text(reading.period)
                        .font(.system(size: small ? 9 : 14, weight: .semibold))
                        .opacity(0.75)
                }
            }
            .minimumScaleFactor(0.6)
            .widgetAccentable()
        }
        .lineLimit(1)
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.22), radius: 1.5, y: 1)
        .padding(.horizontal, small ? 8 : 12)
        .padding(.vertical, small ? 7 : 9)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The sky gradient with the sun, moon and stars placed by the time of day.
private struct SkyBackdrop: View {
    let sky: Sky
    let small: Bool

    /// The sun and moon travel across the right part of the tile, clear of
    /// the city name and time on the left.
    private let lane = 0.62...0.92

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let sunSize = min(44, h * 0.5)
            let el = sky.elevation
            ZStack {
                LinearGradient(colors: [sky.top, sky.bottom], startPoint: .top, endPoint: .bottom)
                Stars().opacity(sky.starOpacity)
                if sky.showsSun {
                    SunGlow()
                        .frame(width: sunSize, height: sunSize)
                        .position(x: w * laneX(sky.dayFraction),
                                  y: h * clamp(0.80 - el * 0.012, small ? 0.22 : 0.18, 1.10))
                }
                if sky.moonOpacity > 0 {
                    Moon()
                        .frame(width: sunSize * 0.3, height: sunSize * 0.3)
                        .position(x: w * laneX((sky.dayFraction + 0.5).truncatingRemainder(dividingBy: 1)),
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
        GeometryReader { geo in
            Circle().fill(
                RadialGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(hex: 0xFFF6D6), location: 0),
                        .init(color: Color(hex: 0xFFF6D6), location: 0.35),
                        .init(color: Color(hex: 0xFFD36B), location: 0.45),
                        .init(color: Color(hex: 0xFFB54A).opacity(0.33), location: 0.62),
                        .init(color: .clear, location: 0.72),
                    ]),
                    center: .center, startRadius: 0, endRadius: geo.size.width / 2
                )
            )
        }
    }
}

private struct Moon: View {
    var body: some View {
        GeometryReader { geo in
            Circle()
                .fill(Color(hex: 0xF4F1E8))
                .overlay(Circle().fill(.black.opacity(0.18)).offset(x: geo.size.width * 0.3, y: geo.size.width * 0.08))
                .clipShape(Circle())
                .shadow(color: .white.opacity(0.3), radius: 5)
        }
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

/// The strip on the right edge: dots for the groups of four, and an arrow.
private struct NextCitiesButton: View {
    let page: CityPage
    let listKey: String

    var body: some View {
        Button(intent: NextCitiesIntent(listKey: listKey)) {
            VStack(spacing: 7) {
                ForEach(0..<page.count, id: \.self) { index in
                    Circle()
                        .fill(.primary.opacity(index == page.index ? 1 : 0.3))
                        .frame(width: 6, height: 6)
                }
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Next cities")
        .accessibilityValue("Group \(page.index + 1) of \(page.count)")
    }
}

import CoreLocation
import SwiftUI
import WidgetKit

/// Your cities: a live preview, the list in your order, and every city to add.
struct CitiesView: View {
    @State private var cities = CityStore.load() ?? Array(CityCatalog.defaults.prefix(4))
    @State private var query = ""
    @State private var showsHelp = false
    /// Places Apple's online lookup found when the built-in list had none.
    @State private var online: [CityEntity] = []
    @State private var isLookingUp = false

    private var isFull: Bool { cities.count >= CityStore.limit }

    private var candidates: [CityEntity] {
        let chosen = Set(cities.map(\.id))
        let matches = trimmedQuery.isEmpty
            ? CityCatalog.featured.sorted { $0.name < $1.name }
            : CityCatalog.search(trimmedQuery) + online
        return matches.filter { !chosen.contains($0.id) }
    }

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            List {
                if query.isEmpty {
                    Section {
                        WidgetPreview(cities: cities)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }

                Section {
                    TextField("Search city or country", text: $query)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("search")
                }
                .listRowBackground(Color.card)

                // While searching, only the matches show, clear of the keyboard.
                if query.isEmpty {
                    Section {
                        ForEach(cities, id: \.id) { city in
                            ChosenRow(city: city, canRemove: cities.count > 1) {
                                update { $0.removeAll { $0.id == city.id } }
                            }
                        }
                        .onMove { from, to in update { $0.move(fromOffsets: from, toOffset: to) } }
                    } header: {
                        Text("\(cities.count) of \(CityStore.limit) cities").accessibilityIdentifier("count")
                    } footer: {
                        Text(isFull
                            ? "Remove a city to add another."
                            : "Touch and hold a city to move it. Small widgets show the first 4, large the first 6.")
                    }
                    .textCase(nil)
                    .listRowBackground(Color.card)
                }

                Section {
                    if candidates.isEmpty {
                        Text(isLookingUp ? "Searching\u{2026}" : "No other city matches \u{201C}\(query)\u{201D}.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(candidates, id: \.id) { city in
                        Button {
                            update { $0.append(city) }
                            query = ""
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(city.name).foregroundStyle(.white)
                                    if !city.country.isEmpty {
                                        Text(city.country).font(.footnote).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text(ClockReading(timeZone: city.timeZone, at: .now).difference)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .disabled(isFull)
                        .accessibilityIdentifier("add \(city.name)")
                    }
                } header: {
                    Text("Add a city")
                }
                .textCase(nil)
                .listRowBackground(Color.card)
            }
            .scrollContentBackground(.hidden)
            .background(Color.page)
            .navigationTitle("Your cities")
            .toolbar {
                Button { showsHelp = true } label: { Image(systemName: "questionmark.circle") }
                    .accessibilityLabel("How to add the widget")
            }
            .sheet(isPresented: $showsHelp) { HowToView() }
        }
        .fontDesign(.rounded)
        .tint(Color(hex: 0xA9CDF5))
        .preferredColorScheme(.dark)
        .task { await startFromWidget() }
        .task(id: trimmedQuery) { await lookUpOnline() }
    }

    /// Finds towns that aren't built in. Waits for a pause in typing, and only
    /// asks when the built-in list has nothing.
    private func lookUpOnline() async {
        online = []
        let text = trimmedQuery
        isLookingUp = text.count >= 3 && CityCatalog.search(text).isEmpty
        guard isLookingUp else { return }
        try? await Task.sleep(for: .milliseconds(600))
        guard !Task.isCancelled else { return }
        let places = (try? await CLGeocoder().geocodeAddressString(text)) ?? []
        guard !Task.isCancelled else { return }
        var seen = Set<String>()
        online = places.compactMap { place in
            guard let name = place.locality, let zone = place.timeZone else { return nil }
            return CityEntity(name: name, zone: zone.identifier, country: place.country ?? "")
        }
        .filter { seen.insert($0.id).inserted }
        isLookingUp = false
    }

    private func update(_ change: (inout [CityEntity]) -> Void) {
        withAnimation { change(&cities) }
        CityStore.save(cities)
        WidgetCenter.shared.reloadTimelines(ofKind: widgetKind)
    }

    /// Until something is saved here, begin with the cities already on a widget.
    private func startFromWidget() async {
        guard CityStore.load() == nil else { return }
        let lists: [[CityEntity]] = await withCheckedContinuation { done in
            WidgetCenter.shared.getCurrentConfigurations { result in
                let widgets = (try? result.get()) ?? []
                done.resume(returning: widgets.compactMap {
                    $0.widgetConfigurationIntent(of: WorldClockIntent.self)?.cities
                })
            }
        }
        guard CityStore.load() == nil, let longest = lists.max(by: { $0.count < $1.count }), !longest.isEmpty
        else { return }
        var seen = Set<String>()
        cities = Array(longest.filter { seen.insert($0.id).inserted }.prefix(CityStore.limit))
    }
}

private struct ChosenRow: View {
    let city: CityEntity
    let canRemove: Bool
    let remove: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: remove) {
                Image(systemName: "minus.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, Color(hex: 0xC93A34))
                    .font(.system(size: 22))
            }
            .buttonStyle(.borderless)
            .disabled(!canRemove)
            .opacity(canRemove ? 1 : 0.35)
            .accessibilityLabel("Remove \(city.name)")
            Text(city.name)
            Spacer()
            Text(ClockReading(timeZone: city.timeZone, at: .now).difference).foregroundStyle(.secondary)
            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary).accessibilityHidden(true)
        }
    }
}

/// The medium widget, drawn with the widget's own views.
private struct WidgetPreview: View {
    let cities: [CityEntity]

    var body: some View {
        TimelineView(.everyMinute) { context in
            let entry = ClockEntry(date: context.date, cities: cities)
            WorldClockView(entry: entry, family: .systemMedium)
                .background { WorldClockBackground(entry: entry, family: .systemMedium) }
        }
        .aspectRatio(345 / 162, contentMode: .fit)
        // Gives the tiles' outer corners the same rounding as on the Home Screen.
        .containerShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .allowsHitTesting(false)
    }
}

private extension Color {
    static let page = Color(hex: 0x10141F)
    static let card = Color(hex: 0x1C2338)
}

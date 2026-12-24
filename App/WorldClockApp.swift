import SwiftUI

/// The app itself only explains how to add the widget; the widget does the work.
@main
struct WorldClockApp: App {
    var body: some Scene {
        WindowGroup {
            HowToView()
        }
    }
}

struct HowToView: View {
    private let steps = [
        "Touch and hold an empty spot on your Home Screen until the apps jiggle.",
        "Tap Edit, then Add Widget.",
        "Search for World Clock and choose small, medium or large.",
        "Touch and hold the new widget, tap Edit Widget, and pick your cities.",
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.23, green: 0.55, blue: 0.82), Color(red: 0.09, green: 0.09, blue: 0.29)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Add the World Clock widget")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 14) {
                            Text("\(index + 1)")
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .frame(width: 30, height: 30)
                                .background(.white.opacity(0.2), in: Circle())
                            Text(step)
                                .font(.system(size: 17, weight: .medium, design: .rounded))
                        }
                    }
                    Text("Small shows 4 cities and large 6. Medium holds up to 12 and shows 4 at a time; tap its right edge for the next group.\n\nBlue is morning, light purple is afternoon and evening, and dark is night in that city.")
                        .font(.system(size: 15, design: .rounded))
                        .opacity(0.8)
                }
                .foregroundStyle(.white)
                .padding(28)
                .frame(maxWidth: 560, alignment: .leading)
            }
        }
    }
}

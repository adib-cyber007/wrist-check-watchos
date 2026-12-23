import SwiftUI

@main
struct WristCheckApp: App {
    var body: some Scene {
        WindowGroup { CounterView() }
    }
}

struct CounterView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 5) {
            Label("Wrist Check", systemImage: "checkmark.circle.fill")
                .font(.headline)
                .foregroundStyle(.mint)
            Text(count, format: .number)
                .font(.system(size: 45, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .accessibilityLabel("Tap count \(count)")
            Button(count == 0 ? "Tap to test" : "Tap again") {
                withAnimation { count += 1 }
            }
            .buttonStyle(.borderedProminent)
            .tint(.mint)
            .foregroundStyle(.black)
        }
        .minimumScaleFactor(0.75)
        .padding(.horizontal, 4)
    }
}

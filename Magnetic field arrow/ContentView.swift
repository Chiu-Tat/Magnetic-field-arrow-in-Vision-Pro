import SwiftUI

struct ContentView: View {
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @State private var opening = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Arrow Hand Control")
                .font(.largeTitle)	

            Button(opening ? "Opening..." : "Start") {
                Task {
                    opening = true
                    _ = await openImmersiveSpace(id: "ArrowSpace")
                    opening = false
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }
}

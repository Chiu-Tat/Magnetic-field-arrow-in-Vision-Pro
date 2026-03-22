//
//  ContentView.swift
//  Magnetic field arrow
//
//  Created by DA on 22/3/2026.
//

import SwiftUI
import RealityKit
import RealityKitContent

struct ContentView: View {
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @State private var openingImmersiveSpace = false

    var body: some View {
        VStack(spacing: 20) {
            Model3D(named: "Scene", bundle: realityKitContentBundle)
                .frame(height: 300)
                .padding(.bottom, 20)

            Text("Magnetic Field Arrow")
                .font(.largeTitle)

            Text("Open the immersive space and control the 3D arrow with your hand.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            Button(openingImmersiveSpace ? "Opening..." : "Start Hand Control") {
                Task {
                    openingImmersiveSpace = true
                    _ = await openImmersiveSpace(id: "ArrowSpace")
                    openingImmersiveSpace = false
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(openingImmersiveSpace)
        }
        .padding()
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
}

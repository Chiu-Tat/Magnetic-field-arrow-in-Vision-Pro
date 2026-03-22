import SwiftUI
import RealityKit
import ARKit
import simd

struct ImmersiveView: View {
    @StateObject private var handModel = HandTrackingModel()

    var body: some View {
        RealityView { content in
            let root = Entity()

            // Arrow shaft
            let shaftMesh = MeshResource.generateCylinder(height: 0.18, radius: 0.01)
            let shaftMaterial = SimpleMaterial()
            let shaft = ModelEntity(mesh: shaftMesh, materials: [shaftMaterial])
            shaft.position = [0, 0.09, 0]

            // Arrow head
            let headMesh = MeshResource.generateCone(height: 0.05, radius: 0.03)
            let headMaterial = SimpleMaterial()
            let head = ModelEntity(mesh: headMesh, materials: [headMaterial])
            head.position = [0, 0.205, 0]

            let arrow = Entity()
            arrow.name = "arrow"
            arrow.addChild(shaft)
            arrow.addChild(head)

            // Place arrow about 60 cm in front of user initially
            arrow.position = [0, 1.2, -0.6]

            root.addChild(arrow)
            content.add(root)
        } update: { content in
            guard let arrow = content.entities.first?.findEntity(named: "arrow"),
                  let wrist = handModel.wristPosition,
                  let tip = handModel.tipPosition else {
                return
            }

            let direction = simd_normalize(tip - wrist)

            // Move arrow near the wrist
            arrow.position = wrist

            // RealityKit's default "up" axis is Y. Rotate arrow so +Y points along direction.
            let from = SIMD3<Float>(0, 1, 0)
            let to = direction

            let dotValue = simd_dot(from, to)

            if dotValue > 0.999 {
                arrow.orientation = simd_quatf(angle: 0, axis: [0, 1, 0])
            } else if dotValue < -0.999 {
                arrow.orientation = simd_quatf(angle: .pi, axis: [1, 0, 0])
            } else {
                let axis = simd_normalize(simd_cross(from, to))
                let angle = acos(dotValue)
                arrow.orientation = simd_quatf(angle: angle, axis: axis)
            }
        }
        .task {
            await handModel.start()
        }
    }
}

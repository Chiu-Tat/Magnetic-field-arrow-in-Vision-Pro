import Foundation
import ARKit
import simd
import Combine

@MainActor
final class HandTrackingModel: ObservableObject {
    private let session = ARKitSession()
    private let handTracking = HandTrackingProvider()

    @Published var wristPosition: SIMD3<Float>?
    @Published var tipPosition: SIMD3<Float>?

    func start() async {
        guard HandTrackingProvider.isSupported else {
            print("Hand tracking not supported on this device.")
            return
        }

        do {
            try await session.run([handTracking])

            for await update in handTracking.anchorUpdates {
                let anchor = update.anchor

                guard anchor.isTracked,
                      let handSkeleton = anchor.handSkeleton else {
                    continue
                }

                // Use right hand. You can switch to left if you want.
                guard anchor.chirality == .right else { continue }

                let wrist = handSkeleton.joint(.wrist)
                let indexTip = handSkeleton.joint(.indexFingerTip)

                guard wrist.isTracked, indexTip.isTracked else { continue }

                let wristMatrix = matrix_multiply(anchor.originFromAnchorTransform,
                                                 wrist.anchorFromJointTransform)
                let tipMatrix = matrix_multiply(anchor.originFromAnchorTransform,
                                               indexTip.anchorFromJointTransform)

                wristPosition = SIMD3<Float>(
                    wristMatrix.columns.3.x,
                    wristMatrix.columns.3.y,
                    wristMatrix.columns.3.z
                )

                tipPosition = SIMD3<Float>(
                    tipMatrix.columns.3.x,
                    tipMatrix.columns.3.y,
                    tipMatrix.columns.3.z
                )
            }
        } catch {
            print("Failed to start hand tracking: \(error)")
        }
    }
}

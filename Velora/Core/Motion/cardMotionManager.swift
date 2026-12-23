//
//  cardMotionManager.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI
import CoreMotion
import Combine

@MainActor
final class CardMotionManager: ObservableObject {

    private let motionManager = CMMotionManager()

    @Published private(set) var offset: CGSize = .zero

    var isTilted: Bool {
        abs(offset.width) > 8 || abs(offset.height) > 8
    }

    func trackMotion() async {

        guard motionManager.isDeviceMotionAvailable else {
            return
        }

        motionManager.deviceMotionUpdateInterval = 1.0 / 30.0
        motionManager.startDeviceMotionUpdates()

        var referenceGravity: CMAcceleration?

        defer {
            motionManager.stopDeviceMotionUpdates()
            offset = .zero
        }

        while !Task.isCancelled {

            if let gravity = motionManager.deviceMotion?.gravity {

                if referenceGravity == nil {
                    referenceGravity = gravity
                }

                if let reference = referenceGravity {

                    let x = CGFloat(
                        (gravity.x - reference.x) * 250
                    )

                    let y = CGFloat(
                        (gravity.z - reference.z) * 250
                    )

                    let targetX = min(max(x, -100), 100)
                    let targetY = min(max(y, -100), 100)

                    offset = CGSize(
                        width: offset.width * 0.8 + targetX * 0.2,
                        height: offset.height * 0.8 + targetY * 0.2
                    )
                }
            }

            do {
                try await Task.sleep(for: .milliseconds(33))
            } catch {
                break
            }
        }
    }
}

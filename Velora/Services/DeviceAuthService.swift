//
//  DeviceAuthService.swift
//  Velora
//
//  Created by Nika Metreveli on 12/20/26.
//

import Foundation
import LocalAuthentication

@MainActor
struct DeviceAuthService {

    func canAuthenticate() -> Bool {

        let context = LAContext()

        return context.canEvaluatePolicy(
            .deviceOwnerAuthentication,
            error: nil
        )
    }

    func authenticate() async throws -> Bool {

        let context = LAContext()

        var error: NSError?

        guard context.canEvaluatePolicy(
            .deviceOwnerAuthentication,
            error: &error
        ) else {

            if let error {
                throw error
            }

            return false
        }

        return try await context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Unlock your Velora wallet."
        )
    }
}

//
//  BiometricAuthManager.swift
//  weWork
//
//  Created by Charlotte  on 26/04/2026.
//

import Foundation
import Combine
import LocalAuthentication

@MainActor
class BiometricAuthManager: ObservableObject {
    func authenticate() async throws -> Bool {
        let context = LAContext()
        var error: NSError?
        
        // Check if biometrics are available
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw error ?? NSError()
        }
        
        // Request authentication
        return try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Authenticate to view your payslip"
        )
    }
}

//
//  AuthenticationViewLogic.swift
//  weWork
//
//  Created by Charlotte  on 25/02/2026.
//


import Foundation
import SwiftUI
import Combine
import CryptoKit
import FirebaseAuth
import FirebaseFirestore

class AuthenticationViewLogic: ObservableObject {
    @Published var userRole: UserRole = .loggedOut
    @Published var errorMessage: String = ""
    @Published var showError: Bool = false

// Hash function using SHA256 from Apple's CryptoKit framework
// Converts sensitive data such as NI numbers and bank details
// into a fixed length hexadecimal string that cannot be reversed
// This ensures sensitive data is never stored in plain text in Firebase
    private func hash(_ value: String) -> String {
        let data = Data(value.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }


    func signIn(employeeNumber: String, password: String) {
        errorMessage = ""
        showError = false

        // TODO: replace with real API call
        if employeeNumber == "12345" && password == "password" {
            userRole = .admin
        } else if employeeNumber == "54321" && password == "password" {
            userRole = .manager
        } else if employeeNumber == "11111" && password == "password" {
            userRole = .employee
        } else {
            errorMessage = "Invalid employee number or password"
            showError = true
            userRole = .loggedOut
        }
    }

    func signOut() {
        userRole = .loggedOut
    }
}

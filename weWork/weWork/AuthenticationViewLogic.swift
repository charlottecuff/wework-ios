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
@preconcurrency import FirebaseFirestore

// global actor, it provides compile-time safety to prevent runtime crashes caused by background-thread UI modifications
@MainActor
class AuthenticationViewLogic: ObservableObject {
    @Published var userRole: UserRole = .loggedOut
    @Published var errorMessage: String = ""
    @Published var showError: Bool = false
    @Published var isLoading: Bool = false
    @Published var currentUserId: String = ""
    
    private var db: Firestore?
    init() {
        // Only create Firestore if GoogleService-Info.plist (and therefore Firebase) is present.
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            db = Firestore.firestore()
        } else {
            db = nil
            print("Firebase not configured — Firestore disabled (previews/local).")
        }
    }
    
    // Hash function using SHA256 from Apple's CryptoKit framework
    // Converts sensitive data such as NI numbers and bank details
    // into a fixed length hexadecimal string that cannot be reversed
    // This ensures sensitive data is never stored in plain text in Firebase
    private func hash(_ value: String) -> String {
        // Convert the input string to raw bytes using UTF8 encoding
        let data = Data(value.utf8)
        
        // Use SHA256 algorithm to scramble the bytes into a hash
        let hash = SHA256.hash(data: data)
        
        // Convert each byte to a two character hexadecimal string
        // and join them all together into one string
        return hash.compactMap { String(format: "%02x", $0) }.joined()
        
    }
    
    func register(name: String, surname: String, email: String, password: String, confirmPassword: String, employeeNumber: String){
        errorMessage = ""
        showError = false
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }// validating passwords match
        guard !name.isEmpty, !surname.isEmpty, !email.isEmpty, !employeeNumber.isEmpty else {
            errorMessage = "Please fill in all fields"
            showError = true
            return
        } // checking for empty fields
        
        guard let db = db else {
            errorMessage = "Firebase not configured"
            showError = true
            return
        }
        
        isLoading = true
        // checking to see if employee number already exists in Firestore
        db.collection("userAcc")
            .whereField("employeeNumber", isEqualTo: employeeNumber)
            .getDocuments { snapshot, error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                        self.showError = true
                        self.isLoading = false
                    }
                    return
                }
                guard let document = snapshot?.documents.first else {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = "Employee number not found"
                        self.showError = true
                    }
                    return
                }
                
                let data = document.data()
                // fields that must be empty or null for a first-time registration
                let fieldsToCheck = ["email", "name", "surname", "uid"]
                
                let isFirstTime = fieldsToCheck.allSatisfy { key in
                    if let v = data[key] as? String {
                        return v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    }
                    return data[key] == nil
                }
                
                guard isFirstTime else {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = "An account already exists for this employee number"
                        self.showError = true
                    }
                    return
                }
                
                // create Firebse Auth user
                Auth.auth().createUser(withEmail: email, password: password) { result, authError in
                    DispatchQueue.main.async {
                        if let authError = authError {
                            self.isLoading = false
                            self.errorMessage = authError.localizedDescription
                            self.showError = true
                            return
                        }
                        
                        guard let uid = result?.user.uid else {
                            self.isLoading = false
                            self.errorMessage = "Failed to create user"
                            self.showError = true
                            return
                        }
                        
                        //update the existing userAcc document
                        var updateData: [String: Any] = [
                            "email": email,
                            "name": name,
                            "surname": surname,
                            "uid": uid,
                            "registeredAt": FieldValue.serverTimestamp()
                        ]
                        // keep existing role if present
                        if let role = data["role"] as? String {
                            updateData["role"] = role
                        }
                        
                        
                        db.collection("userAcc").document(document.documentID).updateData(updateData) { updateError in
                            DispatchQueue.main.async {
                                self.isLoading = false
                                if let updateError = updateError {
                                    self.errorMessage = updateError.localizedDescription
                                    self.showError = true
                                    return
                                }
                                
                                // successfully registered and document updated
                                self.currentUserId = uid
                                if let roleString = updateData["role"] as? String {
                                    switch roleString {
                                    case "admin": self.userRole = .admin
                                    case "manager": self.userRole = .manager
                                    case "employee": self.userRole = .employee
                                    default: self.userRole = .loggedOut
                                    }
                                } else {
                                    self.userRole = .employee
                                }
                            }
                        }
                        
                    }
                }
            }
    }
    
    func signIn(employeeNumber: String, password: String) {
        errorMessage = ""
        showError = false
        isLoading = true

        guard let db = db else {
            // Safe failure when Firebase not configured (e.g. previews)
            DispatchQueue.main.async {
                self.isLoading = false
                self.errorMessage = "Firebase not configured"
                self.showError = true
            }
            return
        }
        
        db.collection("userAcc")
            .whereField("employeeNumber", isEqualTo: employeeNumber)
            .getDocuments { snapshot, error in
                if let error = error as NSError? {
                    // detailed log for Xcode console
                    print("Firestore getDocuments error: domain=\(error.domain) code=\(error.code) userInfo=\(error.userInfo)")
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = error.localizedDescription
                        self.showError = true
                    }
                    return
                }

                print("Firestore snapshot documents count:", snapshot?.documents.count ?? 0)
                if let docs = snapshot?.documents {
                    for doc in docs {
                        print("doc id: \(doc.documentID) data: \(doc.data())")
                    }
                }
                guard let document = snapshot?.documents.first,
                      let email = document.data()["email"] as? String,
                      let roleString = document.data()["role"] as? String else {
                    DispatchQueue.main.async {
                        self.errorMessage = "Employee number not found"
                        self.showError = true
                        self.isLoading = false
                    }
                    return
                }
            }
        
    func signOut() {
        do {
            try Auth.auth().signOut()
                // reset local state
                userRole = .loggedOut
               currentUserId = ""
               errorMessage = ""
               showError = false
               } catch {
                   errorMessage = error.localizedDescription
                   showError = true
               }
    }
        
    }
}

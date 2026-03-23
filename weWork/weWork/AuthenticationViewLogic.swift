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
    @Published var currentUserFirstName: String = ""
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
            print("Firebase not configured ")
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
    
    func register(firstname: String, surname: String, email: String, password: String, confirmPassword: String, employeeNumber: String){
        errorMessage = ""
        showError = false
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }// validating passwords match
        guard !firstname.isEmpty, !surname.isEmpty, !email.isEmpty, !employeeNumber.isEmpty else {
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
// sign in anonymously so Firestore rules allow the read
        // (rules require request.auth != null)
        
        let doLookup = {
            self.lookupAndRegister(
                db: db,
                firstname: firstname,
                surname: surname,
                email: email,
                password: password,
                employeeNumber: employeeNumber
            )
        }

         if Auth.auth().currentUser != nil {
            // already have a session (anonymous or real) — go straight to lookup
            doLookup()
        } else {
            Auth.auth().signInAnonymously { result, error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = "Auth error: \(error.localizedDescription)"
                        self.showError = true
                    }
                    return
                }
                print("Debug: signed in anonymously uid=\(result?.user.uid ?? "nil")")
                doLookup()
            }
        }
    }
    private func lookupAndRegister(db: Firestore, firstname: String, surname: String, email: String, password: String, employeeNumber: String) {
        print("Debug: running lookup as uid=\(Auth.auth().currentUser?.uid ?? "nil")")

        // checking to see if employee number already exists in Firestore
        db.collection("userAcc")
            .whereField("employeeNumber", isEqualTo: employeeNumber)
            .getDocuments { snapshot, error in
                if let error = error as NSError? {
                    print("Firestore error: domain=\(error.domain) code=\(error.code) msg=\(error.localizedDescription)")
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = error.localizedDescription
                        self.showError = true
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
                // fields that must be empty/nil for a first-time registration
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
                
               // link the anonymous user to email/password credentials
                // This upgrades the anonymous account rather than creating a new one
                let credential = EmailAuthProvider.credential(withEmail: email, password: password)

               if let anonymousUser = Auth.auth().currentUser, anonymousUser.isAnonymous {
                    // link anonymous session → real email/password account
                    anonymousUser.link(with: credential) { result, linkError in
                        if let linkError = linkError as NSError? {
                            // If email already exists in Auth, fall back to createUser
                            if linkError.code == AuthErrorCode.emailAlreadyInUse.rawValue {
                                self.createAndUpdateUser(db: db, email: email, password: password, name: firstname, surname: surname, document: document, data: data)
                            } else {
                                DispatchQueue.main.async {
                                    self.isLoading = false
                                    self.errorMessage = linkError.localizedDescription
                                    self.showError = true
                                }
                            }
                            return
                        }
                        guard let uid = result?.user.uid else { return }
                        self.updateFirestoreDocument(db: db, document: document, data: data, uid: uid, name: firstname, surname: surname, email: email)
                    }
                } else {
                    // already signed in as a real user — just create account
                    self.createAndUpdateUser(db: db, email: email, password: password, name: firstname, surname: surname, document: document, data: data)
                }
            }
    }
    private func createAndUpdateUser(db: Firestore, email: String, password: String, name: String, surname: String, document: QueryDocumentSnapshot, data: [String: Any]) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                }
                return
            }
            guard let uid = result?.user.uid else { return }
            self.updateFirestoreDocument(db: db, document: document, data: data, uid: uid, name: name, surname: surname, email: email)
        }
    }
    private func updateFirestoreDocument(db: Firestore, document: QueryDocumentSnapshot, data: [String: Any], uid: String, name: String, surname: String, email: String) {
        var updateData: [String: Any] = [
            "email": email,
            "name": name,
            "surname": surname,
            "uid": uid,
            "registeredAt": FieldValue.serverTimestamp()
        ]
        if let role = data["role"] as? String {
            updateData["role"] = role
        }

        db.collection("userAcc").document(document.documentID).updateData(updateData) { error in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    return
                }
                self.currentUserId = uid
                switch updateData["role"] as? String {
                case "admin":    self.userRole = .admin
                case "manager":  self.userRole = .manager
                default:         self.userRole = .employee
                }
            }
        }
    }
    
    func signIn(employeeNumber: String, password: String) {
        errorMessage = ""
        showError = false
        isLoading = true

        guard let db = db else {
            isLoading = false
            errorMessage = "Firebase not configured"
            showError = true
            return
        }

        let doQuery = {
            print("Attempting sign in with employeeNumber: '\(employeeNumber)'")
            db.collection("userAcc")
                .whereField("employeeNumber", isEqualTo: employeeNumber)
                .getDocuments { snapshot, error in
                    print("snapshot documents count: \(snapshot?.documents.count ?? -1)")
                    snapshot?.documents.forEach { doc in
                        print("found doc id=\(doc.documentID) data=\(doc.data())")
                    }
                    if let error = error as NSError? {
                        print("Firestore getDocuments error: domain=\(error.domain) code=\(error.code) userInfo=\(error.userInfo)")
                        DispatchQueue.main.async {
                            self.isLoading = false
                            self.errorMessage = error.localizedDescription
                            self.showError = true
                        }
                        return
                    }

                    guard let document = snapshot?.documents.first,
                          let email = document.data()["email"] as? String,
                          let roleString = document.data()["role"] as? String else {
                        print("Guard failed — document=\(String(describing: snapshot?.documents.first))")
                        DispatchQueue.main.async {
                            self.isLoading = false
                            self.errorMessage = "Employee number not found"
                            self.showError = true
                        }
                        return
                    }

                    let data = document.data()
                    let jobTitle = (data["jobTitle"] as? String ?? "").uppercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    let role = (data["role"] as? String ?? "").lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    print("Debug: jobTitle=\(jobTitle) role=\(role)")

                    let firstname = data["firstname"] as? String ?? ""

                    Auth.auth().signIn(withEmail: email, password: password) { result, authError in
                        DispatchQueue.main.async {               
                            self.isLoading = false
                            if let authError = authError {
                                self.errorMessage = authError.localizedDescription
                                self.showError = true
                                return
                            }
                            self.currentUserId = result?.user.uid ?? ""
                            self.currentUserFirstName = firstname

                            switch roleString {
                            case "admin":    self.userRole = .admin
                            case "manager":  self.userRole = .manager
                            case "employee": self.userRole = .employee
                            default:         self.userRole = .loggedOut
                            }

                            print("DEBUG: userRole set to \(self.userRole)")
                        }
                    }
                }
            
        }

        if Auth.auth().currentUser != nil {
            doQuery()
        } else {
            Auth.auth().signInAnonymously { result, error in
                if let error = error {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = "Auth error: \(error.localizedDescription)"
                        self.showError = true
                    }
                    return
                }
                doQuery()
            }
        }
    
    }   

    func signOut() {
        do {
            try Auth.auth().signOut()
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

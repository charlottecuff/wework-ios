//
//  ManageTeam.swift
//  weWork
//
//  Created by Charlotte  on 23/03/2026.
//

import Foundation
import Combine
import CryptoKit
@preconcurrency import FirebaseFirestore

struct Employee: Identifiable {
    let id: String           // Firestore document ID
    let employeeNumber: String
    let firstname: String
    let surname: String
    let jobTitle: String
    let role: String
    let email: String
    let phoneNumber: String
    let address: String
    let postcode: String
    let startDate: Date?
    let companyName: String
    let isTerminated: Bool

    init(id: String, data: [String: Any]) {
        self.id             = id
        self.employeeNumber = data["employeeNumber"] as? String ?? ""
        self.firstname      = data["firstname"]      as? String ?? ""
        self.surname        = data["surname"]        as? String ?? ""
        self.jobTitle       = data["jobTitle"]       as? String ?? ""
        self.role           = data["role"]           as? String ?? ""
        self.email          = data["email"]          as? String ?? ""
        self.phoneNumber    = data["phoneNumber"]    as? String ?? ""
        self.address        = data["address"]        as? String ?? ""
        self.postcode       = data["postcode"]       as? String ?? ""
        self.companyName    = data["companyName"]    as? String ?? ""
        self.isTerminated   = data["terminated"]     as? Bool   ?? false
        if let ts = data["startDate"] as? Timestamp {
            self.startDate = ts.dateValue()
        } else {
            self.startDate = nil
        }
    }
}

@MainActor
class ManageTeam: ObservableObject {
    @Published var employees: [Employee] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false

    private let db = Firestore.firestore()

    // SHA-256 hash for sensitive fields (NI, bank details)
    private func hash(_ value: String) -> String {
        let data = Data(value.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }

    // Fetch all active employees
    func fetchAllEmployees() {
        isLoading = true
        db.collection("employeID")
            .whereField("terminated", isEqualTo: false)
            .getDocuments { snapshot, error in
                self.isLoading = false
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    return
                }
                self.employees = snapshot?.documents.map {
                    Employee(id: $0.documentID, data: $0.data())
                } ?? []
            }
    }

    // Search employees by name or employee number
    func searchEmployees(query: String) {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            fetchAllEmployees()
            return
        }
        let lower = query.lowercased()
        // Filter the already-loaded list client-side
        employees = employees.filter {
            $0.firstname.lowercased().contains(lower) ||
            $0.surname.lowercased().contains(lower) ||
            $0.employeeNumber.lowercased().contains(lower) ||
            $0.jobTitle.lowercased().contains(lower)
        }
    }

    // Hire (create a new employee record)
    func hireEmployee(
        employeeNumber: String,
        firstname: String,
        surname: String,
        dateOfBirth: Date,
        jobTitle: String,
        role: String,
        email: String,
        phoneNumber: String,
        address: String,
        postcode: String,
        emergencyContact: String,
        startDate: Date,
        hourlyRate: String,
        hoursPerWeek: String,
        taxCode: String,
        passportNumber: String,
        NI: String,
        bankAccountNumber: String,
        bankSortCode: String,
        rightToWork: Bool,
        completion: @escaping (Bool) -> Void
    ) {
        isLoading = true
        let data: [String: Any] = [
            "employeeNumber":   employeeNumber,
            "firstname":        firstname,
            "surname":          surname,
            "dateOfBirth":      Timestamp(date: dateOfBirth),
            "jobTitle":         jobTitle,
            "role":             role,
            "email":            email,
            "phoneNumber":      phoneNumber,
            "address":          address,
            "postcode":         postcode,
            "emergencyContact": emergencyContact,
            "startDate":        Timestamp(date: startDate),
            "hourlyRate":       hourlyRate,
            "hoursPerWeek":     hoursPerWeek,
            "taxCode":          taxCode,
            "passportNumber":   passportNumber,
            "NI":               hash(NI),
            "bankAccountNumber": hash(bankAccountNumber),
            "bankSortCode":     hash(bankSortCode),
            "rightToWork":      rightToWork,
            "terminated":       false,
            "createdAt":        FieldValue.serverTimestamp()
        ]
        // Skeleton record so the hired employee can register via the Register screen
        let userAccSkeleton: [String: Any] = [
            "employeeNumber": employeeNumber,
            "role":           role,
            "jobTitle":       jobTitle,
            "firstname":      "",
            "name":           "",
            "surname":        "",
            "email":          "",
            "uid":            "",
            "createdAt":      FieldValue.serverTimestamp()
        ]

        db.collection("employeID").addDocument(data: data) { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                self.isLoading = false
                self.errorMessage = "Failed to save employee record: \(error.localizedDescription)"
                self.showError = true
                completion(false)
                return
            }
            // Write the userAcc skeleton so the employee can register later
            self.db.collection("userAcc").addDocument(data: userAccSkeleton) { accError in
                self.isLoading = false
                if let accError = accError {
                    self.errorMessage = "Employee saved but account setup failed: \(accError.localizedDescription)"
                    self.showError = true
                    completion(false)
                } else {
                    self.fetchAllEmployees()
                    completion(true)
                }
            }
        }
    }

    // MARK: - Fire (mark employee as terminated)
    func fireEmployee(employeeId: String, completion: @escaping (Bool) -> Void) {
        isLoading = true
        db.collection("employeID").document(employeeId).updateData([
            "terminated":    true,
            "terminatedAt":  FieldValue.serverTimestamp()
        ]) { error in
            self.isLoading = false
            if let error = error {
                self.errorMessage = error.localizedDescription
                self.showError = true
                completion(false)
            } else {
                self.employees.removeAll { $0.id == employeeId }
                completion(true)
            }
        }
    }
}

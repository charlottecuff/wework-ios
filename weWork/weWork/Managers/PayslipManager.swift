//
//  PayslipManager.swift
//  weWork
//
//  Created by Charlotte  on 27/04/2026.
//

import Foundation
import Combine
import FirebaseFirestore

@MainActor
class PayslipManager: ObservableObject {
    @Published var payslips: [Payslip] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    
    // Fetch payslips for a specific employee
    func fetchPayslips(employeeId: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let snapshot = try await db.collection("payslip")
                .whereField("employeeID", isEqualTo: employeeId)
                .order(by: "payDate", descending: true)
                .getDocuments()
            
            payslips = snapshot.documents.compactMap { doc in
                try? doc.data(as: Payslip.self)
            }
            isLoading = false
        } catch {
            errorMessage = "Failed to fetch payslips: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // Get most recent payslip
    func getMostRecentPayslip(employeeId: String) async -> Payslip? {
        do {
            let snapshot = try await db.collection("payslip")
                .whereField("employeeId", isEqualTo: employeeId)
                .order(by: "payDate", descending: true)
                .limit(to: 1)
                .getDocuments()
            
            return snapshot.documents.compactMap { doc in
                try? doc.data(as: Payslip.self)
            }.first
        } catch {
            print("Error fetching payslip: \(error)")
            return nil
        }
    }
    
    // Get most recent payslip for employee in specific company
    func getMostRecentPayslip(employeeId: String, companyId: String) async -> Payslip? {
        do {
            let snapshot = try await db.collection("payslips")
                .whereField("employeeId", isEqualTo: employeeId)
                .whereField("companyId", isEqualTo: companyId)
                .order(by: "payDate", descending: true)
                .limit(to: 1)
                .getDocuments()
            
            return snapshot.documents.compactMap { doc in
                try? doc.data(as: Payslip.self)
            }.first
        } catch {
            print("Error fetching payslip: \(error)")
            return nil
        }
    }
}


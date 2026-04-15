//
//  Sales.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation

struct Sale: Identifiable, Codable {
    let id: String
    let employeeId: String
    let employeeName: String
    let amount: Double
    let productName: String
    let category: SaleCategory
    let timestamp: Date
    let paymentMethod: PaymentMethod
    
    // Computed properties for ML (not stored in Firestore)
    var dayOfWeek: Int {
        Calendar.current.component(.weekday, from: timestamp)
    }
    
    var hourOfDay: Int {
        Calendar.current.component(.hour, from: timestamp)
    }
    
    var weekNumber: Int {
        Calendar.current.component(.weekOfYear, from: timestamp)
    }
    
    // Custom Codable to exclude computed properties
    enum CodingKeys: String, CodingKey {
        case id, employeeId, employeeName, amount
        case productName, category, timestamp, paymentMethod
    }
}

enum SaleCategory: String, Codable {
    case drink, starter, main, dessert, other
}

enum PaymentMethod: String, Codable {
    case cash, card
}
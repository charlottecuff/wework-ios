//
//  Payslip.swift
//  weWork
//
//  Created by Charlotte  on 27/04/2026.
//

import Foundation
import FirebaseFirestore

struct Payslip: Codable, Identifiable {
    @DocumentID var id: String?
    let employeeId: String
    let companyId: String
    let firstName: String
    let lastName: String
    
    // Pay period
    let payPeriodStart: Date
    let payPeriodEnd: Date
    let payDate: Date
    
    // Earnings
    let basicSalary: Double
    let serviceCharge: Double
    let hoursWorked: Double
    
    // Deductions
    let taxDeduction: Double
    let NI: Double
    let pensionContribution: Double
    let studentLoan: Double
    let taxcode: String
    
    // Computed totals (not stored in Firebase)
    var grossPay: Double {
        basicSalary + serviceCharge  
    }
    
    var totalDeductions: Double {
        taxDeduction + NI + pensionContribution + studentLoan 
    }
    
    // Company info
    let companyName: String
    let companyAddress: String
    
    // Exclude computed properties from Codable
    enum CodingKeys: String, CodingKey {
        case employeeId, companyId, firstName, lastName
        case payPeriodStart, payPeriodEnd, payDate
        case basicSalary, serviceCharge, hoursWorked
        case taxDeduction, NI, pensionContribution, studentLoan, taxcode
        case companyName, companyAddress
    }
}

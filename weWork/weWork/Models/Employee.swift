//
//  Employee.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation
@preconcurrency import FirebaseFirestore

struct Employee: Identifiable{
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

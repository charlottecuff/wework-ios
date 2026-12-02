//
//  Booking.swift
//  weWork
//
//  Created by Charlotte  on 15/04/2026.
//

import Foundation
import FirebaseFirestore

struct Booking: Identifiable, Codable {
    let id: String
    let dateTime: Date
    let numberOfPeople: Int
    let spendPerHead: Double
    let totalBill: Double
    let status: String  
    
    
    var dayOfWeek: Int {
        Calendar.current.component(.weekday, from: dateTime)
    }
    
    var hourOfDay: Int {
        Calendar.current.component(.hour, from: dateTime)
    }
    
    var timeSlot: String {
        let hour = hourOfDay
        if hour < 11 { return "breakfast" }
        if hour < 15 { return "lunch" }
        return "dinner"
    }
    
    // Exclude computed properties from Codable as they are derived from dateTime, i don't want to pass 
    // them into Firestore.
    enum CodingKeys: String, CodingKey {
        case id, dateTime, numberOfPeople, spendPerHead, totalBill, status
    }
}

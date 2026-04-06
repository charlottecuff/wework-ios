//
//  Shift.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation


struct Shift: Identifiable, Codable {
    let id: String                  // Firestore doc ID
    let employeeId: String
    let employeeName: String       
    let date: Date                 
    let scheduledStartTime: Date   
    let scheduledEndTime: Date      
    var clockInTime: Date?         
    var clockOutTime: Date?         
    var status: ShiftStatus
    let locationId: String?
    var actualHours: Double?
    
    
    var scheduledHours: Double {
        scheduledEndTime.timeIntervalSince(scheduledStartTime) / 3600
    }
    
    var actualHours: Double? {
        guard let clockIn = clockInTime, 
              let clockOut = clockOutTime else { return nil }
        return clockOut.timeIntervalSince(clockIn) / 3600
    }
    
    var isClockedIn: Bool {
        clockInTime != nil && clockOutTime == nil
    }
}

enum ShiftStatus: String, Codable {
    case scheduled      // scheduled but not started
    case inProgress     // Clocked in
    case completed      // Clocked out
    case cancelled      // Shift cancelled
    case noShow         // Employee didn't clock in
}

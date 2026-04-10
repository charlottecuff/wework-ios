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

    // Checking if its  5 minutes before shift so employee can clock in with QR code
    var canClockIn: Bool {
        let now = Date()
        let fiveMinutesBefore = scheduledStartTime.addingTimeInterval(-5 * 60)
        let fifteenMinutesAfter = scheduledStartTime.addingTimeInterval(15 * 60)
        
        return now >= fiveMinutesBefore && 
               now <= fifteenMinutesAfter && 
               status == .scheduled
    }
    
    // Check if shift is today
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}

enum ShiftStatus: String, Codable {
    case scheduled      // scheduled but not started
    case inProgress     // Clocked in
    case completed      // Clocked out
    case cancelled      // Shift cancelled
    case noShow         // Employee didn't clock in
}


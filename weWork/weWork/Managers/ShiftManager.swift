//
//  ShiftManager.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation
import FirebaseFirestore

@MainActor
class ShiftManager: ObservableObject {
    @Published var shifts: [Shift] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    // METHODS TO IMPLEMENT:
    
    func createShift(employeeId: String, employeeName: String,
                     date: Date, startTime: Date, endTime: Date){
        //Adds shift to Firestore "shifts" collection
        //Used by CreateRotaView
    }
     
    
    func fetchShiftsForEmployee(employeeId: String,
                                weekOffset: Int = 0){
        //Get employee's shifts for specific week
        //Real-time listener (updates @Published shifts)
        //Replaces dummyShifts in RotaView
    }
     
    
    func fetchShiftsForDate(date: Date) -> [Shift]{
        //Get all shifts for specific day
        //Used in shift assignment views
    }
       
    
    func clockIn(shiftId: String){
        //Update shift.clockInTime = Date()
        //Update shift.status = .inProgress
        //Called when QR scanned
    }
     
    
    func clockOut(shiftId: String){
        
    }
       //Update shift.clockOutTime = Date()
       //Update shift.status = .completed
       //Calculate actual hours worked
    
    func getTotalHoursThisWeek(employeeId: String) -> Double{
        //Sum all completed shift hours (last 7 days)
    }
   
    
    func cancelShift(shiftId: String){
        //Update shift.status = .cancelled
    }
      
    
    deinit {
        listener?.remove()  // Clean up Firestore listener
    }
}


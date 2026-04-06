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
    
    
    
    func createShift(employeeId: String, employeeName: String,
                     date: Date, startTime: Date, endTime: Date){
        isLoading = true
        errorMessage = nil
        
        //creating a shift srtuct instance:
        let newShift = Shift(
            id: UUID().uuidString, //creating a uniquic ID
            employeeID: employeeId,
            employeeName: employeeName,
            date: date,
            scheduledStartTime: startTime,
            schelduledEndTime: endTime,
            clockInTime: nil,
            clockOutTime: nil,
            status: .scheduled,
            locationId: nil,
            actualHours: 0.0,
        )
        
        do {
            try db.collection("shifts")
                .document(newShift.id)
                .setData(from:newShift) {
                    error in Task{
                        @MainActor in
                        self.isLoading = false
                        if let error = error {
                            self.errorMessage = "Failed to create  shift: \(error.localizedDescription)"
                        } else{
                            // created shift;
                        }
                    }
                }
        } catch {
            isLoading = false
            errorMessage = "Failed to create shift: \(error.localizedDescription)"
        }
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


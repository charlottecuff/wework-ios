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
       //collecting the current week's dates
        let calender = Calender.current
        let today = calender.startOfDay(for: Date())
        
        //setting it from Monday to Sunday
        guard let targetWeek = calender.date(byAdding: .day, value: weekOffset * 7, to: today),
              let weekStart = calender.date([.calender, .yearForWeekOfYear, weekOfYear] from: targetWeek).date,
              let weekEnd = calender.date(byAdding: .day, value: 7, to: weekStart) else {
            return
        }
        
        isLoading = true
        
        // removing prevouis listener to avoid memory leaks
        listener?.remove()
        
        // creating a real time listener: this is used to get updates in the rota
        // .addSnapshotListener - callback fires whenever data changes
        listener = db.collection("shifts")
            .whereField("employeeID", isEqualTo: employeeId)
            .whereField("date", isGreaterThanOrEqualTo: weekStart)
            .whereField("date", isLessThan: weekEnd)
            .addSnapshotListener { (snapshot, error) in
                Task{
                    @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.errorMessage = "Failed to fetch shifts: \(error.localizedDescription)"
                        return
                    }
                    // Convert Firestore documents to Shift objects
                    guard let documents = snapshot?.documents else { return }
                    
                    self.shifts = documents.compactMap { doc in
                        try? doc.data(as: Shift.self)
                    }
                }
            }
    }
     
    
    func fetchShiftsByDate(date: Date) -> [Shift]{
        let calender = Calender.current
        let startOfday = calender.startOfDay(for: date)
        guard let endOfDay = calender.date(byAdding: .day, value: 1, to: startOfDay) else{
            return []
        }
        
        do {
            let snapshot = try await db.collection("shifts")
                .whereField("date", isGreaterThanOrEqualTo: startOfday)
                .whereField("date", isLessThan: endOfDay)
            
            return snapshot.documents.compactMap {doc in
                try? doc.data(as: Shift.self)
            }
        } catch {
            errorMessage = " failed to get shift: \(error.localizedDescription)"
            return []
        }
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


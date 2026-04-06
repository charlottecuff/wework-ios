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
    var objectWillChange: ObservableObjectPublisher
    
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
       
    
    func clockIn(shiftId: String) {
        
        db.collection("shifts")
          .document(shiftId)
          .updateData([
              "clockInTime": Timestamp(date: Date()),  // Convert Date to Firestore Timestamp
              "status": ShiftStatus.inProgress.rawValue  // Enum to String
          ]) { [weak self] error in
              Task { @MainActor in
                  if let error = error {
                      self?.errorMessage = "Clock in failed: \(error.localizedDescription)"
                  }
                  // Success - listener will automatically update @Published shifts
              }
          }
    }
     
    
    func clockOut(shiftId: String) {
        db.collection("shifts")
          .document(shiftId)
          .updateData([
              "clockOutTime": Timestamp(date: Date()),
              "status": ShiftStatus.completed.rawValue
          ]) { [weak self] error in
              Task { @MainActor in
                  if let error = error {
                      self?.errorMessage = "Clock out failed: \(error.localizedDescription)"
                  }
              }
          }
    }
    
    func getTotalHoursThisWeek(employeeId: String) async -> Double {
        let calendar = Calendar.current
        let today = Date()
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) else {
            return 0
        }
        
        do {
            let snapshot = try await db.collection("shifts")
                .whereField("employeeId", isEqualTo: employeeId)
                .whereField("date", isGreaterThanOrEqualTo: weekAgo)
                .whereField("status", isEqualTo: ShiftStatus.completed.rawValue)
                .getDocuments()
            let completedShifts = snapshot.documents.compactMap { doc in
                try? doc.data(as: Shift.self)
            }
            
            // Sum up actual hours from completed shifts
            return completedShifts.reduce(0.0) { total, shift in
                total + (shift.actualHours ?? 0)
            }
        } catch {
            errorMessage = "Failed to calculate hours: \(error.localizedDescription)"
            return 0
        }
    }
   
    
    func cancelShift(shiftId: String) {
        db.collection("shifts")
          .document(shiftId)
          .updateData([
              "status": ShiftStatus.cancelled.rawValue
          ]) { [weak self] error in
              Task { @MainActor in
                  if let error = error {
                      self?.errorMessage = "Cancel failed: \(error.localizedDescription)"
                  }
              }
          }
    }
      
    
    deinit {
        listener?.remove()  // Clean up Firestore listener
    }
}


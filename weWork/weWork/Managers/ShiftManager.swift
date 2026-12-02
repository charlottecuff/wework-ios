//
//  ShiftManager.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation
import Combine
import FirebaseFirestore
import CoreImage.CIFilterBuiltins

@MainActor
class ShiftManager: ObservableObject {
    
    @Published var shifts: [Shift] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    
    
    func createShift(employeeId: String, employeeName: String,
                 date: Date, startTime: Date, endTime: Date, role: String = "Staff"){
        isLoading = true
        errorMessage = nil
        
        print("[ShiftManager] createShift called for \(employeeName), date: \(date)")
        
        //creating a shift struct instance:
        let newShift = Shift(
            id: UUID().uuidString,
            employeeId: employeeId,
            employeeName: employeeName,
            date: date,
            scheduledStartTime: startTime,
            scheduledEndTime: endTime,
            clockInTime: nil,
            clockOutTime: nil,
            status: .scheduled,
            locationId: role
        )
        
        do {
            print("[ShiftManager] Writing document id: \(newShift.id)")
            try db.collection("shifts")
                .document(newShift.id)
                .setData(from: newShift) { error in
                    Task { @MainActor in
                        self.isLoading = false
                        if let error = error {
                            print("[ShiftManager] Firestore write FAILED: \(error.localizedDescription)")
                            self.errorMessage = "Failed to create shift: \(error.localizedDescription)"
                        } else {
                            print("[ShiftManager] Firestore write SUCCESS")
                        }
                    }
                }
        } catch {
            isLoading = false
            print("[ShiftManager] Encoding FAILED: \(error.localizedDescription)")
            errorMessage = "Failed to create shift: \(error.localizedDescription)"
        }
    }
     
    
    func fetchShiftsForEmployee(employeeId: String, weekOffset: Int = 0) {
        print("[ShiftManager] fetching for id: '\(employeeId)', weekOffset: \(weekOffset)")
       //collecting the current week's dates
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        //setting it from Monday to Sunday
        guard let targetWeek = calendar.date(byAdding: .day, value: weekOffset * 7, to: today),
              let weekStart = calendar.dateComponents([.calendar, .yearForWeekOfYear, .weekOfYear], from: targetWeek).date,
              let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else {
            return
        }
        
        isLoading = true
        
        // removing prevouis listener to avoid memory leaks
        listener?.remove()
        
        // creating a real time listener: this is used to get updates in the rota
        // .addSnapshotListener - callback fires whenever data changes
        listener = db.collection("shifts")
            .whereField("employeeId", isEqualTo: employeeId) 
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
     
    // asyync is used to allow you to wair in the function to get data. In Swift, you can only use await (to call async functions) inside an async function.
    func fetchShiftsByDate(date: Date) async -> [Shift]{
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)  // Change to uppercase D
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            return []
        }
        
        do {
            let snapshot = try await db.collection("shifts")
                .whereField("date", isGreaterThanOrEqualTo: startOfDay)
                .whereField("date", isLessThan: endOfDay)
                .getDocuments()
            
            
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
      
     func generateQRCode(for shift: Shift) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        
        // Create secure token with timestamp
        let qrData = """
        {
            "shiftId": "\(shift.id)",
            "employeeId": "\(shift.employeeId)",
            "timestamp": "\(Date().timeIntervalSince1970)",
            "token": "\(UUID().uuidString)"
        }
        """
        
        guard let data = qrData.data(using: .utf8) else { return nil }
        
        // Setting the input FIRST
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("H", forKey: "inputCorrectionLevel")
        
        // then the output is generated, this order is important for the QR code to be created correctly
        guard let qrImage = filter.outputImage else { return nil }
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledQR = qrImage.transformed(by: transform)
        
        guard let cgImage = context.createCGImage(scaledQR, from: scaledQR.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    func fetchAllShiftsForWeek(startDate: Date, endDate: Date) {
        isLoading = true
        
        // Remove previous listener
        listener?.remove()
        
        // Create real-time listener for the week
        listener = db.collection("shifts")
            .whereField("date", isGreaterThanOrEqualTo: startDate)
            .whereField("date", isLessThan: endDate)
            .addSnapshotListener { (snapshot, error) in
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.errorMessage = "Failed to fetch shifts: \(error.localizedDescription)"
                        return
                    }
                    
                    guard let documents = snapshot?.documents else { return }
                    
                    self.shifts = documents.compactMap { doc in
                        try? doc.data(as: Shift.self)
                    }
                }
            }
    }
    
    func deleteShift(shiftId: String) {
        db.collection("shifts").document(shiftId).delete { [weak self] error in
            Task { @MainActor in
                if let error = error {
                    self?.errorMessage = "Failed to delete shift: \(error.localizedDescription)"
                }
            }
        }
    }
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    deinit {
        listener?.remove()  // Clean up Firestore listener
    }
}






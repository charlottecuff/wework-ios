//
//  BookingManager.swift
//  weWork
//
//  Created by Charlotte  on 15/04/2026.
//

import Foundation
import Combine
import FirebaseFirestore

@MainActor
class BookingManager: ObservableObject {
    @Published var bookings: [Booking] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    //  - Fetch Methods
    
    // Query bookings by date range with real-time listener
    func fetchBookings(startDate: Date, endDate: Date) {
        isLoading = true
        listener?.remove()
        
        listener = db.collection("bookings")
            .whereField("dateTime", isGreaterThanOrEqualTo: startDate)
            .whereField("dateTime", isLessThan: endDate)
            .order(by: "dateTime", descending: true)
            .addSnapshotListener { (snapshot, error) in
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.errorMessage = "Failed to fetch bookings: \(error.localizedDescription)"
                        return
                    }
                    
                    guard let documents = snapshot?.documents else { return }
                    
                    self.bookings = documents.compactMap { doc in
                        try? doc.data(as: Booking.self)
                    }
                }
            }
    }
    
    //  - Aggregation Methods (for Analytics)
    
    // Get bookings by hour of day (for peak time chart)
    func getBookingsByHour() -> [Int: Int] {
        Dictionary(grouping: bookings, by: { $0.hourOfDay })
            .mapValues { $0.count }
    }
    
    // Get bookings by day of week (1 = Sunday, 7 = Saturday)
    func getBookingsByDayOfWeek() -> [Int: Int] {
        Dictionary(grouping: bookings, by: { $0.dayOfWeek })
            .mapValues { $0.count }
    }
    
    // Average party size
    func getAveragePartySize() -> Double {
        guard !bookings.isEmpty else { return 0 }
        let total = bookings.reduce(0) { $0 + $1.numberOfPeople }
        return Double(total) / Double(bookings.count)
    }
    
    // Average spend per head
    func getAverageSpendPerHead() -> Double {
        guard !bookings.isEmpty else { return 0 }
        let total = bookings.reduce(0) { $0 + $1.spendPerHead }
        return total / Double(bookings.count)
    }
    
    // Total revenue from bookings
    func getTotalRevenue() -> Double {
        bookings.reduce(0) { $0 + $1.totalBill }
    }
    
    // Get bookings for specific time slot
    func getBookingsByTimeSlot() -> [String: Int] {
        Dictionary(grouping: bookings, by: { $0.timeSlot })
            .mapValues { $0.count }
    }
    
    // - ML Training Data Export
    
    // Export data for CreateML
    func exportMLTrainingData() -> String {
        var csv = "dayOfWeek,hour,isWeekend,timeSlot,numberOfPeople,totalBill\n"
        
        for booking in bookings {
            let isWeekend = booking.dayOfWeek == 1 || booking.dayOfWeek == 7 ? 1 : 0
            csv += "\(booking.dayOfWeek),\(booking.hourOfDay),\(isWeekend),\(booking.timeSlot),\(booking.numberOfPeople),\(booking.totalBill)\n"
        }
        
        return csv
    }
    
    deinit {
        listener?.remove()
    }
}

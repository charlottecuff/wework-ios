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
  
    
    //  - CreateML Dataset Export Functions
    // Fetch ALL bookings from Firebase
    func fetchAllBookingsForExport() async throws -> [Booking] {
        
        let snapshot = try await db.collection("bookings")
            .order(by: "dateTime", descending: false)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            try? doc.data(as: Booking.self)
        }
    }

    // Export Dataset 1: Demand Forecasting (aggregated by hour)
    func exportDemandDataset(bookings: [Booking]) -> String {
        // Group bookings by date+hour combination
        var hourlyData: [String: Int] = [:] 
        
        for booking in bookings {
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year, .month, .day, .hour], from: booking.dateTime)
            let key = "\(components.year!)-\(components.month!)-\(components.day!)-\(components.hour!)"
            hourlyData[key, default: 0] += 1
        }
        
        // Build CSV
        var csv = "year,month,day,dayOfWeek,hour,isWeekend,weekOfYear,bookingCount\n"
        
        for (key, count) in hourlyData {
            let parts = key.split(separator: "-").map { Int($0)! }
            let year = parts[0], month = parts[1], day = parts[2], hour = parts[3]
            
            var components = DateComponents(year: year, month: month, day: day, hour: hour)
            let date = Calendar.current.date(from: components)!
            
            let dayOfWeek = Calendar.current.component(.weekday, from: date)
            let weekOfYear = Calendar.current.component(.weekOfYear, from: date)
            let isWeekend = (dayOfWeek == 1 || dayOfWeek == 7) ? 1 : 0
            
            csv += "\(year),\(month),\(day),\(dayOfWeek),\(hour),\(isWeekend),\(weekOfYear),\(count)\n"
        }
        
        return csv
    }

    // Export Dataset 2: Revenue Prediction 
    func exportRevenueDataset(bookings: [Booking]) -> String {
        var csv = "dayOfWeek,hour,isWeekend,timeSlot,numberOfPeople,totalBill\n"
        
        for booking in bookings {
            let isWeekend = (booking.dayOfWeek == 1 || booking.dayOfWeek == 7) ? 1 : 0
            csv += "\(booking.dayOfWeek),\(booking.hourOfDay),\(isWeekend),\(booking.timeSlot),\(booking.numberOfPeople),\(booking.totalBill)\n"
        }
        
        return csv
    }

    // Export Dataset 3: Party Size Prediction (per booking)
    func exportPartySizeDataset(bookings: [Booking]) -> String {
        var csv = "dayOfWeek,hour,isWeekend,timeSlot,numberOfPeople\n"
        
        for booking in bookings {
            let isWeekend = (booking.dayOfWeek == 1 || booking.dayOfWeek == 7) ? 1 : 0
            csv += "\(booking.dayOfWeek),\(booking.hourOfDay),\(isWeekend),\(booking.timeSlot),\(booking.numberOfPeople)\n"
        }
        
        return csv
    }

    // Save CSV to iPhone Files for easy export
    func saveCSVToFiles(csvContent: String, filename: String) throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent(filename)
        
        try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
        print(" Saved: \(fileURL.path)")
        
        return fileURL
    }

    // Main export coordinator 
    func exportAllDatasetsForML() async throws -> [URL] {
        print(" Starting ML dataset export...")
        
        // Step 1: Fetch all bookings
        let allBookings = try await fetchAllBookingsForExport()
        print("Fetched \(allBookings.count) bookings from Firebase")
        
        // Step 2: Generate three CSVs
        let demandCSV = exportDemandDataset(bookings: allBookings)
        let revenueCSV = exportRevenueDataset(bookings: allBookings)
        let partySizeCSV = exportPartySizeDataset(bookings: allBookings)
        
        // Step 3: Save to Files app
        let urls = try [
            saveCSVToFiles(csvContent: demandCSV, filename: "demand_dataset.csv"),
            saveCSVToFiles(csvContent: revenueCSV, filename: "revenue_dataset.csv"),
            saveCSVToFiles(csvContent: partySizeCSV, filename: "partysize_dataset.csv")
        ]
        
        print(" All datasets exported successfully!")
        return urls
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    deinit {
        listener?.remove()
    }
}


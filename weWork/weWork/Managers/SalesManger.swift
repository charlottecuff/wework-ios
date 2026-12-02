//
//  SalesManger.swift
//  weWork
//
//  Created by Charlotte  on 05/04/2026.
//

import Foundation
import Combine
import FirebaseFirestore


@MainActor
class SalesManager: ObservableObject {
    @Published var sales: [Sale] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    // Add sale to Firestore
    func addSale(employeeId: String, employeeName: String, amount: Double, product: String, category: SaleCategory, paymentMethod: PaymentMethod, timestamp: Date = Date()) {
        isLoading = true
        errorMessage = nil
        
        let sale = Sale(
            id: UUID().uuidString,
            employeeId: employeeId,
            employeeName: employeeName,
            amount: amount,
            productName: product,
            category: category,
            timestamp: timestamp,
            paymentMethod: paymentMethod
        )
        
        do {
            try db.collection("sales")
                .document(sale.id)
                .setData(from: sale) { error in
                    Task { @MainActor in
                        self.isLoading = false
                        if let error = error {
                            self.errorMessage = "Failed to add sale: \(error.localizedDescription)"
                        }
                    }
                }
        } catch {
            isLoading = false
            errorMessage = "Failed to encode sale: \(error.localizedDescription)"
        }
    }
    
    // Query sales by date range with real-time listener
    func fetchSales(startDate: Date, endDate: Date) {
        isLoading = true
        
        // Remove previous listener
        listener?.remove()
        
        listener = db.collection("sales")
            .whereField("timestamp", isGreaterThanOrEqualTo: startDate)
            .whereField("timestamp", isLessThan: endDate)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { (snapshot, error) in
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.errorMessage = "Failed to fetch sales: \(error.localizedDescription)"
                        return
                    }
                    
                    guard let documents = snapshot?.documents else { return }
                    
                    self.sales = documents.compactMap { doc in
                        try? doc.data(as: Sale.self)
                    }
                }
            }
    }
    
    // Get employee's recent sales
    func fetchSalesByEmployee(employeeId: String, days: Int = 7) {
        let calendar = Calendar.current
        guard let startDate = calendar.date(byAdding: .day, value: -days, to: Date()) else { return }
        
        isLoading = true
        listener?.remove()
        
        listener = db.collection("sales")
            .whereField("employeeId", isEqualTo: employeeId)
            .whereField("timestamp", isGreaterThanOrEqualTo: startDate)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { (snapshot, error) in
                Task { @MainActor in
                    self.isLoading = false
                    if let error = error {
                        self.errorMessage = "Failed to fetch employee sales: \(error.localizedDescription)"
                        return
                    }
                    
                    guard let documents = snapshot?.documents else { return }
                    
                    self.sales = documents.compactMap { doc in
                        try? doc.data(as: Sale.self)
                    }
                }
            }
    }
    
    // Sum all sales for specific day
    func getDailySales(for date: Date) -> Double {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            return 0
        }
        
        return sales
            .filter { $0.timestamp >= startOfDay && $0.timestamp < endOfDay }
            .reduce(0) { $0 + $1.amount }
    }
    
    // Sum last 7 days sales
    func getWeeklySales() -> Double {
        let calendar = Calendar.current
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) else {
            return 0
        }
        
        return sales
            .filter { $0.timestamp >= weekAgo }
            .reduce(0) { $0 + $1.amount }
    }
    
    // Aggregate by product, return top sellers
    func getTopProducts(limit: Int = 5) -> [(String, Double)] {
        // Group by product name and sum amounts
        let productTotals = Dictionary(grouping: sales, by: { $0.productName })
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
        
        // Sort by amount descending and take top N
        return productTotals
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { ($0.key, $0.value) }
    }
    
    // Get daily sales for last N days (for chart)
    func getDailyBreakdown(days: Int = 7) -> [(Date, Double)] {
        let calendar = Calendar.current
        var result: [(Date, Double)] = []
        
        for i in (0..<days).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: Date()) else { continue }
            let startOfDay = calendar.startOfDay(for: date)
            result.append((startOfDay, getDailySales(for: startOfDay)))
        }
        
        return result
    }
    
    // GENERATE REALISTIC TRAINING DATA FOR ML
    func generateDummyData(days: Int = 90, companyId: String) {
        print("[SalesManager] Generating \(days) days of dummy data...")
        
        let products: [(String, SaleCategory, Double)] = [
            ("Latte", .drink, 3.50),
            ("Cappuccino", .drink, 3.20),
            ("Flat White", .drink, 3.80),
            ("Espresso", .drink, 2.50),
            ("Tea", .drink, 2.00),
            ("Soup", .starter, 5.50),
            ("Garlic Bread", .starter, 4.00),
            ("Bruschetta", .starter, 6.50),
            ("Burger", .main, 12.00),
            ("Fish & Chips", .main, 14.50),
            ("Steak", .main, 22.00),
            ("Pasta", .main, 11.00),
            ("Salad", .main, 9.50),
            ("Brownie", .dessert, 4.50),
            ("Ice Cream", .dessert, 3.50),
            ("Cheesecake", .dessert, 5.50)
        ]
        
        let employeeIds = ["E001", "E002", "E003", "E004", "E005"]
        let employeeNames = ["Alice Brown", "Bob Smith", "Charlie Davis", "Diana Evans", "Eve Wilson"]
        
        let calendar = Calendar.current
        
        // Generate sales for past 90 days
        for dayOffset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else { continue }
            
            let dayOfWeek = calendar.component(.weekday, from: date)
            let isWeekend = dayOfWeek == 1 || dayOfWeek == 7 // Sunday or Saturday
            
            // Weekend gets MORE traffic (busier than weekdays)
            let averageTransactions = isWeekend ? Int.random(in: 100...125) : Int.random(in: 40...60)
            
            for _ in 0..<averageTransactions {
                // Generate realistic time distribution
                let hour: Int
                if isWeekend {
                    // Weekend: spread throughout day (10am-8pm)
                    hour = Int.random(in: 10...20)
                } else {
                    // Weekday: lunch peak (12pm-2pm) gets 40% of traffic
                    if Double.random(in: 0...1) < 0.4 {
                        hour = Int.random(in: 12...14) // Lunch rush
                    } else {
                        hour = Int.random(in: 8...20) // Rest of day
                    }
                }
                
                let minute = Int.random(in: 0...59)
                guard let saleTime = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date) else { continue }
                
                // Select random product
                let product = products.randomElement()!
                
                // Add variation to price (±20%)
                let basePrice = product.2
                let variation = Double.random(in: 0.8...1.2)
                let finalAmount = (basePrice * variation).rounded(toPlaces: 2)
                
                // Random employee and payment method
                let employeeIndex = Int.random(in: 0..<employeeIds.count)
                let paymentMethod: PaymentMethod = Double.random(in: 0...1) < 0.6 ? .card : .cash
                
                // Add to Firestore
                addSale(
                    employeeId: employeeIds[employeeIndex],
                    employeeName: employeeNames[employeeIndex],
                    amount: finalAmount,
                    product: product.0,
                    category: product.1,
                    paymentMethod: paymentMethod,
                    timestamp: saleTime
                )
            }
        }
        
        print("[SalesManager] Dummy data generation complete")
    }

    func getTotalRevenue() -> Double {
        sales.reduce(0) { $0 + $1.amount }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    // deinitailiser used to destroy the listener when the SalesManager is destroyed from memory. 
    deinit {
        listener?.remove()
    }
}

// Helper extension for rounding
extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}




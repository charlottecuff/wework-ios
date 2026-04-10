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
    
    // METHODS TO IMPLEMENT:
    
     func addSale(employeeId: String, amount: Double, product: String, category: SaleCategory, paymentMethod: PaymentMethod){
        // Adds sale to Firestore "sales" collection
     }
   
    
    func fetchSales(startDate: Date, endDate: Date){
        // Query sales by date range
        // Store in @Published sales array
    }
      
    
    func fetchSalesByEmployee(employeeId: String, days: Int = 7){
        // Get employee's recent sales
    }
       
    
   //func getDailySales(for date: Date) -> Double{
        //Sum all sales for specific day
    //}
   
    
   // func getWeeklySales() -> Double{
        //Sum last 7 days sales
   // }
      
   // func getTopProducts(limit: Int = 5) -> [(String, Double)]{
        //Aggregate by productName, return top sellers
   // }
      
    
    func generateDummyData(days: Int = 90){
        //Creates realistic training data
        //Patterns: weekday peaks (lunch 12-2pm), weekend drops
        //Random but believable amounts (£2-50)
    }
       
}

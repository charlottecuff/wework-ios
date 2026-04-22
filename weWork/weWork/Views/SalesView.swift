//
//  SalesView.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI
import Charts

struct SalesView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @StateObject private var salesManager = SalesManager()
    
    @State private var selectedPeriod: TimePeriod = .thisWeek
    @State private var selectedDate = Date()
    @State private var profitInput = ""
    @State private var expensesInput = ""
    
    enum TimePeriod: String, CaseIterable {
        case thisWeek = "This Week"
        case thisMonth = "This Month"
        case last30Days = "Last 30 Days"
    }
    
    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255),
            Color(red: 15/255, green: 81/255, blue: 97/255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        ZStack {
            backgroundGradient.ignoresSafeArea()
            
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Top bar
                    WeWorkTopbar(showBackButton: true, notificationCount: 2)
                        .environmentObject(authViewLogic)
                    
                    // Sales Insights Card
                    salesInsightsCard
                        .padding(.horizontal, 24)
                    
                    // Data Entry Form
                    dataEntryForm
                        .padding(.horizontal, 24)
                }
            }
            .onAppear {
            fetchSalesData()
            
            // Debug logging
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                print("=== SALES DEBUG ===")
                print("Total sales fetched: \(salesManager.sales.count)")
                print("Total revenue: £\(calculateTotalRevenue())")
                print("====================")
            }
        }
        }
    }
    
    // - Sales Insights Card
    private var salesInsightsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("SALES INSIGHTS")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Menu {
                    ForEach(TimePeriod.allCases, id: \.self) { period in
                        Button(period.rawValue) {
                            selectedPeriod = period
                            fetchSalesData()
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedPeriod.rawValue)
                            .foregroundColor(.white)
                        Image(systemName: "chevron.down")
                            .foregroundColor(.white)
                    }
                    .font(.subheadline)
                }
            }
            
            // Total Revenue
            Text(String(format: "%.2f", calculateTotalRevenue()))
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
            
            // Chart
            if #available(iOS 16.0, *) {
                dailySalesChart
                    .frame(height: 200)
            } else {
                Text("Charts require iOS 16+")
                    .foregroundColor(.white.opacity(0.6))
                    .frame(height: 200)
            }
            
            // Legend
            HStack(spacing: 20) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(red: 90/255, green: 155/255, blue: 122/255))
                        .frame(width: 12, height: 12)
                    Text("PROFIT")
                        .font(.caption)
                        .foregroundColor(.white)
                }
                
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(red: 217/255, green: 98/255, blue: 98/255))
                        .frame(width: 12, height: 12)
                    Text("EXPENSES")
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(24)
        .background(
            Color.white.opacity(0.15)
                .cornerRadius(20)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
    
    //  - Chart
    @available(iOS 16.0, *)
    private var dailySalesChart: some View {
        let data = salesManager.getDailyBreakdown(days: 7)
        
        return Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                // Profit bars (teal)
                BarMark(
                    x: .value("Day", dayName(from: item.0)),
                    y: .value("Profit", item.1 * 0.7) // 70% profit margin estimate
                )
                .foregroundStyle(Color(red: 90/255, green: 155/255, blue: 122/255))
                .cornerRadius(8)
                
                // Expenses bars (red)
                BarMark(
                    x: .value("Day", dayName(from: item.0)),
                    y: .value("Expenses", item.1 * 0.3) // 30% expenses
                )
                .foregroundStyle(Color(red: 217/255, green: 98/255, blue: 98/255))
                .cornerRadius(8)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisGridLine()
                    .foregroundStyle(.white.opacity(0.2))
                AxisValueLabel()
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }
    
    //  - Data Entry Form
    private var dataEntryForm: some View {
        VStack(spacing: 16) {
            // Date Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Date")
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .colorScheme(.dark)
                    .padding()
                    .background(
                        Color.white.opacity(0.15)
                            .cornerRadius(12)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            
            // Profit and Expenses Fields
            HStack(spacing: 12) {
                // Profit
                VStack(alignment: .leading, spacing: 8) {
                    Text("Profit")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("£")
                            .foregroundColor(.white.opacity(0.6))
                        TextField("", text: $profitInput)
                            .keyboardType(.decimalPad)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(
                        Color.white.opacity(0.15)
                            .cornerRadius(12)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                }
                
                // Expenses
                VStack(alignment: .leading, spacing: 8) {
                    Text("Expenses")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    HStack {
                        Text("£")
                            .foregroundColor(.white.opacity(0.6))
                        TextField("", text: $expensesInput)
                            .keyboardType(.decimalPad)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(
                        Color.white.opacity(0.15)
                            .cornerRadius(12)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
                }
            }
            
            // Submit Button
            Button {
                submitData()
            } label: {
                Text("Submit")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .padding(24)
        .background(
            Color.white.opacity(0.15)
                .cornerRadius(20)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
    
    // - Helper Functions
    private func fetchSalesData() {
        let calendar = Calendar.current
        let today = Date()  
        var startDate: Date
        var endDate: Date   
        
        switch selectedPeriod {
        case .thisWeek:
            startDate = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        case .thisMonth:
            startDate = calendar.date(byAdding: .month, value: -1, to: today) ?? today
        case .last30Days:
            startDate = calendar.date(byAdding: .day, value: -30, to: today) ?? today
        }
        
        // Add 1 day to include today's data
        endDate = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        
        salesManager.fetchSales(startDate: startDate, endDate: endDate)
    }
    
    private func calculateTotalRevenue() -> Double {
        salesManager.sales.reduce(0) { $0 + $1.amount }
    }
    
    private func dayName(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private func submitData() {
        guard let profit = Double(profitInput),
              let expenses = Double(expensesInput) else {
            return
        }
        
        // For now, just log - you can extend this to save to Firestore
        print("Submitted: Date=\(selectedDate), Profit=£\(profit), Expenses=£\(expenses)")
        
        // Clear inputs
        profitInput = ""
        expensesInput = ""
    }
}

#Preview {
    SalesView()
        .environmentObject(AuthenticationViewLogic())
}

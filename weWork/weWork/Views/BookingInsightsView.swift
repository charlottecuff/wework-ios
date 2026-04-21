//
//  BookingInsightsView.swift
//  weWork
//
//  Created by Charlotte  on 17/04/2026.
//

import SwiftUI
import Charts

struct BookingInsightsView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @StateObject private var bookingManager = BookingManager()
    @State private var exportedURLs: [URL] = []
    @State private var showShareSheet = false
    @State private var isExporting = false
    
    @State private var selectedPeriod: TimePeriod = .last30Days
    
    enum TimePeriod: String, CaseIterable {
        case last7Days = "Last 7 Days"
        case last30Days = "Last 30 Days"
        case last90Days = "Last 90 Days"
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
                    
                    // Booking Overview Card
                    bookingOverviewCard
                        .padding(.horizontal, 24)
                    
                    // Peak Times Chart Card
                    peakTimesCard
                        .padding(.horizontal, 24)
                    
                    // Party Size Distribution Card
                    partySizeCard
                        .padding(.horizontal, 24)
                }
            }
        }
        .onAppear {
            fetchBookingData()
            
            // Debug logging to test that it gets seeder data from firebase correctly
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                print("=== BOOKING DEBUG ===")
                print("Total bookings fetched: \(bookingManager.bookings.count)")
                print("Loading: \(bookingManager.isLoading)")
                print("Error: \(bookingManager.errorMessage ?? "None")")
                
                if let first = bookingManager.bookings.first {
                    print("Sample booking: \(first.numberOfPeople) people, £\(first.totalBill)")
                }
                print("====================")
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isExporting = true
                    Task {
                        do {
                            let urls = try await bookingManager.exportAllDatasetsForML()
                            await MainActor.run {
                                exportedURLs = urls
                                showShareSheet = true
                                isExporting = false
                            }
                        } catch {
                            print("Export failed: \(error)")
                            await MainActor.run {
                                isExporting = false
                            }
                        }
                    }
                } label: {
                    if isExporting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        VStack(spacing: 2) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export")
                                .font(.caption2)
                        }
                        .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareView(urls: exportedURLs)
        }
    }
    
    //  - Share Sheet Wrapper
    struct ShareView: UIViewControllerRepresentable {
        let urls: [URL]
        
        func makeUIViewController(context: Context) -> UIActivityViewController {
            let controller = UIActivityViewController(
                activityItems: urls,
                applicationActivities: nil
            )
            return controller
        }
        
        func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    }
    
    // - Booking Overview Card
    private var bookingOverviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("BOOKING INSIGHTS")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Menu {
                    ForEach(TimePeriod.allCases, id: \.self) { period in
                        Button(period.rawValue) {
                            selectedPeriod = period
                            fetchBookingData()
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
            
            // Stats Grid
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    statBox(title: "TOTAL BOOKINGS", value: "\(bookingManager.bookings.count)")
                    statBox(title: "AVG PARTY SIZE", value: String(format: "%.1f", bookingManager.getAveragePartySize()))
                }
                
                HStack(spacing: 12) {
                    statBox(title: "AVG SPEND/HEAD", value: String(format: "£%.2f", bookingManager.getAverageSpendPerHead()))
                    statBox(title: "TOTAL REVENUE", value: String(format: "£%.0f", bookingManager.getTotalRevenue()))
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
    
    // - Peak Times Chart Card
    private var peakTimesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("PEAK BOOKING TIMES")
                .font(.headline)
                .foregroundColor(.white)
            
            // Chart
            if #available(iOS 16.0, *) {
                bookingsByHourChart
                    .frame(height: 200)
            } else {
                Text("Charts require iOS 16+")
                    .foregroundColor(.white.opacity(0.6))
                    .frame(height: 200)
            }
            
            // Legend
            HStack(spacing: 8) {
                Circle()
                    .fill(Color(red: 90/255, green: 155/255, blue: 122/255))
                    .frame(width: 12, height: 12)
                Text("Number of Bookings")
                    .font(.caption)
                    .foregroundColor(.white)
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
    
    //- Party Size Distribution Card
    private var partySizeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TIME SLOT DISTRIBUTION")
                .font(.headline)
                .foregroundColor(.white)
            
            // Time slot breakdown
            let timeSlots = bookingManager.getBookingsByTimeSlot()
            
            VStack(spacing: 12) {
                timeSlotRow(label: "Breakfast", count: timeSlots["breakfast"] ?? 0, color: Color(red: 255/255, green: 206/255, blue: 84/255))
                timeSlotRow(label: "Lunch", count: timeSlots["lunch"] ?? 0, color: Color(red: 90/255, green: 155/255, blue: 122/255))
                timeSlotRow(label: "Dinner", count: timeSlots["dinner"] ?? 0, color: Color(red: 76/255, green: 111/255, blue: 145/255))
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
    
    //  - Helper Views
    
    private func statBox(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.black.opacity(0.2))
        .cornerRadius(12)
    }
    
    private func timeSlotRow(label: String, count: Int, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            Text(label)
                .foregroundColor(.white)
                .font(.subheadline)
            
            Spacer()
            
            Text("\(count) bookings")
                .foregroundColor(.white.opacity(0.8))
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
    
    //  - Charts
    
    @available(iOS 16.0, *)
    private var bookingsByHourChart: some View {
        let hourlyData = bookingManager.getBookingsByHour()
        let sortedHours = hourlyData.sorted(by: { $0.key < $1.key })
        
        return Chart {
            ForEach(sortedHours, id: \.key) { hour, count in
                BarMark(
                    x: .value("Hour", formatHour(hour)),
                    y: .value("Bookings", count)
                )
                .foregroundStyle(Color(red: 90/255, green: 155/255, blue: 122/255))
                .cornerRadius(8)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisValueLabel()
                    .foregroundStyle(.white.opacity(0.8))
                    .font(.caption2)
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
    
    //  - Helper Functions
    
    private func fetchBookingData() {
        let calendar = Calendar.current
        let endDate = Date()
        var startDate: Date
        
        switch selectedPeriod {
        case .last7Days:
            startDate = calendar.date(byAdding: .day, value: -7, to: endDate) ?? endDate
        case .last30Days:
            startDate = calendar.date(byAdding: .day, value: -30, to: endDate) ?? endDate
        case .last90Days:
            startDate = calendar.date(byAdding: .day, value: -90, to: endDate) ?? endDate
        }
        
        bookingManager.fetchBookings(startDate: startDate, endDate: endDate)
    }
    
    private func formatHour(_ hour: Int) -> String {
        if hour == 0 { return "12am" }
        if hour < 12 { return "\(hour)am" }
        if hour == 12 { return "12pm" }
        return "\(hour - 12)pm"
    }
}

#Preview {
    BookingInsightsView()
        .environmentObject(AuthenticationViewLogic())
}

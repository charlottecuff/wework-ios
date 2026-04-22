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
    @StateObject private var mlManager = MLPredictionManager()
    @State private var exportedURLs: [URL] = []
    @State private var showShareSheet = false
    @State private var isExporting = false
    @State private var weeklyPredictions: [(date: Date, hour: Int, demand: Int)] = []
    @State private var predictedRevenue: Double = 0
    @State private var staffingRecommendations: [(date: Date, hour: Int, staff: Int)] = []
    @State private var dailyPredictions: [(day: String, bookings: Int, revenue: Double)] = []

    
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
                    dailyPredictionsCard  // NEW
                        .padding(.horizontal, 24)
                          
                    mlPredictionsCard
                        .padding(.horizontal, 24)
                    
                    staffingRecommendationsCard
                        .padding(.horizontal, 24)
                }
            }
        }
        .onAppear {
            // TEMP TEST: Fetch all bookings without date filter
            Task {
                do {
                    let testBookings = try await bookingManager.fetchAllBookingsForExport()
                    print(" TEST: Found \(testBookings.count) total bookings in Firebase")
                    if let first = testBookings.first {
                        print("   First booking date: \(first.dateTime)")
                        print("   Last booking date: \(testBookings.last?.dateTime ?? Date())")
                    }
                } catch {
                    print("TEST ERROR: \(error)")
                }
            }
            
            fetchBookingData()
            
            // Load ML predictions
            Task {
                weeklyPredictions = mlManager.predictWeeklyDemand()
                predictedRevenue = mlManager.predictWeeklyRevenue()
                dailyPredictions = calculateDailyPredictions()
                // Calculate staffing needs
                staffingRecommendations = calculateStaffingNeeds()
            }
            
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
    // - ML Predictions Card
    private var mlPredictionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI PREDICTIONS")
                .font(.headline)
                .foregroundColor(.white)
            
            // Weekly demand prediction
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next 7 Days")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("\(weeklyPredictions.reduce(0) { $0 + $1.demand }) bookings")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Predicted Revenue")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("£\(String(format: "%.0f", predictedRevenue))")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 90/255, green: 155/255, blue: 122/255))
                }
            }
            .padding()
            .background(Color.black.opacity(0.2))
            .cornerRadius(12)
            
            // Peak prediction info
            if let peakPrediction = weeklyPredictions.max(by: { $0.demand < $1.demand }) {
                HStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundColor(Color(red: 255/255, green: 206/255, blue: 84/255))
                    
                    Text("Busiest predicted: \(formatDate(peakPrediction.date)) at \(formatHour(peakPrediction.hour))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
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
    private var dailyPredictionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("7-DAY FORECAST")
                .font(.headline)
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                ForEach(dailyPredictions, id: \.day) { day, bookings, revenue in
                    HStack {
                        Text(day)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(width: 60, alignment: .leading)
                        
                        // Bookings
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption)
                                .foregroundColor(Color(red: 90/255, green: 155/255, blue: 122/255))
                            Text("\(bookings)")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .frame(width: 50)
                        
                        Spacer()
                        
                        // Revenue
                        Text("£\(String(format: "%.0f", revenue))")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(Color(red: 255/255, green: 206/255, blue: 84/255))
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 12)
                    .background(Color.black.opacity(0.15))
                    .cornerRadius(8)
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
    
    // - Staffing Recommendations Card
    private var staffingRecommendationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("STAFFING RECOMMENDATIONS")
                .font(.headline)
                .foregroundColor(.white)
            
            if let peakStaffing = staffingRecommendations.max(by: { $0.staff < $1.staff }) {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Peak Staffing Need")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text("\(peakStaffing.staff) staff")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 255/255, green: 206/255, blue: 84/255))
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("When")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text("\(formatDate(peakStaffing.date))")
                                .font(.subheadline)
                                .foregroundColor(.white)
                            Text("\(formatHour(peakStaffing.hour))")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .padding()
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(12)
                    
                    // Average staffing
                    let avgStaff = Double(staffingRecommendations.reduce(0) { $0 + $1.staff }) / Double(staffingRecommendations.count)
                    
                    HStack {
                        Image(systemName: "person.3.fill")
                            .foregroundColor(Color(red: 90/255, green: 155/255, blue: 122/255))
                        
                        Text("Average: \(String(format: "%.0f", avgStaff)) staff per shift")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                    }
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

    // Helper to format date
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM"
        return formatter.string(from: date)
    }
    
    //  - Helper Views

    private func calculateStaffingNeeds() -> [(date: Date, hour: Int, staff: Int)] {
        var recommendations: [(Date, Int, Int)] = []
        let calendar = Calendar.current
        
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: Date()) else { continue }
            
            for hour in [12, 13, 18, 19, 20] { // Key hours
                let dayOfWeek = calendar.component(.weekday, from: date)
                let isWeekend = dayOfWeek == 1 || dayOfWeek == 7
                let timeSlot = hour < 15 ? "lunch" : "dinner"
                
                if let demand = mlManager.predictDemand(for: date, hour: hour),
                let partySize = mlManager.predictPartySize(dayOfWeek: dayOfWeek, hour: hour, isWeekend: isWeekend, timeSlot: timeSlot) {
                    
                    // 1 staff per 3 tables, estimate 1 table = party
                    let staffNeeded = max(2, Int(ceil(Double(demand) / 3.0)))
                    recommendations.append((date, hour, staffNeeded))
                }
            }
        }
        
        return recommendations
    }
    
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
    private func calculateDailyPredictions() -> [(day: String, bookings: Int, revenue: Double)] {
        var daily: [(String, Int, Double)] = []
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d"
        
            for dayOffset in 0..<7 {
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: Date()) else { continue }
                let dayString = formatter.string(from: date)
                
                var dayBookings = 0
                var dayRevenue = 0.0
                
                for hour in [12, 13, 18, 19, 20] {
                    let dayOfWeek = calendar.component(.weekday, from: date)
                    let isWeekend = dayOfWeek == 1 || dayOfWeek == 7
                    let timeSlot = hour < 15 ? "lunch" : "dinner"
                    
                    if let demand = mlManager.predictDemand(for: date, hour: hour) {
                        dayBookings += demand
                        
                        if let partySize = mlManager.predictPartySize(dayOfWeek: dayOfWeek, hour: hour, isWeekend: isWeekend, timeSlot: timeSlot),
                        let revenue = mlManager.predictRevenue(dayOfWeek: dayOfWeek, hour: hour, isWeekend: isWeekend, timeSlot: timeSlot, numberOfPeople: partySize) {
                            dayRevenue += revenue * Double(demand)
                        }
                    }
                }
            
                daily.append((dayString, dayBookings, dayRevenue))
            }   
        
        return daily
    }

    private func fetchBookingData() {
        let calendar = Calendar.current
        let today = Date()
        var startDate: Date
        var endDate: Date 
        
        switch selectedPeriod {
        case .last7Days:
            startDate = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        case .last30Days:
            startDate = calendar.date(byAdding: .day, value: -30, to: today) ?? today
        case .last90Days:
            startDate = calendar.date(byAdding: .day, value: -90, to: today) ?? today
        }
        endDate = calendar.date(byAdding: .day, value: 1, to: today) ?? today
   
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

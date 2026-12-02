//
//  BusinessView.swift
//  weWork
//
//  Created by Charlotte  on 22/03/2026.
//

import SwiftUI
import UIKit

struct BusinessView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    
    @StateObject private var teamManager = ManageTeam()
    @StateObject private var shiftManager = ShiftManager()
    @StateObject private var bookingManager = BookingManager()
    
    @State private var showTeam = false
    @State private var showRota = false  
    @State private var showSalesReport = false
    @State private var showBookingInsights = false

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
    }

    // Computed properties for real data
    private var staffCount: Int {
        teamManager.employees.count
    }
    private var totalHours: Int {
        let total = shiftManager.shifts.reduce(0.0) { sum, shift in
            sum + shift.scheduledHours
        }
        return Int(total)
    }
    private var bookingsCount: Int {
        bookingManager.bookings.count
    }

    var body: some View {
        ZStack {
            WeWorkAppBackground()
            VStack(spacing: 0) {
                // top bar
                WeWorkTopbar(showBackButton: false, notificationCount: 2)
                    .environmentObject(authViewLogic)
                Spacer()
                Image("WeWorkLogo")
                    .scaledToFit()
                    .frame(height: 80)
                    .padding(.top, 20)
            
                Spacer()
                
                // weekly overview card
                weeklyOverviewCard
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                
                Spacer()
                
                // action buttons card
                actionButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100)
            }
        }
        .onAppear {
            fetchWeeklyData()
        }
        .sheet(isPresented: $showTeam) {              
            NavigationStack {
                TeamView()
                    .environmentObject(authViewLogic)
            }
        }
        .sheet(isPresented: $showRota) {  
            NavigationStack {
                ManageRotaView()
                    .environmentObject(authViewLogic)
            }
        }
        .sheet(isPresented: $showSalesReport) {
            NavigationStack {
                SalesView()
                    .environmentObject(authViewLogic)
            }
        }
        .sheet(isPresented: $showBookingInsights) {
            NavigationStack {
                BookingInsightsView()
                    .environmentObject(authViewLogic)
            }
        }
    }
    
    // Fetch data for this week
    private func fetchWeeklyData() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Get week start (Monday) and end (Sunday)
        guard let weekStart = calendar.dateComponents([.calendar, .yearForWeekOfYear, .weekOfYear], from: today).date,
              let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else {
            return
        }
        
        // Fetch employees
        teamManager.fetchAllEmployees()
        
        // Fetch shifts for this week
        shiftManager.fetchAllShiftsForWeek(startDate: weekStart, endDate: weekEnd)
        
        // Fetch bookings for this week
        bookingManager.fetchBookings(startDate: weekStart, endDate: weekEnd)
    }

    // Action Buttons Card
    private var actionButtons: some View {
        VStack(spacing: 12) {
            WeWorkActionButton(title: "Team Members") { 
                showTeam = true
            }
            WeWorkActionButton(title: "Rotas") { 
                showRota = true  
            }
            WeWorkActionButton(title: "Sales Report") { 
                showSalesReport = true
            }
            WeWorkActionButton(title: "Booking Insights") { 
                showBookingInsights = true
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(red: 15/255, green: 47/255, blue: 75/255).opacity(0.3))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.7), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 5)
        .padding(.bottom, -10)
    }

    private var firstName: String {
        return authViewLogic.currentUserFirstName
    }
    
    private func miniStatBox(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(.white)
                .font(.caption)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.2))
        .cornerRadius(12)
    }

    private var weeklyOverviewCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("THIS WEEK")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))
            }
            
            // Updated with real data
            HStack(spacing: 12) {
                miniStatBox(icon: "person.2.fill", value: "\(staffCount)", label: "Staff")
                miniStatBox(icon: "calendar.badge.clock", value: "\(totalHours)", label: "Hours")
                miniStatBox(icon: "calendar.badge.checkmark", value: "\(bookingsCount)", label: "Bookings")
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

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
    @State private var showTeam = false
    @State private var showRota = false  
    @State private var showSalesReport = false
    @State private var showBookingInsights = false

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
    }

    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255), // darker blue top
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
            
            VStack(spacing: 0) {
                // top bar
                WeWorkTopbar(showBackButton: false, notificationCount: 2)
                    .environmentObject(authViewLogic)
                
                Spacer()
                
                // action buttons card
                actionButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100)
                
            }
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
                SalesReportView()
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
        .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 5)
        .padding(.bottom, -10)
    }

    private var firstName: String {
        return authViewLogic.currentUserFirstName
    }
}

#Preview {
    BusinessView()
        .environmentObject(AuthenticationViewLogic())
}

//
//  RotaView.swift
//  weWork
//
//  Created by Charlotte  on 24/02/2026.
//
import SwiftUI
import UIKit

struct RotaView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @StateObject private var shiftManager = ShiftManager()  
    @State private var weekOffset: Int = 0

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter
    }()
    
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()
   
    private var weekRangeLabel: String {
    guard let first = weekDays.first, let last = weekDays.last else { return "" }
    let ordFirst = ordinal(Calendar.current.component(.day, from: first))
    let ordLast  = ordinal(Calendar.current.component(.day, from: last))
    let monthFirst = Self.monthFormatter.string(from: first)
    let monthLast  = Self.monthFormatter.string(from: last)
    return "\(ordFirst) \(monthFirst) - \(ordLast) \(monthLast)"
}

    private var weekDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        // Monday = 1 offset
        let daysFromMonday = (weekday == 1 ? -6 : -(weekday - 2))
        let monday = calendar.date(byAdding: .day, value: daysFromMonday + (weekOffset * 7), to: today)!
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }


    // this is used to convert a day number into an ordinal string (e.g. 1 -> "1st", 2 -> "2nd", etc.)
    // makees it more user friendly when displaying the week range at the top of the rota view
    private func ordinal(_ n: Int) -> String {
    let lastDigit = n % 10
    let lastTwoDigits = n % 100
    
    // Handle special cases: 11th, 12th, 13th
    if lastTwoDigits >= 11 && lastTwoDigits <= 13 {
        return "\(n)th"
    }
    
    // Handle regular cases based on last digit
    switch lastDigit {
    case 1:
        return "\(n)st"
    case 2:
        return "\(n)nd"
    case 3:
        return "\(n)rd"
    default:
        return "\(n)th"
    }
}
    private var totalHours: Int {
        Int(shiftManager.shifts.reduce(0.0) { $0 + $1.scheduledHours })
    }

    var body: some View {
        ZStack {
           WeWorkAppBackground()

            VStack(spacing: 0) {
                WeWorkTopbar(showBackButton: false, notificationCount: 2)
                    .environmentObject(authViewLogic)
                WeWorkWeekNavigator(
                    weekRangeLabel: weekRangeLabel,
                    onPrevious: { weekOffset -= 1 },
                    onNext: { weekOffset += 1 }
                    )

                // Day rows
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(weekDays, id: \.self) { day in
                            WeWorkRotaDayRow(
                                date: day,
                                shift: shiftManager.shifts.first { 
                                    Calendar.current.isDate($0.date, inSameDayAs: day) 
                                },
                                isToday: Calendar.current.isDateInToday(day)
                            )
                        }
                        
                        Text("Total Hours: \(totalHours)hr")
                                   .font(.system(size: 15, weight: .semibold))
                                   .foregroundColor(.primary)
                                   .frame(maxWidth: .infinity)
                                   .frame(height: 48)
                                   .background(Color.white.opacity(0.85))
                                   .clipShape(Capsule())
                                   .padding(.horizontal, 60)
                           
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                }
            }
            
        }
         .onAppear {
                print("[RotaView] onAppear — employeeDocId: '\(authViewLogic.currentEmployeeDocId)'")
                guard !authViewLogic.currentEmployeeDocId.isEmpty else { return }
                shiftManager.fetchShiftsForEmployee(employeeId: authViewLogic.currentEmployeeDocId, weekOffset: weekOffset)
            }
            // listeners for week changes and user changes to refetch shifts:
            .onChange(of: weekOffset) { _, _ in
                print("[RotaView] weekOffset changed to: \(weekOffset)")
                guard !authViewLogic.currentUserId.isEmpty else { return }
                shiftManager.fetchShiftsForEmployee(
                    employeeId: authViewLogic.currentUserId,
                    weekOffset: weekOffset
                )
            }
            .onChange(of: authViewLogic.currentUserId) { _, newId in
                print("[RotaView] userId changed to: '\(newId)'")
                guard !newId.isEmpty else { return }
                shiftManager.fetchShiftsForEmployee(
                    employeeId: newId,
                    weekOffset: weekOffset
                )
            }
        
    }

}

#Preview {
    RotaView()
        .environmentObject(AuthenticationViewLogic())
}



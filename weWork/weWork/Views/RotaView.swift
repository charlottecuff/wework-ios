//
//  RotaView.swift
//  weWork
//
//  Created by Charlotte  on 24/02/2026.
//

import SwiftUI
import UIKit

struct ShiftEntry {
    let startTime: String?
    let endTime: String?

    var hasShift: Bool { startTime != nil && endTime != nil }

    var durationLabel: String {
        guard let start = startTime, let end = endTime else { return "" }
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm"
        guard let s = fmt.date(from: start), let e = fmt.date(from: end) else { return "" }
        let hours = Int(e.timeIntervalSince(s) / 3600)
        return "\(hours)hr Shift"
    }
}

struct RotaView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @State private var weekOffset: Int = 0

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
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

    private var weekRangeLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "d MMM"
        guard let first = weekDays.first, let last = weekDays.last else { return "" }
        let ordFirst = ordinal(Calendar.current.component(.day, from: first))
        let ordLast  = ordinal(Calendar.current.component(.day, from: last))
        let monthFirst = DateFormatter().apply { $0.dateFormat = "MMM" }.string(from: first)
        let monthLast  = DateFormatter().apply { $0.dateFormat = "MMM" }.string(from: last)
        return "\(ordFirst) \(monthFirst) - \(ordLast) \(monthLast)"
    }

    private func ordinal(_ n: Int) -> String {
        let s = ["th","st","nd","rd"]
        let v = n % 100
        return "\(n)\(s[(v - 20 >= 0 ? v % 10 : v) < 4 ? (v - 20 >= 0 ? v % 10 : v) : 0])"
    }

    private var totalHours: Int {
        weekDays.reduce(0) { sum, day in
            let key = keyFor(day)
            guard let shift = dummyShifts[key],
                  let s = timeToDate(shift.startTime ?? ""),
                  let e = timeToDate(shift.endTime ?? "") else { return sum }
            return sum + Int(e.timeIntervalSince(s) / 3600)
        }
    }

    private func keyFor(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }

    private func timeToDate(_ time: String) -> Date? {
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm"
        return fmt.date(from: time)
    }

    private var isToday: (Date) -> Bool = { date in
        Calendar.current.isDateInToday(date)
    }

    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255),
            Color(red: 44/255, green: 93/255, blue: 125/255)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
        private let dummyShifts: [String: ShiftEntry] = [
            "2026-02-23": ShiftEntry(startTime: "09:00", endTime: "17:00"),
            "2026-02-24": ShiftEntry(startTime: "10:00", endTime: "16:00"),
            "2026-02-25": ShiftEntry(startTime: nil, endTime: nil), // day off
            "2026-02-26": ShiftEntry(startTime: "08:00", endTime: "12:00"),
            "2026-02-27": ShiftEntry(startTime: "13:00", endTime: "18:00"),
            // weekend off
        ]

    
   
    var body: some View {
        ZStack {
            //background
            backgroundGradient.ignoresSafeArea()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .background(
                        Color(red: 44/255, green: 93/255, blue: 125/255)
                            .ignoresSafeArea(edges: .top)
                    )

                // Week navigator
                weekHeader
                    .padding(.vertical, 14)
                    .background(Color(red: 44/255, green: 93/255, blue: 125/255))

                // Day rows
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(weekDays, id: \.self) { day in
                            dayRow(day)
                        }

                        // Total hours
                        Button {} label: {
                            Text("Total Hours: \(totalHours)hr")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(Color.white.opacity(0.85))
                                .clipShape(Capsule())
                                .padding(.horizontal, 60)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                }
            }
            
        }
        
    }
    //  Top menuBar
    private var topBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                // date + greeting
                VStack(alignment: .leading, spacing: 4) {
                    Text(formattedDate)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.8))

                    Text("Good Morning, \(firstName)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }

                Spacer()

                // notification/menu button with badge
                ZStack(alignment: .topTrailing) {
                    Button {
                        // handle menu tap
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(10)
                    }

                    // notification badge
                    Text("5")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 18, height: 18)
                        .background(Color.red)
                        .clipShape(Circle())
                        .offset(x: 4, y: -4)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 40)
        .padding(.bottom, 20)
    }

     private var weekHeader: some View {
        HStack {
            Button { weekOffset -= 1 } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
            }
            Spacer()
            Text(weekRangeLabel)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Button { weekOffset += 1 } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Day Row
    private func dayRow(_ date: Date) -> some View {
        let calendar = Calendar.current
        let dayNum  = calendar.component(.day, from: date)
        let dayFmt  = DateFormatter(); dayFmt.dateFormat = "EEE"
        let monFmt  = DateFormatter(); monFmt.dateFormat = "MMM"
        let dayName = dayFmt.string(from: date)
        let monName = monFmt.string(from: date)
        let today   = calendar.isDateInToday(date)
        let shift   = dummyShifts[keyFor(date)]

        return HStack(spacing: 16) {
            // Date circle
            ZStack {
                Circle()
                    .fill(today
                          ? Color(red: 44/255, green: 175/255, blue: 170/255)
                          : Color(red: 44/255, green: 93/255, blue: 125/255))
                    .frame(width: 52, height: 52)
                VStack(spacing: 0) {
                    Text("\(dayNum)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Text("\(dayName) \(monName)")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                }
            }

            // Shift info
            if let shift = shift, shift.hasShift {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(shift.startTime!)
                            .font(.system(size: 22, weight: .light))
                            .foregroundColor(.white)
                        Text("-")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.6))
                        Text(shift.endTime!)
                            .font(.system(size: 22, weight: .light))
                            .foregroundColor(.white)
                    }
                    Text(shift.durationLabel)
                        .font(.system(size: 13))
                        .italic()
                        .foregroundColor(.white.opacity(0.6))
                }
            } else {
                Text("No Shift")
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(.white.opacity(0.5))
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(today ? 0.4 : 0.12), lineWidth: 1)
        )
        .cornerRadius(14)
    }

   
    private var firstName: String {
        return authViewLogic.currentUserFirstName
    }
}

extension DateFormatter {
    func apply(_ configure: (DateFormatter) -> Void) -> DateFormatter {
        configure(self)
        return self
    }
}

#Preview {
    RotaView()
        .environmentObject(AuthenticationViewLogic())
}

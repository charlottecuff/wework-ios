//
//  WeWorkRotaDayRow.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

struct WeWorkRotaDayRow: View {
    let date: Date
    let shift: Shift?
    let isToday: Bool
    
    private var dayNumber: Int {
        Calendar.current.component(.day, from: date)
    }
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: date)
    }
    
    var body: some View {
        HStack(spacing: 16) {
            WeWorkTodayCircle(
                dayNumber: dayNumber,
                dayName: dayName,
                monthName: monthName,
                isToday: isToday
            )
            
            WeWorkShiftInfo(shift: shift)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(isToday ? 0.4 : 0.12), lineWidth: 1)
        )
        .cornerRadius(14)
    }
}

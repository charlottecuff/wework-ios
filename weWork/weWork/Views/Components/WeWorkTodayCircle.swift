//
//  WeWorkTodayCircle.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

// this is used to help the user quickly see what there shift is for today by highlighting it in green
struct WeWorkTodayCircle: View {
    let dayNumber: Int
    let dayName: String
    let monthName: String
    let isToday: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isToday
                      ? Color(red: 44/255, green: 175/255, blue: 170/255)
                      : Color(red: 44/255, green: 93/255, blue: 125/255))
                .frame(width: 52, height: 52)
            VStack(spacing: 0) {
                Text("\(dayNumber)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("\(dayName) \(monthName)")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
            }
        }
    }
}

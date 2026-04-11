//
//  WeWorkShiftInfo.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

//Designed text bubble that shows info:

struct WeWorkShiftInfo: View {
    let shift: Shift?
    
    var body: some View {
        if let shift = shift {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(formatTime(shift.scheduledStartTime))
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(.white)
                    Text("-")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.6))
                    Text(formatTime(shift.scheduledEndTime))
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(.white)
                }
                Text("\(Int(shift.scheduledHours))hr Shift")
                    .font(.system(size: 13))
                    .italic()
                    .foregroundColor(.white.opacity(0.6))
            }
        } else {
            Text("No Shift")
                .font(.system(size: 20, weight: .light))
                .foregroundColor(.white.opacity(0.5))
        }
    }
    
    // this is used to format the time from the shift data into a more readable format for the user
    // it takes a Date object and returns a string in the format of "HH:mm"
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

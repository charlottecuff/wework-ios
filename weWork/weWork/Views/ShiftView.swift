//
//  ShiftView.swift
//  weWork
//
//  Created by Charlotte  on 21/03/2026.
//

import SwiftUI
import Combine
import AVFoundation
import CoreLocation

struct ShiftView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @StateObject private var shiftManager = ShiftManager()
    @StateObject private var locationManager = LocationManager() // geofence check before showing the clock-in QR
    @State private var timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    @State private var showScanner: Bool = false
    @State private var scannedCode: String?

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    private var todaysShift: Shift? {
        shiftManager.shifts.first { Calendar.current.isDateInToday($0.date) }
    }


    var body: some View {
        ZStack {
            
            WeWorkAppBackground()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                WeWorkTopbar(showBackButton: true, notificationCount: 0)
                    .environmentObject(authViewLogic)
                Spacer()
                ScrollView {
                    VStack(spacing: 20) {
                        if let shift = todaysShift {
                            shiftCard(shift: shift)

                            if shift.canClockIn {
                                qrSection(shift: shift)
                            } else if shift.status == .inProgress {
                                clockOutSection(shift: shift)
                            } else if shift.status == .completed {
                                completedSection(shift: shift)
                            } else {
                                countdownSection(shift: shift)
                            }
                        } else {
                            noShiftView
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            locationManager.requestPermission()
            locationManager.startMonitoring()
            guard !authViewLogic.currentEmployeeDocId.isEmpty else { return }
            shiftManager.fetchShiftsForEmployee(employeeId: authViewLogic.currentEmployeeDocId)
        }
        .onChange(of: authViewLogic.currentEmployeeDocId) { _, newId in
            guard !newId.isEmpty else { return }
            shiftManager.fetchShiftsForEmployee(employeeId: newId)
        }
        .onReceive(timer) { _ in
            // Refresh every 30s so canClockIn window updates
            shiftManager.objectWillChange.send()
        }
        .onDisappear {
            shiftManager.stopListening()
            locationManager.stopMonitoring()
        }
    }

    //  Shift Card
    private func shiftCard(shift: Shift) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TODAY'S SHIFT")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
            HStack(spacing: 8) {
                Text(formatTime(shift.scheduledStartTime))
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.white)
                Text("–")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.5))
                Text(formatTime(shift.scheduledEndTime))
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.white)
            }
            HStack {
                Text(shift.locationId ?? "Staff")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text("\(Int(shift.scheduledHours))hr shift")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    //  QR Code Section
    private func qrSection(shift: Shift) -> some View {
        VStack(spacing: 16) {
            Text("Scan to Clock In")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)

            // Only show the QR code when the employee is physically within the work geofence
            if locationManager.authorizationStatus == .denied || locationManager.authorizationStatus == .restricted {
                locationMessage(icon: "location.slash",
                                text: "Location access is required to clock in. Enable it in Settings.")
            } else if !locationManager.isAtWorkLocation {
                locationMessage(icon: "location.circle",
                                text: "You need to be at your work location to clock in")
            } else {
                if let qrImage = shiftManager.generateQRCode(for: shift) {
                    Image(uiImage: qrImage)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(16)
                }

                Text("QR code available 5 minutes before your shift")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    //  Location Message - shown instead of the QR code when outside the geofence
    private func locationMessage(icon: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundColor(.white.opacity(0.5))
            Text(text)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }

    //  Clock Out Section
    private func clockOutSection(shift: Shift) -> some View {
        VStack(spacing: 12) {
            Text("You're clocked in")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
            if let clockIn = shift.clockInTime {
                Text("Since \(formatTime(clockIn))")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
            }
            Button {
                shiftManager.clockOut(shiftId: shift.id)
            } label: {
                Text("Clock Out")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(red: 255/255, green: 59/255, blue: 48/255))
                    .cornerRadius(12)
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    //  Completed Section
    private func completedSection(shift: Shift) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(Color(red: 52/255, green: 199/255, blue: 89/255))
            Text("Shift Complete")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
            if let actual = shift.actualHours {
                Text("You worked \(String(format: "%.1f", actual)) hours")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    // Countdown Section
    private func countdownSection(shift: Shift) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "clock")
                .font(.system(size: 36))
                .foregroundColor(.white.opacity(0.5))
            Text("Your shift hasn't started yet")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
            Text("QR code will appear 5 minutes before \(formatTime(shift.scheduledStartTime))")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(Color.white.opacity(0.08))
        .cornerRadius(16)
    }

    // No Shift
    private var noShiftView: some View {
        VStack(spacing: 12) {
            Image(systemName: "moon.zzz")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.3))
            Text("No shift today")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(40)
    }

}

#Preview {
    ShiftView()
        .environmentObject(AuthenticationViewLogic())
}

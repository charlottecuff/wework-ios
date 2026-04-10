//
//  ManageRotaView.swift
//  weWork
//
//  Created by Charlotte  on 08/04/2026.
//
import SwiftUI

struct AddShiftSelection: Identifiable {
    let id = UUID()
    let employee: Employee
    let date: Date
}

struct ManageRotaView: View {
    @StateObject private var shiftManager = ShiftManager()
    @StateObject private var teamManager = ManageTeam()
    @State private var weekOffset: Int = 0
    @State private var addShiftSelection: AddShiftSelection?
    
    // Week calculation
    private var weekDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday == 1 ? -6 : -(weekday - 2))
        let monday = calendar.date(byAdding: .day, value: daysFromMonday + (weekOffset * 7), to: today)!
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }
    
    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255),
            Color(red: 44/255, green: 93/255, blue: 125/255)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        ZStack {
            backgroundGradient.ignoresSafeArea()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar
                weekNavigator
                
                // Grid container
                ScrollView([.horizontal, .vertical]) {
                    VStack(spacing: 0) {
                        // Header row with days
                        HStack(spacing: 0) {
                            // Empty corner cell
                            Text("STAFF")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                                .frame(width: 140, height: 60)
                                .background(Color(red: 60/255, green: 80/255, blue: 100/255))
                            
                            // Day headers
                            ForEach(weekDays, id: \.self) { day in
                                dayHeaderCell(for: day)
                            }
                        }
                        
                        // Employee rows
                        ForEach(teamManager.employees) { employee in
                            employeeRow(employee: employee)
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
        .onAppear {
            teamManager.fetchAllEmployees()
            loadShiftsForWeek()
        }
        .onChange(of: weekOffset) { _ in
            loadShiftsForWeek()
        }
        .sheet(item: $addShiftSelection) { selection in
            AddShiftSheet(
                employee: selection.employee,
                date: selection.date,
                shiftManager: shiftManager
            )
        }
    }
    
    //  Top Bar
    private var topBar: some View {
        HStack {
            Text("STAFF")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            Button {
                // Menu action
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 50)
        .padding(.bottom, 16)
        .background(Color(red: 44/255, green: 93/255, blue: 125/255))
    }
    
    // Week Navigator
    private var weekNavigator: some View {
        HStack {
            Button {
                weekOffset -= 1
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Text(weekRangeText)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            Button {
                weekOffset += 1
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(red: 44/255, green: 93/255, blue: 125/255))
    }
    
    private var weekRangeText: String {
        guard let first = weekDays.first, let last = weekDays.last else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
    }
    
    //  Day Header Cell
    private func dayHeaderCell(for date: Date) -> some View {
        VStack(spacing: 2) {
            Text(dayNumber(from: date))
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(dayName(from: date))
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(width: 180, height: 60)
        .background(
            Calendar.current.isDateInToday(date)
                ? Color(red: 50/255, green: 100/255, blue: 115/255)
                : Color(red: 50/255, green: 85/255, blue: 105/255)
        )
    }
    
    // Employee Row
    private func employeeRow(employee: Employee) -> some View {
        HStack(spacing: 0) {
            // Employee name cell
            VStack(spacing: 2) {
                Text(employee.firstname.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                Text(employee.surname.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 140, height: 120)
            .background(Color(red: 70/255, green: 90/255, blue: 110/255))
            .cornerRadius(8)
            .padding(2)
            
            // Shift cells for each day
            ForEach(weekDays, id: \.self) { day in
                shiftGridCell(employee: employee, date: day)
            }
        }
    }
    
    //  Shift Grid Cell
    private func shiftGridCell(employee: Employee, date: Date) -> some View {
        let shiftsForDay = getShifts(for: employee.id, on: date)
        
        return ZStack {
            // Background
            Color(red: 40/255, green: 75/255, blue: 95/255)
                .opacity(0.3)
            
            if shiftsForDay.isEmpty {
                // Empty - show + button
                Button {
                    addShiftSelection = AddShiftSelection(employee: employee, date: date)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .thin))
                        .foregroundColor(.white.opacity(0.25))
                }
            } else {
                // Show shift cards stacked
                VStack(spacing: 4) {
                    ForEach(shiftsForDay) { shift in
                        CompactShiftCard(shift: shift)
                            .contextMenu {
                                Button(role: .destructive) {
                                    shiftManager.deleteShift(shiftId: shift.id)
                                } label: {
                                    Label("Delete Shift", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(6)
            }
        }
        .frame(width: 180, height: 120)
        .border(Color.white.opacity(0.1), width: 0.5)
    }
    
    //  Helper Functions
    private func dayNumber(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private func dayName(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        let name = formatter.string(from: date)
        return "\(name.prefix(3))".uppercased()
    }
    
    private func getShifts(for employeeId: String, on date: Date) -> [Shift] {
        shiftManager.shifts.filter { shift in
            shift.employeeId == employeeId &&
            Calendar.current.isDate(shift.date, inSameDayAs: date)
        }
    }
    
    private func loadShiftsForWeek() {
        guard let monday = weekDays.first,
              let sunday = weekDays.last else { return }
        
        // Add one day to sunday to include it in the range
        let calendar = Calendar.current
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: sunday) else { return }
        
        // Fetch shifts with real-time listener
        shiftManager.fetchAllShiftsForWeek(startDate: monday, endDate: nextDay)
    }
}

// Compact Shift Card for Grid
struct CompactShiftCard: View {
    let shift: Shift
    
    private var timeRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let start = formatter.string(from: shift.scheduledStartTime)
        let end = formatter.string(from: shift.scheduledEndTime)
        return "\(start) - \(end)"
    }
    
    private var role: String {
        shift.locationId ?? "Bar Staff"
    }
    
    private var statusColor: Color {
        switch shift.status {
        case .scheduled: return Color(red: 255/255, green: 193/255, blue: 7/255) // Yellow/Gold
        case .inProgress: return Color(red: 52/255, green: 199/255, blue: 89/255) // Green
        case .completed: return Color(red: 52/255, green: 199/255, blue: 89/255)
        case .cancelled: return Color(red: 255/255, green: 59/255, blue: 48/255) // Red
        case .noShow: return Color(red: 255/255, green: 149/255, blue: 0/255) // Orange
        }
    }
    
    private var cardColor: Color {
        switch shift.status {
        case .scheduled:
            return Color(red: 60/255, green: 115/255, blue: 130/255)
        case .inProgress, .completed:
            return Color(red: 55/255, green: 110/255, blue: 110/255)
        case .cancelled:
            return Color(red: 110/255, green: 60/255, blue: 75/255)
        case .noShow:
            return Color(red: 115/255, green: 85/255, blue: 70/255)
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(timeRange)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(role)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.7))
                    .italic()
            }
            
            Spacer()
            
            // Status dot
            Circle()
                .fill(statusColor)
                .frame(width: 14, height: 14)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(cardColor)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.black.opacity(0.3), lineWidth: 1)
        )
    }
}

// Add Shift Sheet
struct AddShiftSheet: View {
    @Environment(\.dismiss) var dismiss
    let employee: Employee?
    let date: Date?
    @ObservedObject var shiftManager: ShiftManager
    
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var role = "Bar Staff"
    @State private var showError = false
    
    let roles = ["Bar Staff", "Floor Staff", "FOH", "Chef", "Manager"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Employee") {
                    if let emp = employee {
                        Text("\(emp.firstname) \(emp.surname)")
                            .font(.headline)
                    }
                }
                
                Section("Date") {
                    if let date = date {
                        Text(date, style: .date)
                    }
                }
                
                Section("Shift Times") {
                    DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
                }
                
                Section("Role") {
                    Picker("Role", selection: $role) {
                        ForEach(roles, id: \.self) { role in
                            Text(role).tag(role)
                        }
                    }
                }
                
                Button("Create Shift") {
                    createShift()
                }
                .frame(maxWidth: .infinity)
                .foregroundColor(.blue)
            }
            .navigationTitle("Add Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showError, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(shiftManager.errorMessage ?? "Unknown error")
            })
            .onChange(of: shiftManager.errorMessage) { msg in
                if msg != nil { showError = true }
            }
        }
    }
    
    private func createShift() {
        print("[AddShiftSheet] createShift() called")
        guard let employee = employee, let date = date else {
            print("[AddShiftSheet] Guard failed — employee: \(employee == nil ? "nil" : "ok"), date: \(date == nil ? "nil" : "ok")")
            return
        }
        
        let calendar = Calendar.current
        let startDateTime = calendar.date(
            bySettingHour: calendar.component(.hour, from: startTime),
            minute: calendar.component(.minute, from: startTime),
            second: 0,
            of: date
        )!
        
        let endDateTime = calendar.date(
            bySettingHour: calendar.component(.hour, from: endTime),
            minute: calendar.component(.minute, from: endTime),
            second: 0,
            of: date
        )!
        
        print("[AddShiftSheet] Calling shiftManager.createShift for \(employee.firstname) on \(date)")
        shiftManager.createShift(
            employeeId: employee.id,
            employeeName: "\(employee.firstname) \(employee.surname)",
            date: date,
            startTime: startDateTime,
            endTime: endDateTime,
            role: role
        )
        
        // Dismiss after a short delay — errors will surface via the alert
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if self.shiftManager.errorMessage == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    ManageRotaView()
}

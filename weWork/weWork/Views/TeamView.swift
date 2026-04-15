//
//  TeamView.swift
//  weWork
//
//  Created by Charlotte  on 21/03/2026.
//
import SwiftUI
import UIKit

struct TeamView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSubTab = 0
    @State private var searchText = ""
    @State private var NI = ""
    @State private var firstname = ""
    @State private var surname = ""
    @State private var address = ""
    @State private var email = ""
    @State private var role = ""
    @State private var postcode = ""
    @State private var emergencyContactName = ""
    @State private var emergencyContactNumber = ""
    @State private var phoneNumber = ""
    @State private var bankAccountNumber = ""
    @State private var bankSortCode = ""
    @State private var datreOfBirth = Date()
    @State private var startDate = Date()
    @State private var taxCode = ""
    @State private var passportNumber = ""
    @State private var rightToWork: Bool = false
    @State private var hourlyRate = ""
    @State private var hoursPerWeek = ""
    @State private var employeeNumber = ""
    @State private var jobTitle = ""
    @StateObject private var manageTeam = ManageTeam()
    @State private var isSearching: Bool = false
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
    }
    private var filteredEmployees: [Employee] {
        guard !searchText.isEmpty else { return manageTeam.employees }
        return manageTeam.employees.filter { employee in
            employee.firstname.lowercased().contains(searchText.lowercased()) ||
            employee.surname.lowercased().contains(searchText.lowercased()) ||
            employee.jobTitle.lowercased().contains(searchText.lowercased()) ||
            employee.employeeNumber.lowercased().contains(searchText.lowercased())
        }
    }
    
    
    //Main Body 
    var body: some View {
        ZStack {
            WeWorkAppBackground()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                subTabBar
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                Group {
                    switch selectedSubTab {
                    case 0: teamContent
                    case 1: hireContent
                    default: teamContent
                    }
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true) // hide default nav bar
        .alert("Error", isPresented: $manageTeam.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(manageTeam.errorMessage)
        }
    }
    
    
    
    // Tab Bar
    private var subTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(["Team", "Hire"].enumerated()), id: \.offset) { index, title in
                Button {
                    selectedSubTab = index
                } label: {
                    Text(title)
                        .font(.system(size: 14, weight: selectedSubTab == index ? .semibold : .regular))
                        .foregroundColor(selectedSubTab == index ? Color(red: 44/255, green: 175/255, blue: 170/255) : Color.white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedSubTab == index
                            ? Color.white
                            : Color.clear
                        )
                        .clipShape(Capsule())
                        .padding(.horizontal, selectedSubTab == index ? 8 : 0)
                    
                }
            }
            
            // search button
            Button {
                isSearching.toggle()
                    if !isSearching {
                        searchText = ""  
                    }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color(red: 4/255, green: 55/255, blue: 93/255).opacity(0.95))
                .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
        )
    }
    
    //   Tab Content
    private var teamContent: some View {
        List {
            if isSearching {
                Section {
                    TextField("Search employees...", text: $searchText)
                        .textFieldStyle(.plain)
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(8)
                }
                .listRowBackground(Color.clear)
            }
            
            Section {
                Text("Company ID: \(authViewLogic.currentCompanyId)")
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption)
                Text("Employee count: \(filteredEmployees.count)")
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption)
            }
            .listRowBackground(Color.clear)
            
            ForEach(filteredEmployees) { employee in
                WeWorkTeamMemberRow(employee: employee)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            manageTeam.fireEmployee(employeeId: employee.id, companyId: authViewLogic.currentCompanyId) { success in
                                if success {
                                    print("Employee \(employee.firstname) \(employee.surname) terminated")
                                }
                            }
                        } label: {
                            Label("Terminate", systemImage: "person.fill.xmark")
                        }
                    }
                }
            }
            .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .onAppear {
            manageTeam.fetchAllEmployees(companyId: authViewLogic.currentCompanyId)
        }
        
        
    }
    
    private var hireContent: some View {
        ScrollView {
            // Personal Information
            hireSection(title: "Personal Information") {
                WeWorkTextField(label: "First Name", placeholder: "Enter first name", text: $firstname)
                WeWorkTextField(label: "Surname", placeholder: "Enter surname", text: $surname)
                WeWorkTextField(label: "Email", placeholder: "Enter email", text: $email, isEmail: true)
                WeWorkTextField(label: "National Insurance Number", placeholder: "AB 12 34 56 C", text: $NI)
                WeWorkTextField(label: "Passport Number", placeholder: "Enter passport number", text: $passportNumber)
                hireDatePicker(label: "Date of Birth", selection: $datreOfBirth)
                hireToggle(label: "Right to Work Verified", value: $rightToWork)
            }
            
            hireSection(title: "Contact Details") {
                WeWorkTextField(label: "Address", placeholder: "Enter address", text: $address)
                WeWorkTextField(label: "Postcode", placeholder: "Enter postcode", text: $postcode)
                WeWorkTextField(label: "Emergency Contact Name", placeholder: "Enter name", text: $emergencyContactName)
                WeWorkTextField(label: "Emergency Contact Number", placeholder: "Enter number", text: $emergencyContactNumber, isNumber: true)
            }
            
            // Employment Details
            hireSection(title: "Employment Details") {
                WeWorkTextField(label: "Employee Number", placeholder: "Enter employee number", text: $employeeNumber)
                WeWorkTextField(label: "Job Title", placeholder: "Enter job title", text: $jobTitle)
                hireDatePicker(label: "Start Date", selection: $startDate)
                WeWorkTextField(label: "Hourly Rate (£)", placeholder: "0.00", text: $hourlyRate, isNumber: true)
                WeWorkTextField(label: "Hours Per Week", placeholder: "0", text: $hoursPerWeek, isNumber: true)
                WeWorkTextField(label: "Tax Code", placeholder: "Enter tax code", text: $taxCode)
            }
            
            // Bank Details
            hireSection(title: "Bank Details") {
                WeWorkSecureField(label: "Bank Account Number", placeholder: "Enter account number", text: $bankAccountNumber)
                WeWorkSecureField(label: "Sort Code", placeholder: "00-00-00", text: $bankSortCode)
            }
            
            Button {
                manageTeam.hireEmployee(
                    employeeNumber:   employeeNumber,
                    companyId: authViewLogic.currentCompanyId,
                    firstname:        firstname,
                    surname:          surname,
                    dateOfBirth:      datreOfBirth,
                    jobTitle:         jobTitle,
                    role:             role,
                    email:            email,
                    phoneNumber:      phoneNumber,
                    address:          address,
                    postcode:         postcode,
                    emergencyContact: "\(emergencyContactName) - \(emergencyContactNumber)",
                    startDate:        startDate,
                    hourlyRate:       hourlyRate,
                    hoursPerWeek:     hoursPerWeek,
                    taxCode:          taxCode,
                    passportNumber:   passportNumber,
                    NI:               NI,
                    bankAccountNumber: bankAccountNumber,
                    bankSortCode:     bankSortCode,
                    rightToWork:      rightToWork
                ) { success in
                    if success {
                        // clear the form
                        firstname = ""; employeeNumber = ""; jobTitle = ""
                        phoneNumber = ""; address = ""; postcode = ""
                        emergencyContactName = ""; emergencyContactNumber = ""
                        hourlyRate = ""; hoursPerWeek = ""; taxCode = ""
                        passportNumber = ""; NI = ""; bankAccountNumber = ""; bankSortCode = ""
                        rightToWork = false
                        startDate = Date(); datreOfBirth = Date()
                        selectedSubTab = 0  // go back to Team tab
                    }
                }
            } label: {
                Text("Add Employee")
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color(red: 44/255, green: 175/255, blue: 170/255))
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                    .cornerRadius(10)
            }
            .padding(.top, 8)
        }
        .padding(24)
        .padding(.bottom, 40)
        
    }
    
    private func hireSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .textCase(.uppercase)
            content()
        }
        .padding(16)
        .background(Color(red: 4/255, green: 55/255, blue: 93/255).opacity(0.70))
        .cornerRadius(12)
    }
    
    private func hireDatePicker(label: String, selection: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .foregroundColor(.white)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
            DatePicker("", selection: selection, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(6)
                .colorScheme(.light)
        }
        .frame(maxWidth: .infinity)
    }
    private func hireToggle(label: String, value: Binding<Bool>) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.white)
                .font(.subheadline)
            Spacer()
            Toggle("", isOn: value)
                .labelsHidden()
                .tint(Color(red: 44/255, green: 175/255, blue: 170/255))
        }
    }
    
}


#Preview {
    NavigationStack {
        TeamView()
            .environmentObject(AuthenticationViewLogic())
    }
}

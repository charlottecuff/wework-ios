//
//  WeWorkTeamMemberRow.swift
//  weWork
//
//  Created by Charlotte on 12/04/2026.
//

import SwiftUI

// this is used to view all employees in the teamView page
struct WeWorkTeamMemberRow: View {
    let employee: Employee
    
    private var initials: String {
        String(employee.firstname.prefix(1)) + String(employee.surname.prefix(1))
    }
    
    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(Color(red: 44/255, green: 93/255, blue: 125/255))
                .frame(width: 44, height: 44)
                .overlay(
                    Text(initials)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(employee.firstname) \(employee.surname)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(employee.jobTitle)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            Text(employee.employeeNumber)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(red: 4/255, green: 55/255, blue: 93/255).opacity(0.80))
        .cornerRadius(12)
     
    }
    
}

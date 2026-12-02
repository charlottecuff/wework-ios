//
//  PayslipView.swift
//  weWork
//
//  Created by Charlotte  on 27/04/2026.
//

import Foundation
import SwiftUI

struct PayslipView: View {
    let payslip: Payslip
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Company Header
                VStack(spacing: 4) {
                    Text(payslip.companyName)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(payslip.companyAddress)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("PAYSLIP")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .cornerRadius(8)
                        .padding(.top, 8)
                }
                
                // Employee Details
                VStack(alignment: .leading, spacing: 12) {
                    Text("EMPLOYEE DETAILS")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    infoRow(label: "Name", value: "\(payslip.firstName) \(payslip.lastName)")
                    infoRow(label: "Tax Code", value: payslip.taxcode)
                    infoRow(label: "Pay Period", value: "\(payslip.payPeriodStart.formatted(date: .abbreviated, time: .omitted)) - \(payslip.payPeriodEnd.formatted(date: .abbreviated, time: .omitted))")
                    infoRow(label: "Pay Date", value: payslip.payDate.formatted(date: .long, time: .omitted))
                    infoRow(label: "Hours Worked", value: String(format: "%.1f", payslip.hoursWorked))
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                // Earnings
                VStack(alignment: .leading, spacing: 12) {
                    Text("EARNINGS")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    amountRow(label: "Basic Salary", amount: payslip.basicSalary)
                    if payslip.serviceCharge > 0 {
                        amountRow(label: "Service Charge", amount: payslip.serviceCharge)
                    }
                    
                    Divider()
                    amountRow(label: "Gross Pay", amount: payslip.grossPay, isBold: true, color: .green)
                }
                .padding()
                .background(Color.green.opacity(0.05))
                .cornerRadius(12)
                
                // Deductions
                VStack(alignment: .leading, spacing: 12) {
                    Text("DEDUCTIONS")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    amountRow(label: "Tax", amount: payslip.taxDeduction)
                    amountRow(label: "National Insurance", amount: payslip.NI)
                    amountRow(label: "Pension", amount: payslip.pensionContribution)
                    if payslip.studentLoan > 0 {
                        amountRow(label: "Student Loan", amount: payslip.studentLoan)
                    }
                    
                    Divider()
                    amountRow(label: "Total Deductions", amount: payslip.totalDeductions, isBold: true, color: .red)
                }
                .padding()
                .background(Color.red.opacity(0.05))
                .cornerRadius(12)
               
            }
            .padding()
        }
        .navigationTitle("Payslip")
    }
    
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
    
    private func amountRow(label: String, amount: Double, isBold: Bool = false, color: Color = .primary) -> some View {
        HStack {
            Text(label)
                .fontWeight(isBold ? .semibold : .regular)
            Spacer()
            Text("£\(String(format: "%.2f", amount))")
                .fontWeight(isBold ? .bold : .regular)
                .foregroundColor(color)
        }
    }
}

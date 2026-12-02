//
//  PayslipPDFGenerator.swift
//  weWork
//
//  Created by Charlotte  on 27/04/2026.
//

import Foundation
import Combine
import UIKit
import PDFKit

class PayslipPDFGenerator {
    static func generatePDF(for payslip: Payslip) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "weWork",
            kCGPDFContextTitle: "Payslip - \(payslip.firstName) \(payslip.lastName)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4 size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            var yPosition: CGFloat = 50
            
            // Company Header
            drawText(payslip.companyName, at: CGPoint(x: 50, y: yPosition), fontSize: 24, bold: true)
            yPosition += 30
            drawText(payslip.companyAddress, at: CGPoint(x: 50, y: yPosition), fontSize: 12)
            yPosition += 40
            
            drawText("PAYSLIP", at: CGPoint(x: 50, y: yPosition), fontSize: 20, bold: true)
            yPosition += 40
            
            // Employee Details
            drawText("Employee: \(payslip.firstName) \(payslip.lastName)", at: CGPoint(x: 50, y: yPosition), fontSize: 14)
            yPosition += 20
            drawText("Tax Code: \(payslip.taxcode)", at: CGPoint(x: 50, y: yPosition), fontSize: 14)
            yPosition += 20
            drawText("Pay Period: \(payslip.payPeriodStart.formatted(date: .abbreviated, time: .omitted)) - \(payslip.payPeriodEnd.formatted(date: .abbreviated, time: .omitted))", at: CGPoint(x: 50, y: yPosition), fontSize: 14)
            yPosition += 20
            drawText("Hours Worked: \(String(format: "%.1f", payslip.hoursWorked))", at: CGPoint(x: 50, y: yPosition), fontSize: 14)
            yPosition += 40
            
            // Earnings
            drawText("EARNINGS", at: CGPoint(x: 50, y: yPosition), fontSize: 16, bold: true)
            yPosition += 25
            drawAmountLine("Basic Salary", amount: payslip.basicSalary, y: yPosition)
            yPosition += 20
            if payslip.serviceCharge > 0 {
                drawAmountLine("Service Charge", amount: payslip.serviceCharge, y: yPosition)
                yPosition += 20
            }
            drawLine(from: CGPoint(x: 50, y: yPosition), to: CGPoint(x: 545, y: yPosition))
            yPosition += 5
            drawAmountLine("Gross Pay", amount: payslip.grossPay, y: yPosition, bold: true)
            yPosition += 40
            
            // Deductions
            drawText("DEDUCTIONS", at: CGPoint(x: 50, y: yPosition), fontSize: 16, bold: true)
            yPosition += 25
            drawAmountLine("Tax", amount: payslip.taxDeduction, y: yPosition)
            yPosition += 20
            drawAmountLine("National Insurance", amount: payslip.NI, y: yPosition)
            yPosition += 20
            drawAmountLine("Pension", amount: payslip.pensionContribution, y: yPosition)
            yPosition += 20
            if payslip.studentLoan > 0 {
                drawAmountLine("Student Loan", amount: payslip.studentLoan, y: yPosition)
                yPosition += 20
            }
            drawLine(from: CGPoint(x: 50, y: yPosition), to: CGPoint(x: 545, y: yPosition))
            yPosition += 5
            drawAmountLine("Total Deductions", amount: payslip.totalDeductions, y: yPosition, bold: true)
            yPosition += 40
            
            
            
            // Payment date
            drawText("Payment Date: \(payslip.payDate.formatted(date: .long, time: .omitted))", at: CGPoint(x: 50, y: yPosition), fontSize: 12)
        }
        
        // Save to temporary directory
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Payslip_\(payslip.firstName)_\(payslip.lastName)_\(payslip.payDate.formatted(date: .abbreviated, time: .omitted)).pdf")
        
        do {
            try data.write(to: url)
            return url
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }
    
    private static func drawText(_ text: String, at point: CGPoint, fontSize: CGFloat, bold: Bool = false) {
        let font = bold ? UIFont.boldSystemFont(ofSize: fontSize) : UIFont.systemFont(ofSize: fontSize)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.black
        ]
        text.draw(at: point, withAttributes: attributes)
    }
    
    private static func drawAmountLine(_ label: String, amount: Double, y: CGFloat, bold: Bool = false) {
        drawText(label, at: CGPoint(x: 50, y: y), fontSize: 14, bold: bold)
        drawText("£\(String(format: "%.2f", amount))", at: CGPoint(x: 450, y: y), fontSize: 14, bold: bold)
    }
    
    private static func drawLine(from: CGPoint, to: CGPoint) {
        let path = UIBezierPath()
        path.move(to: from)
        path.addLine(to: to)
        UIColor.black.setStroke()
        path.lineWidth = 1
        path.stroke()
    }
}

//
//  WeWorkTopbar.swift
//  weWork
//
//  Created by Charlotte  on 23/03/2026.
//

import SwiftUI

struct WeWorkTopbar: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @Environment(\.dismiss) private var dismiss       
    @StateObject private var biometricAuth = BiometricAuthManager()
    @StateObject private var payslipManager = PayslipManager()
    
    @State private var showAuthError = false
    @State private var authErrorMessage = ""
    @State private var showShareSheet = false
    @State private var pdfURL: URL? = nil
    
    var showBackButton: Bool = true                    
    var notificationCount: Int = 0                    

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: Date())
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {

            // Back button 
            if showBackButton {
                Button { dismiss() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                        Text("Back")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Capsule().fill(Color.white.opacity(0.15)))
                }
                .padding(.trailing, 8)
            }

            // Date + greeting
            VStack(alignment: .leading, spacing: 2) {
                Text(formattedDate)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
                Text("Welcome back, \(authViewLogic.currentUserFirstName)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }

            Spacer()

            // Menu button:
            ZStack(alignment: .topTrailing) {
                Menu {
                    Button {
                        downloadPayslip()
                    } label: {
                         Label("Download Payslip", systemImage: "doc.text.fill")
                    }
                    Button(role: .destructive) {
                        authViewLogic.signOut()
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(10)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 40)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 4/255, green: 55/255, blue: 93/255),
                    Color(red: 44/255, green: 93/255, blue: 125/255)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .alert("Authentication Failed", isPresented: $showAuthError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(authErrorMessage)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = pdfURL {
                ShareSheet(url: url)
            }
        }
    }
    
    private func downloadPayslip() {
        Task {
            do {
                let authenticated = try await biometricAuth.authenticate()
                if authenticated {
                    // User authenticated successfully - proceed with download
                    print(" Biometric authentication successful")
                
                    await performPayslipDownload()
                } else {
                    authErrorMessage = "Authentication was cancelled"
                    showAuthError = true
                }
            } catch {
                authErrorMessage = "Biometric authentication failed. Please try again."
                showAuthError = true
                print(" Biometric auth error: \(error.localizedDescription)")
            }
        }
    }
    
    private func performPayslipDownload() async {
        // Get current user's employee ID from authViewLogic
        let employeeId = authViewLogic.currentEmployeeDocId
            guard !employeeId.isEmpty else {
                authErrorMessage = "Could not find employee ID"
                showAuthError = true
            return
        }
        
        // Fetch most recent payslip
        guard let payslip = await payslipManager.getMostRecentPayslip(employeeId: employeeId) else {
            authErrorMessage = "No payslips found"
            showAuthError = true
            return
        }
        
        // Generate PDF
        guard let url = PayslipPDFGenerator.generatePDF(for: payslip) else {
            authErrorMessage = "Failed to generate PDF"
            showAuthError = true
            return
        }
        
        // Show share sheet
        await MainActor.run {
            pdfURL = url
            showShareSheet = true
        }
    }
}

// Share Sheet for exporting PDF
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

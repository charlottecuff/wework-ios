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
    
    var showBackButton: Bool = true                    
    var notificationCount: Int = 0                    

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: Date())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                
                if showBackButton {
                    Button {
                        dismiss()
                    } label: {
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
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.15))
                        )
                    }
                }

                Spacer()

                // notification/menu button
                ZStack(alignment: .topTrailing) {
                    Menu {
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

                    if notificationCount > 0 {
                        Text("\(notificationCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 4, y: -4)
                    }
                }
            }

            // date + greeting
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))

                Text("Welcome back, \(authViewLogic.currentUserFirstName)")  
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.top, 40)
        .padding(.bottom, 20)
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
    }
}

#Preview {
    WeWorkTopbar(showBackButton: true, notificationCount: 5)
        .environmentObject(AuthenticationViewLogic())   
}

//
//  LogoutView.swift
//  weWork
//
//  Created by Charlotte  on 24/02/2026.
//

import SwiftUI

struct LogoutView: View {
    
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
            // Layer 1 - gradient background
            backgroundGradient.ignoresSafeArea()

            // Layer 2 - background lines
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()

            // Layer 3 - content
            VStack(spacing: 30) {
                Spacer()

               
                Image("WeWorkLogo")
                    .scaledToFit()
                    .frame(width: 220)

                VStack(spacing: 14) {
                    Text("Welcome Back")
                        .foregroundColor(.white)
                        .font(.title2)
                        .fontWeight(.semibold)

                  
                    NavigationLink(destination: SignInView()) {
                        Text("Sign In")
                            .frame(maxWidth: .infinity)
                            .frame(height: 45)
                            .background(Color(red: 128/255, green: 197/255, blue: 190/255))
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .cornerRadius(6)
                    }

                   
                    NavigationLink(destination: RegisterView()) {
                        Text("Create Account")
                            .frame(maxWidth: .infinity)
                            .frame(height: 45)
                            .background(Color(red: 128/255, green: 197/255, blue: 190/255))
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .cornerRadius(6)
                    }
                }
                .padding(24)
                .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        LogoutView()
    }
}

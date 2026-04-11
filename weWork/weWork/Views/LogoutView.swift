//
//  LogoutView.swift
//  weWork
//
//  Created by Charlotte  on 24/02/2026.
//

import SwiftUI

struct LogoutView: View {
    var body: some View {
        ZStack {
            WeWorkAppBackground()

            VStack(spacing: 30) {
                Spacer()

                Image("WeWorkLogo")
                    .scaledToFit()
                    .frame(width: 220)

                WeWorkFormContainer {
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

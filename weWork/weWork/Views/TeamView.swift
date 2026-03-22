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
    
    // get current date formatted
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE d MMM yyyy"
        return formatter.string(from: Date())
    }

    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255),
            Color(red: 15/255, green: 81/255, blue: 97/255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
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
                    .background(
                        Color(red: 44/255, green: 93/255, blue: 125/255)
                            .ignoresSafeArea(edges: .top)
                    )
                Spacer()
            }
        }
    }

    //  Top menuBar
    private var topBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                // date + greeting
                VStack(alignment: .leading, spacing: 4) {
                    Text(formattedDate)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.8))

                    Text("Good Morning, \(firstName)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }

                Spacer()

                // notification/menu button with badge
                ZStack(alignment: .topTrailing) {
                    Button {
                        // handle menu tap
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(10)
                    }

                    // notification badge
                    Text("5")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 18, height: 18)
                        .background(Color.red)
                        .clipShape(Circle())
                        .offset(x: 4, y: -4)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 40)
        .padding(.bottom, 20)
    }

    // get first name from Firestore user data
    private var firstName: String {
        return "Charlotte"
    }
}

#Preview {
    TeamView()
        .environmentObject(AuthenticationViewLogic())
}

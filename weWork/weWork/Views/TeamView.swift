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
                // top bar
                topBar
                    .background(
                        Color(red: 44/255, green: 93/255, blue: 125/255)
                            .ignoresSafeArea(edges: .top)
                    )

                Spacer()

                // action buttons card
                actionButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100) // clear tab bar

            }
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(formattedDate)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.8))

                    Text("Good Morning, \(firstName)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }

                Spacer()

                ZStack(alignment: .topTrailing) {
                    Button {
                        // handle menu tap
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(10)
                    }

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

    // MARK: - Action Buttons Card
    private var actionButtons: some View {
        VStack(spacing: 12) {
            TeamActionButton(title: "My Team") {
                // navigate to My Team
            }
            TeamActionButton(title: "Edit Rotas") {
                // navigate to Edit Rotas
            }
            TeamActionButton(title: "View Rota") {
                // navigate to View Rota
            }
            TeamActionButton(title: "Sales Report") {
                // navigate to Sales Report
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 5)
        .padding(.bottom, -10)
    }

    private var firstName: String {
        return "Charlotte"
    }
}

// MARK: - Reusable Action Button
struct TeamActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 44/255, green: 175/255, blue: 170/255).opacity(0.85))
                )
        }
    }
}

#Preview {
    TeamView()
        .environmentObject(AuthenticationViewLogic())
}

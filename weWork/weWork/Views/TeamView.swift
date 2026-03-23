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
                WeWorkTopbar(showBackButton: false, notificationCount: 2)
                    .environmentObject(authViewLogic)

                subTabBar
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                Group {
                    switch selectedSubTab {
                    case 0: teamContent
                    case 1: hireContent
                    case 2: fireContent
                    default: teamContent
                    }
                }

                Spacer()
            }
        }
        .navigationBarHidden(true) // hide default nav bar 
    }

    

    //  Sub Tab Bar
    private var subTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(["Team", "Hire", "Fire"].enumerated()), id: \.offset) { index, title in
                Button {
                    selectedSubTab = index
                } label: {
                    Text(title)
                        .font(.system(size: 14, weight: selectedSubTab == index ? .semibold : .regular))
                        .foregroundColor(selectedSubTab == index ? Color(red: 44/255, green: 175/255, blue: 170/255) : Color.black.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedSubTab == index
                            ? Color.white.opacity(0.9)
                            : Color.clear
                        )
                        .clipShape(Capsule())
                        .padding(.horizontal, selectedSubTab == index ? 2 : 0)
                }
            }

            // search button
            Button {
                // handle search
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black.opacity(0.6))
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color(UIColor.systemGray5).opacity(0.95))
                .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 4)
        )
    }

    //  - Sub Tab Content
    private var teamContent: some View {
        VStack {
            Text("Team Members")
                .foregroundColor(.white)
                .padding(.top, 20)
            Spacer()
        }
    }

    private var hireContent: some View {
        VStack {
            Text("Hire")
                .foregroundColor(.white)
                .padding(.top, 20)
            Spacer()
        }
    }

    private var fireContent: some View {
        VStack {
            Text("Fire")
                .foregroundColor(.white)
                .padding(.top, 20)
            Spacer()
        }
    }

    private var firstName: String {
        return "Charlotte"
    }
}

#Preview {
    NavigationStack {
        TeamView()
            .environmentObject(AuthenticationViewLogic())
    }
}

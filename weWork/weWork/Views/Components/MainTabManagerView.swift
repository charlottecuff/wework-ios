//
//  MainTabManagerView.swift
//  weWork
//
//  Created by Charlotte  on 23/03/2026.
//

import SwiftUI
// Manger Pill navigation: only shown if user role is manager
struct MainTabManagerView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // tab content changes between using switch statements:
            Group {
                switch selectedTab {
                    case 0: BusinessView()
                    case 1: RotaView()
                    case 2: ShiftView()
                    case 3: ChatsView()
                    default: RotaView()
                }
            }
            .ignoresSafeArea()

            
            // floating pill tab bar
            HStack(spacing: 0) {
                ForEach(tabs.indices, id: \.self) { index in
                    Button {
                        selectedTab = index
                    } label: {
                        Text(tabs[index])
                            .font(.system(size: 14, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? Color(red: 90/255, green: 155/255, blue: 122/255) : Color.white.opacity(0.6))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                selectedTab == index
                                ? Color.white.opacity(0.9)
                                : Color.clear
                            )
                            .clipShape(Capsule())
                            .padding(.horizontal, selectedTab == index ? 2 : 0)
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color(red: 4/255, green: 55/255, blue: 93/255).opacity(0.80))
                    .shadow(color: .white.opacity(0.15), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 40)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea()
    }

    private let tabs = ["Buisness", "Rota", "Shift", "Chats"]
}

#Preview {
    MainTabManagerView()
}

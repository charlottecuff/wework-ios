//
//  SwiftUIView.swift
//  weWork
//
//  Created by Charlotte  on 21/03/2026.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // tab content — fills full screen including behind tab bar
            Group {
                switch selectedTab {
                case 0: TeamView()
                case 1: RotaView()
                case 2: ShiftView()
                case 3: ChatsView()
                default: RotaView()
                }
            }
            .ignoresSafeArea()
//Color(red: 90/255, green: 155/255, blue: 122/255)
            //Color(red: 44/255, green: 175/255, blue: 170/255)
            //UIColor.systemGray5
            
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
                    .fill(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.35))
                    .shadow(color: .white.opacity(0.15), radius: 10, x: 0, y: 4)
            )
            .padding(.horizontal, 40)
            .padding(.bottom, 20)
        }
        .ignoresSafeArea()
    }

    private let tabs = ["Team", "Rota", "Shift", "Chats"]
}

#Preview {
    MainTabView()
        .environmentObject(AuthenticationViewLogic())
}

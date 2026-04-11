//
//  ContentView.swift
//  weWork
//
//  Created by Charlotte  on 19/01/2026.
//

import SwiftUI
import SwiftData

enum UserRole {
    case admin
    case manager
    case employee
    case loggedOut
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    @StateObject private var authViewLogic = AuthenticationViewLogic()

    var body: some View {
        NavigationStack {
            switch authViewLogic.userRole {
            case .employee:
                MainTabView()
                    .environmentObject(authViewLogic)
            case .admin, .manager:
                MainTabManagerView()
                    .environmentObject(authViewLogic)
            case .loggedOut:
                LogoutView()
                    .environmentObject(authViewLogic)
            }
        }
        .id(authViewLogic.userRole) 
        .environmentObject(authViewLogic)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

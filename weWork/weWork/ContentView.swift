//
//  ContentView.swift
//  weWork
//
//  Created by Charlotte  on 19/01/2026.
//

import SwiftUI
import SwiftData
// user roles enum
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
            case .admin:
                RotaView()
            case .manager:
               RotaView()
            case .employee:
               RotaView()
            case .loggedOut:
                LogoutView()
            }
        }
        .environmentObject(authViewLogic)
    }
}
#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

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
    @StateObject private var authViewLogic = AuthenticationViewLogic()
    
    var body: some View {
        Group {
            switch authViewLogic.userRole {
            case .loggedOut:
                SignInView(authViewLogic: authViewLogic)
            case .admin, .manager, .employee:
                MainTabView(authViewLogic: authViewLogic)
            }
        }
    }
}
#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

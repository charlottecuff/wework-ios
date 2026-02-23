//
//  ContentView.swift
//  weWork
//
//  Created by Charlotte  on 19/01/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]

    var body: some View {
        
    }


    
    
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

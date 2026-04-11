//
//  WeWorkFormContainer.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

// green box used to when filling out details in my app:
struct WeWorkFormContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 14) {
            content
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 24)
    }
}

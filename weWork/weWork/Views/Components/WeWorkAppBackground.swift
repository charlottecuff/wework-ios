//
//  WeWorkAppBackground.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

// patterned background reused across the app:
struct WeWorkAppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 4/255, green: 55/255, blue: 93/255),
                    Color(red: 44/255, green: 93/255, blue: 125/255)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
        }
    }
}

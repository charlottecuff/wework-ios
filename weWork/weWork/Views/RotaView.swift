//
//  LogoutView.swift
//  weWork
//
//  Created by Charlotte  on 24/02/2026.
//

import SwiftUI
import UIKit

struct RotaView: View {
    
    let backgroundGradient = LinearGradient(
            colors: [
                Color(red: 4/255, green: 55/255, blue: 93/255), // dark blue top
                Color(red: 44/255, green: 93/255, blue: 125/255)  // darker blue bottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    var body: some View {
        ZStack {
            //background
            backgroundGradient.ignoresSafeArea()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
            
        }
        
    }
}

#Preview {
    RotaView()
}

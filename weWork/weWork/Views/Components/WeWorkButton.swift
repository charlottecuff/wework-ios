//
//  WeWorkButton.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

struct WeWorkPrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            if isLoading {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                Text(title)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
            }
        }
        //.background(Color(red: 128/255, green: 197/255, blue: 190/255))
        .background(Color(red: 255/255, green: 149/255, blue: 0/255).opacity(0.3))
        .cornerRadius(8)
        .disabled(isLoading)
    }
}

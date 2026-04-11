//
//  WeWorkBackButton.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

// re-useable back button design that takes you to the previous view
struct WeWorkBackButton: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                Spacer()
            }
            .padding(.top, 50)
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
}

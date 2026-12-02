//
//  WeWorkTextField.swift
//  weWork
//
//  Created by Charlotte  on 22/03/2026.
//

import SwiftUI

struct WeWorkActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        //.fill(Color(red: 44/255, green: 175/255, blue: 170/255).opacity(0.85)) //green
                        .fill(Color(red: 255/255, green: 149/255, blue: 0/255).opacity(0.85)) // orange
                )
        }
    }
}

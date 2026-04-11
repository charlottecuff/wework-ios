//
//  WeWorkErrorMessage.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//
import SwiftUI
// re-usable error message:
struct WeWorkErrorMessage: View {
    let message: String
    
    var body: some View {
        Text(message)
            .foregroundColor(.red)
            .font(.caption)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

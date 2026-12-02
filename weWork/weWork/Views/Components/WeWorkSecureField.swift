//
//  WeWorkSecureField.swift
//  weWork
//
//  Created by Charlotte  on 23/03/2026.
//

import Foundation
import SwiftUI
import UIKit

// this is the password textbox design
struct WeWorkSecureField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .foregroundColor(.white)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray)
                        .padding(.leading, 16)
                }
                SecureField("", text: $text)
                    .padding(12)
                    .foregroundColor(.black)           
                    .textContentType(.password)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(6)
        }
        .frame(maxWidth: .infinity)
    }
}

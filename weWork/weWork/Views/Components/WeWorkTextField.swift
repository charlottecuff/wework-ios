//
//  WeWorkTextField.swift
//  weWork
//
//  Created by Charlotte  on 23/03/2026.
//

import Foundation
import SwiftUI

// regular wework textbox
 struct WeWorkTextField: View {
        let label: String
        let placeholder: String
        @Binding var text: String
        var isEmail = false
        var isNumber = false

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
                    TextField("", text: $text)
                        .padding(12)
                        .foregroundColor(.black)
                        .keyboardType(isEmail ? .emailAddress : isNumber ? .numberPad : .default)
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


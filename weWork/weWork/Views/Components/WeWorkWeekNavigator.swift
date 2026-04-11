//
//  WeWorkWeekNavigator.swift
//  weWork
//
//  Created by Charlotte  on 11/04/2026.
//

import SwiftUI

//used for navigate weekly rotas
struct WeWorkWeekNavigator: View {
    let weekRangeLabel: String
    let onPrevious: () -> Void
    let onNext: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onPrevious) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
            }
            Spacer()
            Text(weekRangeLabel)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Button(action: onNext) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
            }
        }
        .padding(.vertical, 14)
        .background(Color(red: 44/255, green: 93/255, blue: 125/255))
    }
}

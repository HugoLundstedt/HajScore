//
//  LeaderboardCellView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-05.
//

import SwiftUI

struct LeaderboardCellView: View {
    let name: String
    let points: Int
    let yearBorn: Int
    let index: Int?
    let color: Color
    let colors: [Color]
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 10)
                .fill(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 60)
                .padding(.horizontal)
                .shadow(radius: 5)
            HStack {
                if let index {
                    Text(String(index))
                        .customFont(.headline)
                        .foregroundColor(.black)
                        .padding(.leading, 30)
                } else {
                    Image(systemName: "person.fill")
                        .padding(.leading, 30)
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading) {
                    Text(name)
                        .customFont(.headline)
                        .foregroundColor(color)
                    Text(String(yearBorn))
                        .customFont(.body)
                        .foregroundColor(color)
                }
                .padding(.horizontal)
                Spacer()
                Text("\(points) poäng")
                    .customFont(.body)
                    .foregroundColor(color)
                Image(systemName: "chevron.right")
                    .padding(.trailing, 30)
                    .padding(.leading, 10)
                    .foregroundColor(color)
            }
        }
    }
}

struct LeaderboardCellView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardCellView(name: "Hugo", points: 123, yearBorn: 2004, index: 1, color: .black, colors: [.white, .yellow, .clear])
    }
}

//
//  HorizontalCard.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-06.
//

import SwiftUI

struct HorizontalCard: View {
    
    let title: String
    let points: Int
    let colors: [Color]
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .customFont(.title2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(points) poäng")
                    .customFont(.body)
            }
            Divider()
            Image(systemName: "chevron.right")
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: 110)
        .foregroundColor(.white)
        .background(
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .mask(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
}

struct HorizontalCard_Previews: PreviewProvider {
    static var previews: some View {
        HorizontalCard2(title: "Jorden runt", points: 100, colors: [ Color(hex: 0x70706F),
                                                                    Color(hex: 0x7D7D7A),
                                                                    Color(hex: 0xB3B6B5),
                                                                    Color(hex: 0x8E8D8D),
                                                                    Color(hex: 0xB3B6B5),
                                                                    Color(hex: 0xA1A2A3),
                                                   ])
    }
}

struct CompletedChallangeCard: View {
    let title: String
    let points: Int
    let colors: [Color]
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .customFont(.title2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundColor(.black)
                Text("\(points) poäng")
                    .customFont(.body)
                    .foregroundColor(.black)
            }
            Divider()
            Image(systemName: "checkmark.circle")
                .foregroundColor(.green)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: 110)
        .foregroundColor(.white)
        .background(
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .mask(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
}

struct HorizontalCard2: View {
    
    let title: String
    let points: Int
    let colors: [Color]
    
    var body: some View {
        ZStack {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .customFont(.title2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("\(points) poäng")
                        .customFont(.body)
                }
                Divider()
                Image(systemName: "chevron.right")
            }
            .padding(30)
            .frame(maxWidth: .infinity, maxHeight: 110)
            .foregroundColor(.white)
            .background(
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .mask(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay {
                ZStack {
                    Rectangle()
                        .foregroundColor(.gray.opacity(0.7))
                        .frame(maxWidth: .infinity, maxHeight: 110)
                        .cornerRadius(30)
                    Text("Kräver Platinum")
                        .customFont(.title)
                }
            }
        }
    }
}

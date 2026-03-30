//
//  Vertical Card.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-06.
//

import SwiftUI

struct Vertical_Card: View {
    
    let challangeCategory: String
    let challangeCategoryDescription: String
    let amountOfChallanges: Int
    let color: Color
    let image: Image
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
                    Text(challangeCategory)
                        .customFont(.title2)
                        .frame(maxWidth: 170, alignment: .leading)
                        .layoutPriority(1)
                    Text(challangeCategoryDescription)
                        .opacity(0.7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("\(amountOfChallanges) utmaningar tillgängliga")
                        .customFont(.footnote2)
                        .opacity(0.7)

                }
                .foregroundColor(.white)
                .padding(30)
                .frame(width: 260, height: 310)
                .background(.linearGradient(colors: [color.opacity(1), color.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .mask(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 12)
                .shadow(color: color.opacity(0.3), radius: 2, x: 0, y: 1)
                .overlay(
                    image
                        .frame(width: 400, height: 400, alignment: .topTrailing)
                        .padding(20)
                )
            }
        }

struct Vertical_Card_Previews: PreviewProvider {
    static var previews: some View {
        Vertical_Card(challangeCategory: "Skills", challangeCategoryDescription: "Utmaninger med inriktning på skills, i huvudsak handlar det om olika kombinationer av trixningar", amountOfChallanges: 41, color: Color.red, image: Image("SkottIcon"))
    }
}

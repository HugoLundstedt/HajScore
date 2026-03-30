//
//  MembershipViews.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-09-09.
//

import SwiftUI

struct MembershipViews: View {
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            ZStack(alignment: .top) {
                LinearGradient(colors: [Color(hex: 0x000000), Color(hex: 0x444444),  Color(hex: 0x000000), Color(hex: 0x444444), Color(hex: 0x111111), Color(hex: 0x000000)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .cornerRadius(50)
                    .opacity(0.9)
                    .padding()
                    .shadow(radius: 20)
                VStack {
                    Text("Platinum")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                        .padding(.top, 60)
                    Image("logo")
                        .resizable()
                        .frame(width: 50, height:50)
                        .padding(.bottom, 20)
                    Text("Du får tillgång till:")
                        .customFont(.title3)
                        .foregroundColor(.white)
                    Text("- Din exakta placering på topplistan")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding()
                    Text("- Inga reklamer vid uppladdning")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding()
                    Text("- Samtliga utmaningar och milstolpar")
                        .customFont(.body)
                        .foregroundColor(.white)
                        .padding()
                }
            }

        }
    }
}

struct MembershipViews_Previews: PreviewProvider {
    static var previews: some View {
        MembershipView2()
    }
}

struct MembershipView2: View {
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            ZStack(alignment: .center) {
                LinearGradient(colors: [Color(hex: 0x000000), Color(hex: 0x444444),  Color(hex: 0x000000), Color(hex: 0x444444), Color(hex: 0x111111), Color(hex: 0x000000)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .cornerRadius(50)
                    .opacity(0.9)
                    .padding()
                    .shadow(radius: 20)
                VStack {
                    Text("Platinum")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                    Text("Tack för att du är platinum - medlem!")
                        .customFont(.title)
                        .foregroundColor(.white)
                        .padding()
                        .multilineTextAlignment(.center)
                    Image("logo")
                        .resizable()
                        .frame(width: 60, height: 60)
                }
            }

        }
    }
}

//
//  CustomTabBar.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-07.
//

import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: String
    @State var tabPoints: [CGFloat] = []
    var body: some View {
        GeometryReader { geo in
            let horizontal = IPhoneLayoutMetrics.tabBarOuterPadding(width: geo.size.width)
            HStack(spacing: 0) {

                CustomTabBaritem(image: "soccerball.circle", selectedtab: $selectedTab, tabPoints: $tabPoints)

                CustomTabBaritem(image: "trophy", selectedtab: $selectedTab, tabPoints: $tabPoints)

                CustomTabBaritem(image: "medal", selectedtab: $selectedTab, tabPoints: $tabPoints)

                CustomTabBaritem(image: "person", selectedtab: $selectedTab, tabPoints: $tabPoints)

            }
            .padding(.vertical, 10)
            .padding(.horizontal, horizontal)
            .background(
                Color.white
                    .opacity(0.5)
                    .clipShape(TabCurve(tabPoint: getCurvePoints() - 15))
            )
            .overlay(
                Circle()
                    .fill(Color.white)
                    .frame(width: 10, height: 10)
                    .offset(x: getCurvePoints() - 20),
                alignment: .bottomLeading
            )
            .cornerRadius(30)
            .padding(.horizontal, horizontal)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .frame(height: 62)
    }
        
    func getCurvePoints() -> CGFloat {
            
        let sortedArray = tabPoints.sorted { first, second in
            return first < second
        }
        if sortedArray.isEmpty {
            return 10
        }
        else {
            switch selectedTab {
            case "trophy":
                return sortedArray[1]
            case "medal":
                return sortedArray[2]
            case "person":
                return sortedArray[3]
            default:
                return sortedArray[0]
                
            }
        }
    }
}

struct CustomTabBar_Previews: PreviewProvider {
    static var previews: some View {
        CustomTabBar(selectedTab: .constant("house"))
    }
}

struct CustomTabBaritem: View {
    var image: String
    @Binding var selectedtab: String
    @Binding var tabPoints: [CGFloat]
    var body: some View {
        
        GeometryReader { reader -> AnyView in
            
            let midX = reader.frame(in: .global).midX
            
            DispatchQueue.main.async {
                if tabPoints.count <= 4 {
                    tabPoints.append(midX)
                    
                }
            }
            
            return AnyView(
                Button {
                    withAnimation(.interactiveSpring(response: 0.6, dampingFraction: 0.5, blendDuration: 0.5)) {
                        selectedtab = image
                    }
                } label: {
                    
                    Image(systemName: "\(image)\(selectedtab == image ? ".fill" : "")")
                        .font(.system(size: min(26, max(21, reader.size.width * 0.28)), weight: .semibold))
                        .foregroundColor(Color.black)
                        .offset(y: selectedtab == image ? -10 : 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            )
            
        }
        .frame(height: 50)
        
    }
}

struct TabCurve: Shape {
    
    var tabPoint: CGFloat
    
    var animatableData: CGFloat {
        get{ return tabPoint }
        set{ tabPoint = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        
        return Path { path in
            
            
            path.move(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: rect.width, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            
            let mid = tabPoint
            
            path.move(to: CGPoint(x: mid - 40, y: rect.height))
            
            let to = CGPoint(x: mid, y: rect.height - 20)
            let control1 = CGPoint(x: mid - 15, y: rect.height)
            let control2 = CGPoint(x: mid - 15, y: rect.height - 20)
            
            let to1 = CGPoint(x: mid + 40, y: rect.height)
            let control3 = CGPoint(x: mid + 15, y: rect.height - 20)
            let control4 = CGPoint(x: mid + 15, y: rect.height)
            path.addCurve(to: to, control1: control1, control2: control2)
            path.addCurve(to: to1, control1: control3, control2: control4)
        }
    }
    
}

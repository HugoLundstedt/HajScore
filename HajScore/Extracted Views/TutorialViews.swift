//
//  TutorialViews.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-10-23.
//

import SwiftUI

struct TutorialViews: View {
    @State var index = 1
    @Binding var showTutorial: Bool
    var body: some View {
        if index == 1 {
            View1(index: $index)
        }
        if index == 2 {
            View2(index: $index)
        }
        if index == 3 {
            View3(index: $index)
        }
        if index == 4 {
            View4(index: $index)
        }
        if index == 5 {
            View5(index: $index, showTutorial: $showTutorial)
        }
    }
}

struct TutorialViews_Previews: PreviewProvider {
    static var previews: some View {
        TutorialViews(showTutorial: .constant(false))
    }
}

struct View1: View {
    @Binding var index: Int
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            Image("Slide1")
            .resizable()
            .scaledToFit()
            VStack(alignment: .trailing) {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        self.index = 2
                    } label: {
                        ZStack{
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Image(systemName: "chevron.right")
                                .resizable()
                                .foregroundColor(Color("Color"))
                                .frame(width: 20, height: 20)
                        }
                        .padding(40)
                    }
                }
            }
        }
    }
}

struct View2: View {
    @Binding var index: Int
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            Image("Slide2")
            .resizable()
            .scaledToFit()
            VStack(alignment: .trailing) {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        self.index = 3
                    } label: {
                        ZStack{
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Image(systemName: "chevron.right")
                                .resizable()
                                .foregroundColor(Color("Color"))
                                .frame(width: 20, height: 20)
                        }
                        .padding(40)
                    }
                }
            }
        }
    }
}

struct View3: View {
    @Binding var index: Int
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            Image("Slide3")
            .resizable()
            .scaledToFit()
            VStack(alignment: .trailing) {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        self.index = 4
                    } label: {
                        ZStack{
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Image(systemName: "chevron.right")
                                .resizable()
                                .foregroundColor(Color("Color"))
                                .frame(width: 20, height: 20)
                        }
                        .padding(40)
                    }
                }
            }
        }
    }
}

struct View4: View {
    @Binding var index: Int
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            Image("Slide4")
            .resizable()
            .scaledToFit()
            VStack(alignment: .trailing) {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        self.index = 5
                    } label: {
                        ZStack{
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Image(systemName: "chevron.right")
                                .resizable()
                                .foregroundColor(Color("Color"))
                                .frame(width: 20, height: 20)
                        }
                        .padding(40)
                    }
                }
            }
        }
    }
}

struct View5: View {
    @Binding var index: Int
    @Binding var showTutorial: Bool
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            Image("Slide5")
            .resizable()
            .scaledToFit()
            VStack(alignment: .trailing) {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        showTutorial = false
                    } label: {
                        ZStack{
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Image(systemName: "chevron.right")
                                .resizable()
                                .foregroundColor(Color("Color"))
                                .frame(width: 20, height: 20)
                        }
                        .padding(40)
                    }
                }
            }
        }
    }
}

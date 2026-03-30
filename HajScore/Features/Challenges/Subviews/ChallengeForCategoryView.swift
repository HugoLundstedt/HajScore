//
//  ChallangeForCategoryView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-29.
//

import SwiftUI

struct ChallangeForCategoryView: View {
    
    @StateObject var viewModel = ChallangesViewModel()
    @Binding var showBar: Bool
    @State var index = 0
    let category: String
    
    var body: some View {
        ZStack {
            if index == 0 {
                ChallangeForCategoryView2(difficulty: "Lätt", category: category, index: $index, showBar: $showBar)
            }
            if index == 1 {
                ChallangeForCategoryView2(difficulty: "Medel", category: category, index: $index, showBar: $showBar)
            }
            if index == 2 {
                ChallangeForCategoryView2(difficulty: "Svår", category: category, index: $index, showBar: $showBar)
            }
            if index == 3 {
                ChallangeForCategoryView2(difficulty: "Extrem", category: category, index: $index, showBar: $showBar)
            }
        }
    }
}

struct ChallangeForCategoryView_Previews: PreviewProvider {
    static var previews: some View {
        ChallangeForCategoryView(showBar: .constant(false), category: "Skills")
    }
}

typealias ChallengeForCategoryView = ChallangeForCategoryView

struct ChallangeForCategoryView2: View {
    
    @StateObject var viewModel = ChallangesViewModel()
    let difficulty: String
    let category: String
    @Binding var index: Int
    @Binding var showBar: Bool
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Color("Color").edgesIgnoringSafeArea(.all)
                VStack(spacing: 0) {
                    Text("\(category) utmaningar")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.75)
                        .padding(.horizontal, 12)
                        .padding(.top, geo.safeAreaInsets.top + 12)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            Button {
                                self.index = 0
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(colors: index == 0 ? [.green, .cyan] : [.white, .gray], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .frame(width: IPhoneLayoutMetrics.difficultyChipWidth(width: geo.size.width), height: 30)
                                    Text("Lätt")
                                        .customFont(.headline)
                                        .foregroundColor(index == 0 ? .white : .black)
                                        .minimumScaleFactor(0.6)
                                }
                            }
                            .minimumScaleFactor(0.6)
                            Button {
                                self.index = 1
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(colors: index == 1 ? [.green, .cyan] : [.white, .gray], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .frame(width: IPhoneLayoutMetrics.difficultyChipWidth(width: geo.size.width), height: 30)
                                    Text("Medel")
                                        .customFont(.headline)
                                        .foregroundColor(index == 1 ? .white : .black)
                                        .minimumScaleFactor(0.6)
                                }
                            }
                            .minimumScaleFactor(0.6)
                            Button {
                                self.index = 2
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(colors: index == 2 ? [.green, .cyan] : [.white, .gray], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .frame(width: IPhoneLayoutMetrics.difficultyChipWidth(width: geo.size.width), height: 30)
                                    Text("Svår")
                                        .customFont(.headline)
                                        .foregroundColor(index == 2 ? .white : .black)
                                        .minimumScaleFactor(0.6)
                                }
                            }
                            .minimumScaleFactor(0.6)
                            Button {
                                self.index = 3
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(colors: index == 3 ? [.green, .cyan] : [.white, .gray], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .frame(width: IPhoneLayoutMetrics.difficultyChipWidth(width: geo.size.width), height: 30)
                                    Text("Extrem")
                                        .customFont(.headline)
                                        .foregroundColor(index == 3 ? .white : .black)
                                        .minimumScaleFactor(0.6)
                                }
                            }
                            .minimumScaleFactor(0.6)
                        }
                        .padding(.horizontal, 8)
                        .padding(.bottom, 6)
                    }
                if viewModel.isLoading == true {
                    ProgressView()
                } else {
                    ScrollView(showsIndicators: false) {
                            ForEach(viewModel.unCompletedChallanges, id: \.id) { challange in
                                if SubscriptionEntitlement.hasPlatinum(viewModel.currentUser) {
                                    NavigationLink {
                                        DetailedChallangeView(title: challange.title, description: challange.description, youtubeURL: challange.video, currentID: challange.id, thumbnail: challange.thumbnail, currentChallangePoint: challange.points, currentChallangeMilestoneContribuation: challange.milestoneContribuation, showBar: $showBar)
                                    } label: {
                                        HorizontalCard(title: challange.title, points: challange.points, colors: getColor(challange: challange))
                                    }
                                } else {
                                    if challange.requirePlatinum == true {
                                        HorizontalCard2(title: challange.title, points: challange.points, colors: getColor(challange: challange))
                                    } else {
                                        NavigationLink {
                                            DetailedChallangeView(title: challange.title, description: challange.description, youtubeURL: challange.video, currentID: challange.id, thumbnail: challange.thumbnail, currentChallangePoint: challange.points, currentChallangeMilestoneContribuation: challange.milestoneContribuation, showBar: $showBar)
                                        } label: {
                                            HorizontalCard(title: challange.title, points: challange.points, colors: getColor(challange: challange))
                                        }
                                    }
                                }
                        }
                        Rectangle()
                            .frame(maxWidth: .infinity, maxHeight: 2)
                            .foregroundColor(.white.opacity(0.7))
                            .padding()
                            
                        ForEach(viewModel.completedChallanges, id: \.id) { challange in
                            CompletedChallangeCard(title: challange.title, points: challange.points, colors: [.green, .green.opacity(0.7)])
                        }
                    }
                    .padding(.top)
                }
                Spacer()
                    .frame(height: max(geo.size.height * 0.11, 80))
            }
            .navigationBarBackButtonHidden(true)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    CustomBackButton()
                }
            })
            .background(Color("Color")).edgesIgnoringSafeArea(.all)
            .onAppear {
                Task { await viewModel.syncSubscriptionFromSession() }
                viewModel.getcompletedChallanges(category: category, difficulty: difficulty)
            }
            .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) { }
            }
        }
    }
    func getColor(challange: Challanges) -> [Color] {
    if challange.difficulty == "Svår" {
        return [ Color(hex: 0xDBB400),
                 Color(hex: 0xEFAF00),
                 Color(hex: 0xF5D100),
                 Color(hex: 0xF5D100),
                 Color(hex: 0xD1AE15),
                 Color(hex: 0xDBB400)
        ]
    }
        if challange.difficulty == "Medel" {
        return [ Color(hex: 0x70706F),
                 Color(hex: 0x7D7D7A),
                 Color(hex: 0xB3B6B5),
                 Color(hex: 0x8E8D8D),
                 Color(hex: 0xB3B6B5),
                 Color(hex: 0xA1A2A3),
]
    }
        if challange.difficulty == "Lätt" {
        return [ Color(hex: 0x804A00),
                 Color(hex: 0x9C7A3C),
                 Color(hex: 0xB08D57),
                 Color(hex: 0x895E1A),
                 Color(hex: 0x804A00),
                 Color(hex: 0xB08D57),
]
    }
        if challange.difficulty == "Extrem" {
            return [ Color(hex: 0x000000),
                     Color(hex: 0x444444),
                     Color(hex: 0x000000),
                     Color(hex: 0x444444),
                     Color(hex: 0x111111),
                     Color(hex: 0x000000),
            
            ]
        }
    return [Color.white, Color.gray]
    }
}

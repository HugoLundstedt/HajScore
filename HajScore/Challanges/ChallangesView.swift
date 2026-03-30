//
//  ChallangesView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-16.
//

import SwiftUI
import PhotosUI
import Firebase

struct ChallangesView: View {
    
    @StateObject var viewModel = ChallangesViewModel()
    @Binding var showBar: Bool
    @State var showAd: Bool = false
    @State var showPlatinum = false
    private let coordinator = RewardedAdCoordinator()
    private let adViewControllerRepresentable = AdViewControllerRepresentable()
    
    var adViewControllerRepresentableView: some View {
      adViewControllerRepresentable
        .frame(width: .zero, height: .zero)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("Color").edgesIgnoringSafeArea(.all)
                
                VStack {
                    Text("Utmaningar")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                        .padding(.bottom, 10)
                        .background(adViewControllerRepresentableView)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Skills")
                            } label: {
                                Vertical_Card(challangeCategory: "Skills", challangeCategoryDescription: "Utmaningar som utmanar din tekniska förmåga. Stereotypiska utmaningar är jorden runt och sombrero flick.", amountOfChallanges: 35, color: Color.red, image: Image(systemName: "plus"))
                                    .minimumScaleFactor(0.7)
                                    .padding()
                            }
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Skott")
                            } label: {
                                Vertical_Card(challangeCategory: "Skott", challangeCategoryDescription: "Gör mål! Utmaningarna kan vara att skjuta en volley utanför straffområdet i ribban eller en rabona i krysset", amountOfChallanges: 23, color: Color.cyan, image: Image(systemName: "plus"))
                            }
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Passningar")
                            } label: {
                                Vertical_Card(challangeCategory: "Passningar", challangeCategoryDescription: "Underskatta inte denna kategori! Exempel på en utmaning är att chippa i en korg.", amountOfChallanges: 17, color: Color.indigo, image: Image(systemName: "plus"))
                                    .minimumScaleFactor(0.7)
                                    .padding()
                                
                            }
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Målvakt")
                            } label: {
                                Vertical_Card(challangeCategory: "Målvakt", challangeCategoryDescription: "Utmaningar som är riktade till målvakter men kan vara högst relevanta för uteseplare också!", amountOfChallanges: 9, color: Color.blue, image: Image(systemName: "plus"))
                                    .minimumScaleFactor(0.7)
                                    .padding()
                            }
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Geografi")
                            } label: {
                                Vertical_Card(challangeCategory: "Geografi", challangeCategoryDescription: "En speciell kategori! Besök ikoniska fotbollsplatser och gör ett trick!", amountOfChallanges: 23, color: Color.orange, image: Image(systemName: "plus"))
                                    .minimumScaleFactor(0.7)
                                    .padding()
                            }
                            NavigationLink {
                                ChallangeForCategoryView(showBar: $showBar, category: "Special")
                            } label: {
                                Vertical_Card(challangeCategory: "Special", challangeCategoryDescription: "Visa vad du går för. Här finns specialutmaningar som bland annat handlar om att prestera på match.", amountOfChallanges: 18, color: Color.black, image: Image(systemName: "plus"))
                                    .minimumScaleFactor(0.7)
                                    .padding()
                            }
                        }
                        .padding(.bottom, 10)
                    }
                    Divider()
                        .padding(.bottom, 10)
                    HStack(spacing: 50) {
                        Link(destination: URL(string: "https://www.instagram.com/hajscore/")!) {
                            Image("instagram")
                                .resizable()
                                .frame(width: 40, height: 40)
                        }
                        Link(destination: URL(string: "https://hajscore.se")!) {
                            Image("logo")
                                .resizable()
                                .frame(width: 40, height: 40)
                        }
                        Link(destination: URL(string: "https://www.tiktok.com/@hajscore.official")!) {
                            Image("tiktok")
                                .resizable()
                                .frame(width: 40, height: 40)
                        }
                        if coordinator.rewardedAd != nil {
                            Button {

                                showAd.toggle()
                            } label: {
                                VStack {
                                    Image(systemName: "play.circle")
                                        .resizable()
                                        .foregroundColor(.blue)
                                        .frame(width: 40, height: 40)
                         //           Text("10 poäng")
                          //              .foregroundColor(.white)
                            //            .customFont(.body)
                                }
                             //   .padding(.top, 30)
                               // .padding(.trailing, 30)

                            }
                        }
                    }
                    Spacer()
                        .frame(height: UIScreen.main.bounds.height * 0.05, alignment: .top)
                    
                }
                .toolbar(content: {
                    if viewModel.currentUser?.entitlements["Platinum"]?.isActive != true {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                showPlatinum.toggle()
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(colors: [ Color(hex: 0x000000),
                                                                     Color(hex: 0x444444),
                                                                     Color(hex: 0x000000),
                                                                     Color(hex: 0x444444),
                                                                     Color(hex: 0x111111),
                                                                     Color(hex: 0x000000)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                        )
                                        .frame(width: 160, height: 50)
                                    Text("Skaffa platinum")
                                        .foregroundColor(.white)
                                    .customFont(.headline)
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(.white, lineWidth: 4)
                                }
                            }

                        }
                    }
                })
                .onAppear {
                    viewModel.testIfUserCanWatch()
                    coordinator.loadAd()
                }
                .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) { }
                .alert("Vill du se en reklam för 10 poäng?", isPresented: $showAd) {
                    Button("Ja") {
                        coordinator.showAd(from: adViewControllerRepresentable.viewController) { rewardAmount in
                            viewModel.addPointsForAd(reward: rewardAmount)
                            viewModel.lastWatchedVideo()
                        }
                    }
                    Button("Tillbaka") { }
                }
                .sheet(isPresented: $showPlatinum) {
                    MemberShipView()
                }
            }
        }
    }
}

struct ChallangesView_Previews: PreviewProvider {
    static var previews: some View {
        ChallangesView(showBar: .constant(false))
    }
}

//
//  LeaderboardProfileView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-06.
//

import SwiftUI

struct LeaderboardProfileView: View {
    
    @StateObject var viewModel = LeaderboardProfileViewModel()
    @Binding var showBar: Bool
    let userid: String
    let userName: String
    let pathURL: String?
    let points: String
    let born: String
    @State var showImage = false
    @State private var showConfirmatilonFollow = false
    @State private var showConfirmatilonUnFollow = false
    
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                VStack(alignment: .center, spacing: 10) {
                    if let urlString = pathURL, let url = URL(string: urlString) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .frame(width: 90, height: 90)
                                .scaledToFit()
                                .clipShape(Circle())
                                .padding(3)
                                .background(Circle().foregroundColor(.black))
                                .shadow(radius: 10)
                                .onTapGesture {
                                    self.showImage.toggle()
                                }
                        } placeholder: {
                            ProgressView()
                                .frame(width: 70, height: 70)
                        }
                    } else {
                        Image(systemName: "person.circle")
                            .resizable()
                            .foregroundColor(.white)
                            .frame(width: 70, height: 70)
                            .scaledToFit()
                            .clipShape(Circle())
                            .padding(3)
                            .background(Circle().foregroundColor(.black))
                            .shadow(radius: 10)
                    }
                    Text(userName)
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.5)
                    Text("\(points) Poäng")
                        .customFont(.headline)
                        .foregroundColor(.white)
                    Text("Född: \(born)")
                        .customFont(.headline)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 30)
            if viewModel.completedChallanges.isEmpty {
                Text("Den här användaren har inte klarat några utmaningar än!")
                    .customFont(.title)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(viewModel.completedMilestones) { milestone in
                            VStack {
                                Image(milestone.reward)
                                    .resizable()
                                    .foregroundColor(.white)
                                    .frame(width: 70, height: 70)
                                    .padding(5)
                                Text(milestone.name)
                                    .customFont(.headline)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.leading, 20)
                }
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        ForEach(viewModel.completedChallanges) { challange in
                            NavigationLink {
                                VideoPlayerForLeaderboard(showBar: $showBar, challangeid: challange.id, userid: userid)
                            } label: {
                                UserChallangeCellView(title: challange.title, points: challange.points)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        
                    }
                }
                }
                Spacer()
                    .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                if viewModel.showButton {
                    Button {
                        showConfirmatilonFollow.toggle()
                    } label: {
                        VStack {
                            Text("Följ")
                                .customFont(.body)
                                .foregroundColor(.white)
                            Image(systemName: "plus.circle")
                                .foregroundColor(.white)
                        }
                        .padding()
                    }
                } else {
                    Button {
                        showConfirmatilonUnFollow.toggle()
                    } label: {
                        VStack {
                            Text("Följer")
                                .customFont(.headline)
                                .foregroundColor(.green)
                            Image(systemName: "checkmark.circle")
                                .foregroundColor(.green)
                        }
                        .padding()
                    }
                }
            }
            })
            .onAppear {
                viewModel.getcompletedChallanges(userid: userid)
                viewModel.getcompletedMilestones(userid: userid)
                viewModel.checkForAlreadyFollow(friendUserId: userid)
            }
            .alert("Vill du börja följa \(userName)", isPresented: $showConfirmatilonFollow) {
                Button {
                    viewModel.addFriend(friendUserid: userid)
                        viewModel.showButton = false
                        } label: {
                            Text("Följ")
                        }
                        Button("Avbryt", action: {})
                    }
                    .alert("Vill du avfölja \(userName)", isPresented: $showConfirmatilonUnFollow) {
                    Button {
                        viewModel.removeFollow(frienduserId: userid)
                        viewModel.showButton = true
                    } label: {
                        Text("Avfölj")
                    }
                    Button("Avbryt", action: {})
                }
                    .sheet(isPresented: $showImage) {
                        if let urlString = pathURL, let url = URL(string: urlString) {
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .edgesIgnoringSafeArea(.all)
                                } placeholder: {
                                    ProgressView()
                                        .frame(width: 150, height: 150)
                            }
                        }
                    }
                .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) {  }
                .navigationBarBackButtonHidden(true)
    }
}

struct LeaderboardProfileView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardProfileView(showBar: .constant(false), userid: "swkfgwrf", userName: "Hugo Lundstedt", pathURL: "", points: String(10), born: String(2000))
    }
}

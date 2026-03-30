//
//  LeaderboardView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-02.
//

import SwiftUI

struct LeaderboardView: View {
    
    @StateObject var viewModel = LeaderboardViewModel()
    @State var age: Int
    let agees: [Int] = [2006,2007,2008,2009,2010,2011,2012,2013,2014,2015,2016]
    @Binding var showBar: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("Color")
                    .edgesIgnoringSafeArea(.all)
                if viewModel.loadingInitial {
                    ProgressView()
                } else {
                    VStack {
                        Text("Topplista")
                            .customFont(.largeTitle)
                            .foregroundColor(.white)
                            .padding()
                        HStack {
                            ZStack {
                                Rectangle()
                                    .foregroundColor(.white.opacity(0.9))
                                    .cornerRadius(20)
                                    .frame(width: 122,height: 50)
                                
                                Picker("Välj ålder", selection: $age) {
                                    ForEach(agees, id: \.self) { age in
                                        Text(String(age))
                                    }
                                }
                                .accentColor(.black)
                                .foregroundColor(.white)
                                .buttonStyle(PlainButtonStyle())
                                .pickerStyle(.menu)
                            }
                            .padding()
                            Button {
                                viewModel.getLeaderboard()
                            } label: {
                                Text("Inget åldersfilter")
                                    .customButton()
                                    .foregroundColor(.black)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding()

                        }
                        
                        ScrollView(showsIndicators: false) {
                            ForEach(Array(viewModel.currentLeaderboard.enumerated()), id: \.element.userid) { index, user in
                                VStack {
                                    NavigationLink {
                                        LeaderboardProfileView(showBar: $showBar, userid: user.userid, userName: user.name ?? "no name", pathURL: user.profileImagePathUrl ?? "No image", points: String(user.points ?? 0), born: String(user.born ?? 0))
                                    } label: {
                                        LeaderboardCellView(name: user.name ?? "", points: user.points ?? 0, yearBorn: user.born ?? 0, index: (index + 1), color: .black, colors: viewModel.getColors(index: index))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            if viewModel.hasMore {
                                Button {
                                    viewModel.loadMoreIfNeeded()
                                } label: {
                                    HStack {
                                        if viewModel.loadingMore {
                                            ProgressView()
                                                .tint(.white)
                                        }
                                        Text(viewModel.loadingMore ? "Laddar…" : "Visa fler")
                                            .foregroundColor(.white)
                                            .customFont(.headline)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                }
                                .disabled(viewModel.loadingMore)
                            }
                        }
                        Spacer()
                            .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
                    }
                }
            }
            .onAppear {
                viewModel.getLeaderboard()
            }
            .onChange(of: age) { newValue in
                    viewModel.getLeaderboardByAge(age: newValue)
            }
            .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) { }
        }
    }
}

struct LeaderboardView_Previews: PreviewProvider {
    static var previews: some View {
        LeaderboardView(age: 2012, showBar: .constant(false))
    }
}

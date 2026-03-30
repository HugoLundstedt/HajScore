//
//  AddingFriendsView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-11.
//

import SwiftUI

struct AddingFriendsView: View {
    @StateObject var viewModel = AddingFriendsViewModel()
    @State private var searchText = ""
    @Binding var showBar: Bool
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color("Color").edgesIgnoringSafeArea(.all)
                if viewModel.loading == true {
                    ProgressView()
                } else {
                    VStack() {
                        Button {
                            viewModel.fetchusers(name: searchText)
                        } label: {
                            HStack {
                                Text("Klicka här för att söka")
                                    .foregroundColor(.black)
                                    .customButton()
                            }
                        }
                        .foregroundColor(.white)
                        
                        Text("Sök personer att följa")
                            .customFont(.largeTitle)
                            .foregroundColor(.white)
                            .padding()
                        
                        ScrollView(showsIndicators: false) {
                            ForEach(viewModel.searchedUsers, id: \.userid) { user in
                                NavigationLink {
                                    LeaderboardProfileView(showBar: $showBar, userid: user.userid, userName: user.name ?? "", pathURL: user.profileImagePathUrl, points: String(user.points ?? 0), born: String(user.born ?? 0))
                                } label: {
                                    LeaderboardCellView(name: user.name ?? "", points: user.points ?? 0, yearBorn: user.born ?? 0, index: nil, color: .white, colors: [.cyan, .indigo])
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        Spacer()
                            .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
                    }
                }
            }
            .navigationBarBackButtonHidden(true)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    CustomBackButton()
                }
            })
            .alert(UserError.failedLoading.description, isPresented: $viewModel.showError, actions: {
                
            })
            .alert("Ingen användare med namnet \(searchText) hittades.", isPresented: $viewModel.noUsers, actions: {
            })
            .searchable(text: $searchText).foregroundColor(.white)
        }
    }
}

struct AddingFriendsView_Previews: PreviewProvider {
    static var previews: some View {
        AddingFriendsView(showBar: .constant(false))
    }
}

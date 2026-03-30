//
//  ListOfFollowingUsers.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-15.
//

import SwiftUI

struct ListOfFollowingUsers: View {
    
    @StateObject var viewModel = ListOfFollowingUsersViewModel()
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @Binding var showBar: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("Color").edgesIgnoringSafeArea(.all)
                VStack {
                    Text("Följer")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                    ScrollView(showsIndicators: false) {
                        ForEach(viewModel.followedUsers, id: \.userid) { user in
                            NavigationLink {
                                LeaderboardProfileView(showBar: $showBar, userid: user.userid, userName: user.name ?? "", pathURL: user.profileImagePathUrl, points: String(user.points ?? 0), born: String(user.born ?? 0))
                            } label: {
                                LeaderboardCellView(name: user.name ?? "", points: user.points ?? 0, yearBorn: user.born ?? 0, index: nil, color: .black, colors: [Color.white])
                            }
                            .buttonStyle(PlainButtonStyle()) 
                        }
                    }
                }
                .onAppear {
                    viewModel.fetchFollowedUsers()
                }
                .toolbar {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }
                .alert(UserError.failedLoading.description, isPresented: $viewModel.showError) { }
            }
        }
    }
}

struct ListOfFollowingUsers_Previews: PreviewProvider {
    static var previews: some View {
        ListOfFollowingUsers(showBar: .constant(false))
    }
}

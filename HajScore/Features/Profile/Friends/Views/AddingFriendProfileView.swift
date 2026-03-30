//
//  AddingFriendProfileView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-14.
//

import SwiftUI
import Firebase

@MainActor
class AddingFriendProfileViewModel: ObservableObject {
    
    @Published var showButton = false
    
    func addFriend(friendUserid: String) {
        Task {
            let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
            
            try await UserManager.shared.addFriend(userid: authModel.uid, frienduserid: friendUserid)
        }
    }
    func checkForAlreadyFollow(friendUserId: String) {
        Task {
            let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
            let following = try await UserManager.shared.getFriendsList(userid: authModel.uid)
            if following.contains(where: { $0.friendUserId == friendUserId }) {
                self.showButton = false
            } else {
                self.showButton = true
            }
        }
    }
    func removeFollow(frienduserId: String) {
        Task {
            let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
            try await UserManager.shared.removeFriend(userid: authModel.uid, friendUserId: frienduserId)
        }
    }
}

struct AddingFriendProfileView: View {
    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>
    @StateObject var viewModel = AddingFriendProfileViewModel()
    let userId: String
    let userName: String
    let pathURL: String?
    let points: String
    @State private var show = false
    @State private var showStopFollowing = false
    var body: some View {
        ZStack(alignment: .top) {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                HStack {
                    Text(userName)
                        .customFont(.title)
                        .foregroundColor(.white)
                        .padding()
                        .multilineTextAlignment(.center)
                    if let urlString = pathURL, let url = URL(string: urlString) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .frame(width: 70, height: 70)
                                .scaledToFit()
                                .clipShape(Circle())
                                .padding(3)
                                .background(Circle().foregroundColor(.black))
                                .shadow(radius: 10)
                        } placeholder: {
                            ProgressView()
                                .frame(width: 70, height: 70)
                        }
                    } else {
                        Image(systemName: "person.circle")
                            .resizable()
                            .foregroundColor(.white)
                            .frame(width: 100, height: 100)
                            .scaledToFit()
                            .clipShape(Circle())
                            .padding(3)
                            .background(Circle().foregroundColor(.black))
                            .shadow(radius: 10)
                    }
                }
                Text("\(points) poäng")
                    .customFont(.largeTitle)
                    .foregroundColor(.white)
                    .padding(.bottom, 50)
                if viewModel.showButton {
                    Button {
                        show.toggle()
                        viewModel.addFriend(friendUserid: userId)
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        VStack {
                            Image(systemName: "plus.circle")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                            Text("Börja följa")
                                .customFont(.headline)
                                .foregroundColor(.white)
                            
                        }
                    }
                } else {
                    VStack {
                        Text("Du följer redan den här profilen")
                            .customFont(.headline)
                            .foregroundColor(.white)
                        Button {
                            showStopFollowing.toggle()
                            viewModel.removeFollow(frienduserId: userId)
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Text("Sluta följa \(userName)")
                                .customButton()
                        }
                    }
                }
                
            }
            .onAppear {
                viewModel.checkForAlreadyFollow(friendUserId: userId)
            }
            .alert("Du följer nu \(userName)", isPresented: $show) { }
            .alert("Du slutade följa \(userName)", isPresented: $showStopFollowing) { }
        }
    }
}

struct AddingFriendProfileView_Previews: PreviewProvider {
    static var previews: some View {
        AddingFriendProfileView(userId: "Hugo", userName: "Hugo", pathURL: "", points: "10")
    }
}

//
//  ProfileView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-14.
//

import SwiftUI


struct ProfileView: View {
    
    @StateObject var viewModel = ProfileViewModel()
    @Binding var showSignInView: Bool
    @State var showFollowing = false
    @State var showVerify = false
    @State var showAlert = false
    @Binding var showBar: Bool
    @State var showImage = false
    @StateObject private var imageLoader = ImageLoader()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color("Color").edgesIgnoringSafeArea(.all)
                VStack {
                    HStack(alignment: .top) {
                        VStack(alignment: .center) {
                            Spacer()
                            if let image = imageLoader.uiImage {
                                Image(uiImage: image)
                                        .resizable()
                                        .frame(width: 100, height: 100)
                                        .scaledToFit()
                                        .clipShape(Circle())
                                        .padding(3)
                                        .background(Circle().foregroundColor(.black))
                                        .shadow(radius: 10)
                                        .onTapGesture {
                                            self.showImage.toggle()
                                        }
                            } else {
                                ProgressView()
                            }
                            HStack(alignment: .center) {
                                Text(viewModel.user?.name ?? "No name")
                                    .customFont(.largeTitle)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.white)
                                    .padding(.top)
                                    .minimumScaleFactor(0.8)
                                if viewModel.isEmailVerified == false {
                                    Image(systemName: "exclamationmark.circle")
                                        .resizable()
                                        .frame(width: 30, height: 30)
                                        .foregroundColor(.red)
                                        .padding(.top)
                                        .onTapGesture {
                                            showVerify.toggle()
                                        }
                                }
                                
                            }

                            Text(String(viewModel.user?.born ?? 0))
                                .foregroundColor(.white)
                                .customFont(.title3)
                            HStack {
                                Text("Följer: \(viewModel.amountFollowing)")
                                    .customFont(.headline)
                                    .foregroundColor(.white)
                                    .onTapGesture {
                                        showFollowing.toggle()
                                }
                            }
                        }
                    }
                    .padding(50)
                    Text("\(viewModel.user?.points ?? 0) Poäng")
                        .foregroundColor(.white)
                        .customFont(.largeTitle)
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(colors: [.cyan, .mint, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 200, height: 40)
                        .padding(.horizontal)
                        .padding(.top, 20)
                        .shadow(radius: 20)
                        Text(SubscriptionEntitlement.hasPlatinum(viewModel.currentUser) ? "#\(viewModel.position)" : "???")
                            .customFont(.title3)
                            .foregroundColor(.white)
                            .padding(.top, 20)
                            .onTapGesture {
                                if !SubscriptionEntitlement.hasPlatinum(viewModel.currentUser) {
                                    showAlert = true
                                }
                            }
                    }
               //     if viewModel.currentUser?.entitlements["Platinum"]?.isActive != true {
                 //       Text("Lås upp position med Platinum")
                   //         .customFont(.headline)
                     //       .foregroundColor(.white)
                       //     .padding()
              //      }
                    Spacer()
                    NavigationLink {
                        UserAccolades(showBar: $showBar)
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(
                                    LinearGradient(gradient: Gradient(colors: [.mint, .indigo]), startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                            HStack {
                                Text("Utmärkelser")
                                    .foregroundColor(.white)
                                    .customFont(.title2)
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white)
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                        .frame(height: UIScreen.main.bounds.height * 0.25, alignment: .top)
                }
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        NavigationLink {
                            AddingFriendsView(showBar: $showBar)
                        } label: {
                            Image(systemName: "person.fill")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .buttonStyle(PlainButtonStyle())
                    }
                    ToolbarItem {
                        NavigationLink {
                            SettingsView(showSigninView: $showSignInView)
                        } label: {
                            Image(systemName: "gear")
                                .foregroundColor(.white)
                        }
                        .padding()
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .alert("Skaffa platinum för att se din exakta position, till exempel skulle den som ligger på 63e plats av 100000 användare se: #63/100000", isPresented: $showAlert, actions: { })
        .alert("Verfifiera din email address!", isPresented: $showVerify, actions: {
            Button("Skicka ny kod") {
                viewModel.sendEmail()
            }
            Button("Okej") { }
        })
        .onAppear {
            Task {
                try? await viewModel.loadCurrentUser()
                viewModel.fetchFollowers()
                try await viewModel.getPosition()
                viewModel.fetchUserInfo()
                viewModel.checkIfUserIsVerified()
                await downloadImage()
            }
        }
        .fullScreenCover(isPresented: $showFollowing) {
            ListOfFollowingUsers(showBar: .constant(false))
        }
        .sheet(isPresented: $showImage) {
            if let image = imageLoader.uiImage {
                Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .edgesIgnoringSafeArea(.all)
            } else {
                ProgressView()
                    .frame(width: 150, height: 150)
            }
        }
    }
    private func downloadImage() async {
        do {
            try await imageLoader.fetchImage(URL(string: viewModel.user?.profileImagePathUrl ?? ""))
        } catch {
            AppLogger.general.error("Profile image download failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(showSignInView: .constant(false), showBar: .constant(false))
    }
}

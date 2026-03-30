//
//  SettingsView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import SwiftUI
import FirebaseAuth


struct SettingsView: View {
    
    @StateObject var viewModel = ProfileViewModel()
    @Binding var showSigninView: Bool
    @State private var showError = false
    @State private var showDelete = false
    @State var showLoading = false
    @State var showAlert2 = false

    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color("Color").edgesIgnoringSafeArea(.all)
                VStack(spacing: 25) {
                    Text("Inställningar")
                        .customFont(.largeTitle)
                        .foregroundColor(.white)
                        .padding()
                        .padding(.bottom, 50)
                    ScrollView(showsIndicators: false) {
                        NavigationLink {
                            ChangeProfileView()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                                    .padding(.horizontal, 5)
                                HStack {
                                    Text("Ändra din profil")
                                        .foregroundColor(.white)
                                        .customFont(.title3)
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white)
                                }
                            }
                        }

                        NavigationLink {
                            MemberShipView()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                                    .padding(.horizontal, 5)
                                HStack {
                                    Text("Välj medlemskap")
                                        .foregroundColor(.white)
                                        .customFont(.title3)
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        NavigationLink {
                            InfoScreen()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                                    .padding(.horizontal, 5)
                                HStack {
                                    Text("Information")
                                        .foregroundColor(.white)
                                        .customFont(.title3)
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        
                        Button {
                            Task {
                                try? viewModel.signOut()
                                showSigninView = true
                            }
                        } label: {
                            ZStack {
                                Rectangle()
                                    .frame(maxWidth: .infinity, minHeight: 70, maxHeight: 80)
                                    .foregroundColor(.blue)
                                    .cornerRadius(30)
                                    .padding()
                                Text("Logga ut")
                                    .customFont(.title3)
                                    .foregroundColor(.white)
                            }
                        }
                        Button {
                            showDelete.toggle()
                        } label: {
                            ZStack {
                                Rectangle()
                                    .frame(maxWidth: .infinity, minHeight: 70, maxHeight: 80)
                                    .foregroundColor(.red)
                                    .cornerRadius(30)
                                    .padding()
                                Text("Radera konto")
                                    .customFont(.title3)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    Spacer()
                        .frame(height: UIScreen.main.bounds.height * 0.15, alignment: .top)
                }
            }
            .overlay(content: {
                if showLoading == true {
                    ZStack {
                        Color("Color")
                        ProgressView()
                    }
                }
            })
        .alert("Fel! Namnet eller äldern du angivit är felaktig.", isPresented: $showError) { }
        }
        .alert("Vill du ta bort ditt konto? Kontot kommer helt försvinna och du kommer aldrig få tillbaka det.", isPresented: $showDelete) {
            Button(role: .destructive) {
                if viewModel.currentUser?.entitlements["Platinum"]?.isActive == true {
                    showAlert2 = true
                } else {
                    showLoading = true
                    viewModel.deleteUser()
                    showLoading = false
                    showSigninView = true
                }
            } label: {
                Text("Ta bort kontot")
            }
        }
        .alert("Du kan inte radera ditt konto när du har platinum. Kontakta oss på info@hajscore.se", isPresented: $showError, actions: {  })
        .navigationBarBackButtonHidden(true)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                CustomBackButton()
            }
        })
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(showSigninView: .constant(false))
    }
}

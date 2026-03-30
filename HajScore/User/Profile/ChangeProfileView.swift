//
//  ChangeProfileView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-10-02.
//

import SwiftUI

struct ChangeProfileView: View {
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                NavigationLink {
                    ChangeNameScreen()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                            .padding(.horizontal, 5)
                        HStack {
                            Text("Ändra ditt namn")
                                .foregroundColor(.white)
                                .customFont(.title3)
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white)
                        }
                    }
                    
                }
                NavigationLink {
                    ChangeYearBornScreen()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                            .padding(.horizontal, 5)
                        
                        HStack {
                            Text("Ändra födelseår")
                                .foregroundColor(.white)
                                .customFont(.title3)
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white)
                        }
                    }
                }
                NavigationLink {
                    ChangeProfileImageScreen()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                            .padding(.horizontal, 5)
                        HStack {
                            Text("Ändra profilbild")
                                .foregroundColor(.white)
                                .customFont(.title3)
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white)
                        }
                    }
                }
                NavigationLink {
                    NewPasswordView()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(colors: [.cyan, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(maxWidth: .infinity, minHeight: 80, maxHeight: 80)
                            .padding(.horizontal, 5)
                        HStack {
                            Text("Ändra lösenord")
                                .foregroundColor(.white)
                                .customFont(.title3)
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .navigationBarBackButtonHidden(true)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    CustomBackButton()
                }
            })
        }
    }
}

struct ChangeProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ChangeProfileView()
    }
}

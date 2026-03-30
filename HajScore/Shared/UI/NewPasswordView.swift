//
//  NewPasswordView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-21.
//

import SwiftUI

struct NewPasswordView: View {
    @StateObject var viewModel = SignInViewModel()
    @State var showSuccess = false
    @State var showError = false
    var body: some View {
        ZStack {
            Color("Color").edgesIgnoringSafeArea(.all)
            VStack {
                Text("Ange din mail för att ändra ditt lösenord. Om du angett korrekt mail ska du få ett mail med vidare instruktioner på hur du ändrar ditt lösenord.")
                    .foregroundColor(.white)
                    .customFont(.headline)
                    .padding()
                  
                TextField("Email Address", text: $viewModel.email)
                    .customTextField(image: Image(systemName: "lock"))
                    .foregroundColor(.black)
                .padding(.bottom, 50)
                Button {
                    if viewModel.email.count > 5 {
                        viewModel.newpassword(email: viewModel.email)
                        self.showSuccess = true
                    } else {
                        self.showError = true
                    }
                } label: {
                    ZStack {
                        Rectangle()
                            .foregroundColor(.white)
                            .shadow(radius: 10)
                            .frame(maxWidth: .infinity, maxHeight: 80)
                            .cornerRadius(20)
                        Text("Ändra ditt lösenord")
                            .customFont(.headline)
                            .foregroundColor(.black)
                    }
                    .padding()
                }
            }
        }
        .alert("Ett mail har skickats till \(viewModel.email) om den mailen var kopplat till ett konto. Där kan du nu ändra ditt lösenord.", isPresented: $showSuccess) {}
        .alert("Mailen du angett är felformulerad eller är inte kopplad till ett konto, vänligen försök igen.", isPresented: $showError) {}
    }
}

struct NewPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        NewPasswordView()
    }
}

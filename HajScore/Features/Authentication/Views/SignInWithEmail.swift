//
//  SignInWithEmail.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-15.
//

import SwiftUI

struct SignInWithEmail: View {
    
    @ObservedObject var viewModel = SignInWithEmailViewViewModel()
    @Binding var showSignInView: Bool
    
    var body: some View {
        VStack {
            TextField("email", text: $viewModel.email)
            SecureField("password", text: $viewModel.password)
            if viewModel.email.count > 5, viewModel.password.count > 5 {
                Button {
                    Task {
                        do {
                            try await viewModel.signIn()
                            showSignInView = false
                            return
                        } catch {
                            AppLogger.auth.error("Email sign-in failed: \(error.localizedDescription, privacy: .public)")
                        }
                    }
                } label: {
                    Text("Sign In")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(height: 55)
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(30)
                        .padding()
                }
            } else {
                Text("Sign In")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(height: 55)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(30)
                    .padding()
                    .opacity(0.3)
                }
        }
    }
}

struct SignInWithEmail_Previews: PreviewProvider {
    static var previews: some View {
        SignInWithEmail(showSignInView: .constant(false))
    }
}

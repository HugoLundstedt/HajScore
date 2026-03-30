//
//  SignInWithEmailView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI

struct SignInWithEmailView: View {
    
    @StateObject var viewModel = SignInWithEmailViewViewModel()
    @Binding var showSignInView: Bool
    
    var body: some View {
            VStack {
                TextField("Email", text: $viewModel.email)
                    .padding()
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(10)
                    .padding(.horizontal)

                TextField("Password", text: $viewModel.password)
                    .padding()
                    .background(Color.gray.opacity(0.4))
                    .cornerRadius(10)
                    .padding(.horizontal)
                if viewModel.email.count > 5, viewModel.password.count > 5 {
                    Button {
                        Task {
                            do {
                                try await viewModel.signUpUser()
                                showSignInView = false
                                return
                            } catch {
                                AppLogger.auth.error("Email sign-up failed: \(error.localizedDescription, privacy: .public)")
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
                    NavigationLink("already have an account?", destination: SignInWithEmail(showSignInView: $showSignInView))
            }
            .navigationTitle("Sign up with email")
    }
}

struct SignInWithEmailView_Previews: PreviewProvider {
    static var previews: some View {
        SignInWithEmailView(showSignInView: .constant(false))
    }
}

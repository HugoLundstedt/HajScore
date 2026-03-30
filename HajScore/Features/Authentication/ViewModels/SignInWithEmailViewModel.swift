//
//  SignInWithEmailViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import Foundation

@MainActor
final class SignInWithEmailViewViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    
    func signUpUser() async throws {
        guard !email.isEmpty, !password.isEmpty else {
            AppLogger.auth.debug("Sign up blocked: missing email/password")
            return
        }
        let authDataResult = try await AuthenticationManager.shared.createUser(email: email, password: password)
        let user = DBUser(auth: authDataResult)
        try await UserManager.shared.createNewUser(user: user)
    }
    
    func signIn() async throws {
        guard !email.isEmpty, !password.isEmpty else {
            AppLogger.auth.debug("Sign in blocked: missing email/password")
            return
        }
        try await AuthenticationManager.shared.signInUser(email: email, password: password)
    }
}

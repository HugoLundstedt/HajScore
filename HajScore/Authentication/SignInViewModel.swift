//
//  SignInViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI
import FirebaseAuth

@MainActor
final class SignInViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    @Published var loading = false
    
    
    func signInApple() async throws {
        let helper = SignInAppleHelper()
        let tokens = try await helper.startSignInWithAppleFlow()
        let authDataResult = try await AuthenticationManager.shared.signInWithApple(tokens: tokens)
        let alreadyExistingUser = try await UserManager.shared.getUsersByIdForAuth(Id: authDataResult.uid)
        if alreadyExistingUser == 0 {
            let user = DBUser(auth: authDataResult)
            try await UserManager.shared.createNewUser(user: user)
        }
    }
    
    func signUpUser() async throws {
        guard !email.isEmpty, !password.isEmpty else {
            throw UserError.failedUpload
            }
        self.loading = true
        let authDataResult = try await AuthenticationManager.shared.createUser(email: email, password: password)
        let user = DBUser(auth: authDataResult)
        try await UserManager.shared.createNewUser(user: user)
        try await Auth.auth().currentUser?.sendEmailVerification()
        self.loading = false
    }
    
    func signIn() async throws {
        guard !email.isEmpty, !password.isEmpty else {
            throw UserError.failedUpload
    }
        self.loading = true
        try await AuthenticationManager.shared.signInUser(email: email, password: password)
        self.loading = false
    }
    func newpassword(email: String) {
        Task {
            try await AuthenticationManager.shared.resetPassword(email: email)
        }
    }
}

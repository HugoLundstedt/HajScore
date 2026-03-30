//
//  AuthenticationManager.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import Foundation
import FirebaseAuth

struct AuthDataResultModel {
    let uid: String
    let email: String?
    
    init(user: User) {
        self.uid = user.uid
        self.email = user.email
    }
}


enum AuthProviderOption: String {
    case email = "password"
    case apple = "apple.com"
}

final class AuthenticationManager {
    
    static let shared = AuthenticationManager()
        private init() { }
    
    func getAuthenticatedUser() throws -> AuthDataResultModel {
            guard let user = Auth.auth().currentUser else {
                throw URLError(.badServerResponse)
            }
            return AuthDataResultModel(user: user)
    }
    func deleteUser() async throws {
        try await Auth.auth().currentUser?.delete()
    }
    
    func getProviders() throws -> [AuthProviderOption] {
            guard let providerData = Auth.auth().currentUser?.providerData else {
                throw URLError(.badServerResponse)
            }
            
            var providers: [AuthProviderOption] = []
            for provider in providerData {
                if let option = AuthProviderOption(rawValue: provider.providerID) {
                    providers.append(option)
                } else {
                    assertionFailure("Provider option not found: \(provider.providerID)")
                }
            }
            return providers
        }
    
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
    func resetPassword(email: String) async throws {
            try await Auth.auth().sendPasswordReset(withEmail: email)
    }
    func sendVerification() async throws {
        try await Auth.auth().currentUser?.sendEmailVerification()
    }
}

extension AuthenticationManager {
    
    @discardableResult
    func createUser(email: String, password: String) async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().createUser(withEmail: email, password: password)
        return AuthDataResultModel(user: authDataResult.user)
    }
    
    @discardableResult
    func signInUser(email: String, password: String) async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().signIn(withEmail: email, password: password)
        return AuthDataResultModel(user: authDataResult.user)
    }
    
    @discardableResult
        func signInWithApple(tokens: SignInWithAppleResult) async throws -> AuthDataResultModel {
            let credential = OAuthProvider.credential(withProviderID: AuthProviderOption.apple.rawValue, idToken: tokens.token, rawNonce: tokens.nonce)
            return try await signIn(credential: credential)
        }
    func signIn(credential: AuthCredential) async throws -> AuthDataResultModel {
        let authDataResult = try await Auth.auth().signIn(with: credential)
        return AuthDataResultModel(user: authDataResult.user)
    }
}

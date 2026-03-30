//
//  UserProfileViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import Foundation
import Combine
import PhotosUI
import SwiftUI
import RevenueCat
import FirebaseAuth

@MainActor
final class ProfileViewModel: ObservableObject {
    
    @Published var user: DBUser? = nil
    @Published var born: Int = 2022
    @Published var name: String = ""
    @Published var userposition: Int = 1956
    @Published var amountFollowing = 0
    @Published var position = "520/100234"
    @Published var loading = false
    @Published var isEmailVerified = true
    @Published var currentUser: CustomerInfo? = nil

    private var cancellables = Set<AnyCancellable>()

    init() {
        AppSessionStore.shared.$dbUser
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.user = $0 }
            .store(in: &cancellables)
        AppSessionStore.shared.$revenueCatInfo
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.currentUser = $0 }
            .store(in: &cancellables)
    }

    /// Synkar session (Firestore-lyssnare). Undviker extra `getUser` om redan startad.
    func loadCurrentUser() async throws {
        let authDataResult = try AuthenticationManager.shared.getAuthenticatedUser()
        await AppSessionStore.shared.ensureStarted(uid: authDataResult.uid)
    }

    func getPosition() async throws {
        guard let user else { return }
        self.loading = true
        self.position = try await UserManager.shared.getUserPosition(userid: user.userid)
        self.loading = false
    }
    
    func addUserBorn() async throws {
        try await loadCurrentUser()
        guard let user else { return }
        self.loading = true
        try await UserManager.shared.addUserAge(userid: user.userid, born: born)
        self.loading = false
    }
    
    func addUserName() async throws {
        try await loadCurrentUser()
        guard let user else {
            AppLogger.general.debug("addUserName aborted: no user loaded")
            return
        }
        self.loading = true
        try await UserManager.shared.addUserName(userid: user.userid, name: name)
        self.loading = false
    }
    func saveProfileImage(item: PhotosPickerItem) async throws {
        try await loadCurrentUser()
        guard let user else { return }
        self.loading = true
        guard let data = try await item.loadTransferable(type: Data.self) else { return }
        let (path, _) = try await StorageManager.shared.saveProfileImage(data: data, userId: user.userid)
        let url = try await StorageManager.shared.getUrlForVideo(path: path)
        try await UserManager.shared.updateUserProfileImagePath(userId: user.userid, path: path, url: url.absoluteString)
        self.loading = false
    }
    func fetchFollowers() {
        guard let user else { return }
        Task {
            self.amountFollowing = try await UserManager.shared.getAmountFollowing(userid: user.userid)
        }
    }
    func signOut() async throws {
        AppSessionStore.shared.stop()
        try AuthenticationManager.shared.signOut()
        _ = try await Purchases.shared.logOut()
    }
    func deleteUser() {
        Task {
            do {
                try await loadCurrentUser()
                guard let user else { return }
                AppLogger.general.debug("Starting delete user flow")
                try await UserManager.shared.deleteUserAccountData(userID: user.userid)
                AppSessionStore.shared.stop()
                try await AuthenticationManager.shared.deleteUser()
                try await Purchases.shared.logOut()
                AppLogger.general.debug("Delete user flow completed")
            } catch {
                AppLogger.general.error("Delete user failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }
    func fetchUserInfo() {
        Task {
            await AppSessionStore.shared.refreshRevenueCatIfNeeded(minInterval: 0)
        }
    }
    func checkIfUserIsVerified() {
        Task {
            try await Auth.auth().currentUser?.reload()
            if Auth.auth().currentUser!.isEmailVerified == true {
                self.isEmailVerified = true
            } else {
                self.isEmailVerified = false
            }
        }
    }
    func sendEmail() {
        Task {
            try await Auth.auth().currentUser?.sendEmailVerification()
        }
    }
}

//
//  UserProfileViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import Foundation
import PhotosUI
import SwiftUI
import RevenueCat
import Firebase

@MainActor
final class ProfileViewModel: ObservableObject {
    
    @Published private(set) var user: DBUser? = nil
    @Published var born: Int = 2022
    @Published var name: String = ""
    @Published var userposition: Int = 1956
    @Published var amountFollowing = 0
    @Published var position = "520/100234"
    @Published var loading = false
    @Published var isEmailVerified = true
    @Published var currentUser: CustomerInfo? = nil
    
    func loadCurrentUser() async throws {
        let authDataResult = try AuthenticationManager.shared.getAuthenticatedUser()
        self.user = try await UserManager.shared.getUser(userid: authDataResult.uid)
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
        self.user = try await UserManager.shared.getUser(userid: user.userid)
        self.loading = false
    }
    
    func addUserName() async throws {
        try await loadCurrentUser()
        guard let user else {
            print("No user")
            return
        }
        print(name)
        self.loading = true
        try await UserManager.shared.addUserName(userid: user.userid, name: name)
        self.user = try await UserManager.shared.getUser(userid: user.userid)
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
    func signOut() throws {
            try AuthenticationManager.shared.signOut()
    }
    func deleteUser() {
        Task {
            try await loadCurrentUser()
            guard let user else { return }
            print("Starting")
            let videos = try await UserManager.shared.getAllUserCompletedChallanges(userid: user.userid)
            for video in videos {
                if videos.isEmpty { break }
                let challange = video.videoPath.components(separatedBy: "/")
                print(challange[0])
                try await StorageManager.shared.removeVideo(path: video.videoName, videoName: challange[0])
                try await UserManager.shared.removeVideoReference(userid: user.userid, challangeID: challange[0])
                print("Removed 1")
            }
            print("Out")
            if user.profileImagePath != nil {

                try await StorageManager.shared.removeImage(userid: user.userid, path: user.profileImagePath!)
            }
            print("3")
            try await UserManager.shared.deleteUserFirestore(userID: user.userid)
            print("4")
            try await AuthenticationManager.shared.deleteUser()
            print("Done")
        }
    }
    func fetchUserInfo() {
        Task {
            self.currentUser = try? await Purchases.shared.customerInfo()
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

//
//  ListOfFollowingUsersViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation

@MainActor
final class ListOfFollowingUsersViewModel: ObservableObject {
    @Published var followedUsers: [DBUser] = []
    @Published var showError = false
    
    func fetchFollowedUsers() {
        Task {
            do {
                let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
                let followedUserIds = try await UserManager.shared.getFriendsList(userid: authModel.uid)
                let ids = followedUserIds.map(\.friendUserId)
                self.followedUsers = try await UserManager.shared.getUsersByIds(ids)
            } catch {
                self.showError = true
            }

        }
    }
}

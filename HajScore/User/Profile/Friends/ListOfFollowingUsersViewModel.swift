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
                self.followedUsers = []
                let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
                let followedUserIds = try await UserManager.shared.getFriendsList(userid: authModel.uid)
                var localArray: [DBUser] = []
                for followedUserId in followedUserIds {
                    localArray.append(contentsOf: try await UserManager.shared.getUsersById(Id: followedUserId.friendUserId))
                }
                self.followedUsers.append(contentsOf: localArray)
            } catch {
                self.showError = true
            }

        }
    }
}

//
//  AddingFriendsViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation

@MainActor
final class AddingFriendsViewModel: ObservableObject {
    @Published var searchedUsers: [DBUser] = []
    @Published var showError = false
    @Published var loading = false
    @Published var noUsers = false
    
    func fetchusers(name: String) {
        Task {
            do {
                self.loading = true
                self.searchedUsers = []
                let search = try await UserManager.shared.getUsersBySearch(name: name)
                self.searchedUsers.append(contentsOf: search)
                if searchedUsers.isEmpty {
                    self.noUsers = true
                }
                self.loading = false
            } catch {
                self.showError = true
                self.loading = false
            }

        }
    }
}

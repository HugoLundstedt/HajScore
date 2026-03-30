//
//  LeaderboardProfileViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation

@MainActor
final class LeaderboardProfileViewModel: ObservableObject {
    
    @Published var completedChallanges: [Challanges] = []
    @Published var completedMilestones: [Milestone] = []
    @Published var url: URL? = nil
    @Published var showButton = false
    @Published var showError = false
    
    func getcompletedChallanges(userid: String) {
        
        Task {
            do {
                let completedChallanges = try await UserManager.shared.getAllUserCompletedChallanges(userid: userid)
                var localArray: [Challanges] = []
                for completedChallange in completedChallanges {
                    let challange = ChallangesDatabase.challanges.filter { challange in
                        return challange.id == completedChallange.id
                    }
                    localArray.append(contentsOf: challange)
                }
                self.completedChallanges = localArray
            } catch {
                self.showError = true
            }
        }
    }
    
    func getcompletedMilestones(userid: String) {
        
        Task {
            do {
                let completedMilestones = try await UserManager.shared.getUserCompletedMilestones(userId: userid)
                var localArray: [Milestone] = []
                for completedMilestone in completedMilestones {
                    let milestone = MilestonesDatabase.milestones.filter { milestone in
                        return milestone.id == completedMilestone.id
                    }
                    localArray.append(contentsOf: milestone)
                }
                self.completedMilestones = localArray
            } catch {
                self.showError = true
            }

        }
    }
    
    func addFriend(friendUserid: String) {
        Task {
            do {
                let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
                
                try await UserManager.shared.addFriend(userid: authModel.uid, frienduserid: friendUserid)
            } catch {
                self.showError = true
            }
        }
    }
    func checkForAlreadyFollow(friendUserId: String) {
        Task {
            do {
                let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
                let following = try await UserManager.shared.getFriendsList(userid: authModel.uid)
                if following.contains(where: { $0.friendUserId == friendUserId }) {
                    self.showButton = false
                } else {
                    self.showButton = true
                }
            } catch {
                self.showError = true
            }
        }
    }
    func removeFollow(frienduserId: String) {
        Task {
            do {
                let authModel = try AuthenticationManager.shared.getAuthenticatedUser()
                try await UserManager.shared.removeFriend(userid: authModel.uid, friendUserId: frienduserId)
            } catch {
                self.showError = true
            }
        }
    }
}

//
//  MilestonesViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation
import RevenueCat

@MainActor
final class MilestonesViewModel: ObservableObject {
    
    @Published var amountCompleted: Int = 0
    @Published var showCompletion: Bool = false
    @Published var showError: Bool = false
    @Published var currentUser: CustomerInfo? = nil
    
    func getMilestoneCompletion(milestone: String) {
        Task {
            do {
                let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                
                self.amountCompleted = try await UserManager.shared.getUserMilestoneCompletion(milestone: milestone, userid: authResult.uid)


            } catch {
                self.showError.toggle()
            }
        }
    }
    func getTrim(challangesCompleted: Int, challangesneeded: Int) -> CGFloat {
        return CGFloat(challangesCompleted / challangesneeded)
    }
    
    func isCompleted(challangesRequired: Int, milestoneID: String, reward: String) {
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            let milestoneCompletion = try await UserManager.shared.getUserCompletedMilestones(userId: authResult.uid)
            let alreadyCompletedMilestones = milestoneCompletion.contains { milestone in
                milestone.id == milestoneID
            }
            if amountCompleted == challangesRequired, alreadyCompletedMilestones == false {
                try await UserManager.shared.addUserCompletedMilestone(userid: authResult.uid, milestoneID: milestoneID, milestoneReward: reward)
                SoundManager.shared.playCompletedSound()
                self.showCompletion.toggle()
            }
        }
    }
    func fetchUserInfo() {
        Task { await syncSubscriptionFromSession() }
    }

    func syncSubscriptionFromSession() async {
        await AppSessionStore.shared.refreshRevenueCatIfNeeded()
        self.currentUser = AppSessionStore.shared.revenueCatInfo
    }

}

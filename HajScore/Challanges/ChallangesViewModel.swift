//
//  ChallangesViewModel.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-20.
//

import Foundation
import RevenueCat

@MainActor
final class ChallangesViewModel: ObservableObject {
    
    @Published private(set) var completedChallanges: [Challanges] = []
    @Published private(set) var unCompletedChallanges: [Challanges] = []
    @Published var showError = false
    @Published var currentUser: CustomerInfo? = nil
    @Published var isLoading = false
    @Published var canWatch = false
    
    func getcompletedChallanges(category: String, difficulty: String) {
        
        Task {
            do {
                self.isLoading = true
                let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                let completedChallanges = try await UserManager.shared.getAllUserCompletedChallanges(userid: authResult.uid)
                var localArray: [Challanges] = []
                for completedChallange in completedChallanges {
                    let challange = ChallangesDatabase.challanges.filter { challange in
                        return challange.id == completedChallange.id && challange.category == category && challange.difficulty == difficulty
                    }
                    localArray.append(contentsOf: challange)
                }
                var Challanges = ChallangesDatabase.challanges.filter { challange in
                    return challange.category == category && challange.difficulty == difficulty
                }
                for challange in localArray {
                    if let ix = Challanges.firstIndex(of: challange) {
                        Challanges.remove(at: ix)
                    }
                }
                self.unCompletedChallanges = Challanges
                self.completedChallanges = localArray
                self.isLoading = false
            } catch {
                self.showError = true
            }
        }
    }
    func fetchUserInfo() {
        Task {
            self.currentUser = try? await Purchases.shared.customerInfo()
        }
    }
    func addPointsForAd(reward: Int) {
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            try await UserManager.shared.addUserpoints(userid: authResult.uid, points: reward)
        }
    }
    func lastWatchedVideo() {
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            try await UserManager.shared.updateLastWatchedAd(userid: authResult.uid)
        }
    }
    func testIfUserCanWatch() {
        Task {
            let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
            self.canWatch = try await UserManager.shared.canWatchVideo(userid: authResult.uid)
        }
    }
}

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
    
    func getcompletedChallanges(category: String, difficulty: String) {
        
        Task {
            do {
                self.isLoading = true
                defer { self.isLoading = false }

                let authResult = try AuthenticationManager.shared.getAuthenticatedUser()
                let completedChallanges = try await UserManager.shared.getAllUserCompletedChallanges(userid: authResult.uid)

                let completedIds = Set(completedChallanges.map(\.id))
                let allInCategory = ChallangesDatabase.challanges.filter { challange in
                    challange.category == category && challange.difficulty == difficulty
                }

                self.completedChallanges = allInCategory.filter { completedIds.contains($0.id) }
                self.unCompletedChallanges = allInCategory.filter { !completedIds.contains($0.id) }
            } catch {
                self.showError = true
            }
        }
    }

    func fetchUserInfo() {
        Task { await syncSubscriptionFromSession() }
    }

    /// Använd i stället för direkta `Purchases.shared.customerInfo()`-anrop; respekterar cache i `AppSessionStore`.
    func syncSubscriptionFromSession() async {
        await AppSessionStore.shared.refreshRevenueCatIfNeeded()
        self.currentUser = AppSessionStore.shared.revenueCatInfo
    }
}

typealias ChallengesViewModel = ChallangesViewModel

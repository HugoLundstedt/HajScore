//
//  TabBarView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI
import RevenueCat

@MainActor
final class TabBarViewModel: ObservableObject {
    @Published var userHasName: Bool = true

    func testUser() {
        Task {
            let authresult = try AuthenticationManager.shared.getAuthenticatedUser()
            await AppSessionStore.shared.ensureStarted(uid: authresult.uid)
            if AppSessionStore.shared.dbUser?.name == nil {
                self.userHasName = false
            }
        }
    }

    /// Synkar RevenueCat utan att blockera UI — nätverks/SDK-anrop kan annars hänga och låsa hela skärmen.
    func revenueCatLoad() {
        guard let authUser = try? AuthenticationManager.shared.getAuthenticatedUser() else { return }
        Task { @MainActor in
            do {
                _ = try await Purchases.shared.logIn(authUser.uid)
                let customerInfo = try await Purchases.shared.customerInfo()
                AppSessionStore.shared.updateRevenueCat(customerInfo)
                AppLogger.iap.debug("RevenueCat customerInfo loaded: \(customerInfo.description, privacy: .private)")
            } catch {
                AppLogger.iap.error("RevenueCat sync failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }
}

struct TabBarView: View {
    
    @StateObject var viewModel = TabBarViewModel()
    @Binding var showSignInView: Bool
    @Binding var selectedTab: String
    @Binding var showStartUpView: Bool
    @Binding var showBar: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            if selectedTab == "soccerball.circle" {
                ChallangesView(showBar: $showBar)
            }
            if selectedTab == "trophy" {
                LeaderboardView(age: 2006, showBar: $showBar)
            }
            if selectedTab == "medal" {
                MilestonesView()
            }
            if selectedTab == "person" {
                ProfileView(showSignInView: $showSignInView, showBar: $showBar)
            }
            
            if showBar {
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
        .onAppear {
            viewModel.testUser()
            viewModel.revenueCatLoad()
        }
        .onChange(of: viewModel.userHasName) { hasName in
            if hasName == false {
                showStartUpView = true
            }
        }
    }
}

struct TabBarView_Previews: PreviewProvider {
    static var previews: some View {
        TabBarView(showSignInView: .constant(false), selectedTab: .constant("person"), showStartUpView: .constant(false), showBar: .constant(false))
    }
}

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
    @Published var loadingForConfig = false
    func testUser() {
        Task {
            let authresult = try AuthenticationManager.shared.getAuthenticatedUser()
            if try await UserManager.shared.getUser(userid: authresult.uid).name == nil {
                self.userHasName = false
            }
        }
    }
    func revenueCatLoad() {
        let authUser = try? AuthenticationManager.shared.getAuthenticatedUser()
        loadingForConfig = true
        if authUser?.uid != nil {
            print("UID:")
            print(authUser!.uid)
            print("Loading")
            Purchases.logLevel = .debug
            Purchases.configure(withAPIKey: "appl_rRcRYZOwJGtgCPojJkWjIrcphcW", appUserID: authUser!.uid)
            Task {
                let customerInfo = try await Purchases.shared.customerInfo()
                print("RC:")
                print(customerInfo.description)
            }
            loadingForConfig = false
            print("Done")
        }
    }
}

struct TabBarView: View {
    
    @StateObject var viewModel = TabBarViewModel()
    @Binding var showSignInView: Bool
    @Binding var selectedTab: String
    @Binding var showStartUpView: Bool
    @Binding var showBar: Bool
    @State var loading = false

    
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
        .onChange(of: viewModel.userHasName) { _ in
            showStartUpView = true
        }
        .onChange(of: viewModel.loadingForConfig) { _ in
            loading = true
        }
        .overlay {
            if loading == true {
                ZStack {
                    Color("Color").edgesIgnoringSafeArea(.all)
                    ProgressView()
                }
            }
        }
    }
}

struct TabBarView_Previews: PreviewProvider {
    static var previews: some View {
        TabBarView(showSignInView: .constant(false), selectedTab: .constant("person"), showStartUpView: .constant(false), showBar: .constant(false))
    }
}

//
//  RootView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI
import UserNotifications

struct RootView: View {
    
    @State private var showSignInView: Bool = false
    @State private var showStartUpView: Bool = false
    @State private var showTutorial: Bool = false
    @State var selectedTab: String = "soccerball.circle"
    @State var showBar: Bool = true
    @State var loadingForConfig = false
    
    var body: some View {
        ZStack {
            if loadingForConfig {
                ZStack {
                    Color("Color").edgesIgnoringSafeArea(.all)
                    ProgressView()
                }
            }
            if !showSignInView {
                TabBarView(showSignInView: $showSignInView, selectedTab: $selectedTab, showStartUpView: $showStartUpView, showBar: $showBar)
            }
        }
        .onAppear {
            let authUser = try? AuthenticationManager.shared.getAuthenticatedUser()
            self.showSignInView = authUser == nil
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
                if success {
                    print("All set!")
                } else if let error = error {
                    print(error.localizedDescription)
                }
            }
            UIApplication.shared.applicationIconBadgeNumber = 0
           // UserManager.shared.scheduleNotification()
        }
        .fullScreenCover(isPresented: $showSignInView) {
            NavigationStack {
                SigningIn(showStartUpView: $showStartUpView, showSignInView: $showSignInView)
                    .preferredColorScheme(.dark)
            }
        }
        .fullScreenCover(isPresented: $showStartUpView) {
            ExplenationViews(showStartUpView: $showStartUpView, showTutorial: $showTutorial)
        }
        .fullScreenCover(isPresented: $showTutorial) {
            TutorialViews(showTutorial: $showTutorial)
        }
    }
}

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
    }
}

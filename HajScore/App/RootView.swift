//
//  RootView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI
import UserNotifications
import FirebaseAuth

struct RootView: View {
    
    @State private var showSignInView: Bool = false
    @State private var showStartUpView: Bool = false
    @State private var showTutorial: Bool = false
    @State var selectedTab: String = "soccerball.circle"
    @State var showBar: Bool = true

    var body: some View {
        ZStack {
            if !showSignInView {
                TabBarView(showSignInView: $showSignInView, selectedTab: $selectedTab, showStartUpView: $showStartUpView, showBar: $showBar)
            }
        }
        .onAppear {
            let authUser = try? AuthenticationManager.shared.getAuthenticatedUser()
            self.showSignInView = authUser == nil
            if let uid = Auth.auth().currentUser?.uid {
                Task { await AppSessionStore.shared.ensureStarted(uid: uid) }
            }
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
                if success {
                    AppLogger.notifications.debug("Notifications authorization granted")
                } else if let error = error {
                    AppLogger.notifications.error("Notifications authorization failed: \(error.localizedDescription, privacy: .public)")
                }
            }
            UIApplication.shared.applicationIconBadgeNumber = 0
           // UserManager.shared.scheduleNotification()
        }
        .onChange(of: showSignInView) { isShowingSignIn in
            if !isShowingSignIn, let uid = Auth.auth().currentUser?.uid {
                Task { await AppSessionStore.shared.ensureStarted(uid: uid) }
            }
            if isShowingSignIn {
                AppSessionStore.shared.stop()
            }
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

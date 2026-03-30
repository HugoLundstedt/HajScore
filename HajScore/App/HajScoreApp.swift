//
//  HajScoreApp.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-06-12.
//

import SwiftUI
import Firebase
import FirebaseFirestore
import RevenueCat

@main
struct HajScoreApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        configureFirestorePersistence()
        Purchases.logLevel = .debug
        let apiKey = "appl_rRcRYZOwJGtgCPojJkWjIrcphcW"
        if let user = try? AuthenticationManager.shared.getAuthenticatedUser() {
            Purchases.configure(withAPIKey: apiKey, appUserID: user.uid)
        } else {
            Purchases.configure(withAPIKey: apiKey)
        }
        return true
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        
    }

    /// Måste köras innan första Firestore-anrop (standard är redan persistens på iOS; vi sätter explicit cache-storlek).
    private func configureFirestorePersistence() {
        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings(sizeBytes: NSNumber(value: 100 * 1024 * 1024))
        Firestore.firestore().settings = settings
    }
}

//
//  Boxing_footwork_AppApp.swift
//  Boxing footwork App
//
//  Created by Timur on 12.11.2024.
//

import SwiftUI
import RevenueCat
import FirebaseCore
import SuperwallKit

@main
struct Boxing_footwork_AppApp: App {
    @StateObject private var dataManager = DataManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @StateObject private var themeManager = ThemeManager.shared
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            if !dataManager.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(dataManager)
                    .environmentObject(themeManager)
                    .preferredColorScheme(.dark)
            } else {
                MainTabView()
                    .onAppear {
                        notificationManager.checkNotificationStatus()
                        notificationManager.scheduleNotifications()
                    }
                    .environmentObject(subscriptionManager)
                    .environmentObject(themeManager)
                    .preferredColorScheme(.dark)

            }
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        Purchases.configure(withAPIKey: "appl_SpyWoAygZjSpLcjWZMWWLNCiBfx")
        FirebaseApp.configure()
        Superwall.configure(apiKey: "pk_8e0bb9af1b4130250cc7f871b24cc609e0cf255115d3382d")
        #if DEBUG
        //Purchases.logLevel = .debug
        #endif
        
        return true
    }
}

import SwiftUI
import SuperwallKit

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var hasTriggeredInitialPaywall = false
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @EnvironmentObject private var themeManager: ThemeManager

    var body: some View {
        TabView(selection: $selectedTab) {
            MainView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            StatisticsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Stats")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
                .tag(2)
        }
        .accentColor(themeManager.colors.foreground)
        .tint(themeManager.colors.foreground)
        .background(themeManager.colors.background)
        .environmentObject(subscriptionManager)
        .onAppear {
            checkAndShowInitialPaywall()
        }
        .onChange(of: selectedTab) { _ in
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    private func checkAndShowInitialPaywall() {
        // Only check once per MainTabView instance
        guard !hasTriggeredInitialPaywall else { return }
        hasTriggeredInitialPaywall = true
        
        // Check if user needs to see the paywall
        if subscriptionManager.shouldShowPaywall() {
            // Small delay to ensure UI is fully loaded
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                Superwall.shared.register(event: "campaign_trigger")
            }
        }
    }
}

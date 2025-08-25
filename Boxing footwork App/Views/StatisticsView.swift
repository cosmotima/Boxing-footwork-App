import SwiftUI

struct StatisticsView: View {
    @State private var selectedTab = 0
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Title
                Text("Dashboard")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(themeManager.colors.foreground)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top)
                
                // Tab Switcher
                HStack(spacing: 0) {
                    TabButton(title: "STATS", isSelected: selectedTab == 0) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedTab = 0
                        }
                    }
                    TabButton(title: "HISTORY", isSelected: selectedTab == 1) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedTab = 1
                        }
                    }
                }
                .background(themeManager.colors.secondary)
                .cornerRadius(20)
                .padding(.horizontal)
                
                // Content with transition
                if selectedTab == 0 {
                    StatsView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .leading),
                            removal: .move(edge: .trailing)
                        ))
                } else {
                    HistoryView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                }
                
                Spacer()
            }
        }
        .background(themeManager.colors.background.edgesIgnoringSafeArea(.all))
        .onAppear {
            if !UserDefaults.standard.bool(forKey: "hasRequestedNotifications") {
                notificationManager.requestNotifications()
                UserDefaults.standard.set(true, forKey: "hasRequestedNotifications")
            }
        }
    }
}

struct TabButton: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? themeManager.colors.foreground : themeManager.colors.foreground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .background(isSelected ? themeManager.colors.secondary : Color(white: 0.3))
    }
}

import SwiftUI

struct ConsistencyView: View {
    let regularityStats: WorkoutHistoryManager.RegularityStats
    @EnvironmentObject var themeManager: ThemeManager

    @State private var progressAnimation: Double = 0
    @State private var showingInfo = false
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Consistency")
                    .foregroundColor(themeManager.colors.accent)
                    .padding(.vertical)
                
                Button(action: { showingInfo = true }) {
                    Image(systemName: "info.circle")
                        .foregroundColor(themeManager.colors.accent)
                }
            }
            
            ZStack {
                // Background Circle
                Circle()
                    .stroke(themeManager.colors.secondAccent, lineWidth: 25)
                    .frame(width: 280, height: 280)
                
                // Progress Circle
                Circle()
                    .trim(from: 0, to: progressAnimation)
                    .stroke(
                        regularityStats.colorIndicator,
                        style: StrokeStyle(
                            lineWidth: 25,
                            lineCap: .round
                        )
                    )
                    .frame(width: 280, height: 280)
                    .rotationEffect(.degrees(-90))
                
                // Progress Indicator
                Circle()
                    .fill(regularityStats.colorIndicator)
                    .frame(width: 12, height: 12)
                    .offset(y: -140)
                    .rotationEffect(.degrees(360 * progressAnimation))
                
                // Central Text
                VStack(spacing: 12) {
                    Text("\(Int(regularityStats.percentage))%")
                        .font(.system(size: 64, weight: .bold))
                    
                    Text("\(regularityStats.completedWorkouts)/\(regularityStats.maxPossibleWorkouts) workouts")
                        .font(.system(size: 17))
                        .foregroundColor(themeManager.colors.accent)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                progressAnimation = regularityStats.percentage / 100
            }
        }
        .sheet(isPresented: $showingInfo) {
            StatsInfoSheet()
        }
    }
    
    private func showConsistencyInfo() {
        // TODO: Show info about regularity rate calculation
    }
}

struct StatsView: View {
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Consistency with Regularity Rate
                ConsistencyView(regularityStats: historyManager.calculateRegularityRate())
                
                // Stats Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("MY STATS")
                        .foregroundColor(themeManager.colors.accent)
                        .padding(.horizontal)
                    
                    HStack(spacing: 16) {
                        StatCard(
                            title: "ACTIVE\nSTREAK",
                            value: "\(historyManager.currentStreak()) workout\(historyManager.currentStreak() == 1 ? "" : "s")",
                            icon: "flame.fill"
                        )
                        
                        StatCard(
                            title: "LONGEST\nSTREAK",
                            value: "\(historyManager.longestStreak()) workout\(historyManager.longestStreak() == 1 ? "" : "s")",
                            icon: "trophy.fill"
                        )
                    }
                    .padding(.horizontal)
                    
                    HStack(spacing: 16) {
                        StatCard(
                            title: "THIS\nMONTH",
                            value: "\(historyManager.workoutsThisMonth()) workouts",
                            icon: "calendar"
                        )
                        
                        StatCard(
                            title: "THIS\nYEAR",
                            value: "\(historyManager.workoutsThisYear()) workouts",
                            icon: "calendar.badge.clock"
                        )
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
            }
        }
    }
    
}

struct StatCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String
    let value: String
    let icon: String
    
    init(title: String, value: String, icon: String, subtitle: String? = nil) {
        self.title = title
        self.value = value
        self.icon = icon
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(themeManager.colors.accent)
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(themeManager.colors.accent)
                .lineSpacing(4)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(themeManager.colors.secondary)
        .cornerRadius(20)
    }
} 

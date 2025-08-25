import SwiftUI

struct WorkoutCompleteView: View {
    let set: ExerciseSet
    let onComplete: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) var requestReview
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var dataManager = DataManager.shared
    private let analyticsManager = AnalyticsManager.shared

    
    @State private var workoutSaved = false
    @State private var showCustomRating = false
    
    private var streakMessage: String {
        let currentStreak = historyManager.currentStreak()
        let stats = historyManager.calculateRegularityRate()
        
        switch currentStreak {
        case 0:
            return "Great start! Come back tomorrow to start your streak! 💪"
        case 1:
            return "First day of your streak! Return tomorrow to keep it going! 🔥"
        case 2...4:
            return "🔥 \(currentStreak)-day streak! You're building momentum!"
        case 5...6:
            return "Incredible! \(currentStreak)-day streak with \(Int(stats.percentage))% consistency! 🔥"
        default:
            return "Unstoppable! \(currentStreak)-day streak! You're on fire! 🔥"
        }
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Success Icon
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.green)
                    .padding(.top, 40)
                
                // Main Message
                VStack(spacing: 16) {
                    Text("Workout Complete!")
                        .font(.system(size: 32, weight: .bold))
                    
                    Text(streakMessage)
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Workout Info
                VStack(spacing: 8) {
                    Text(set.name)
                        .font(.system(size: 22, weight: .medium))
                    
                    Text("\(set.exerciseIds.count) exercises • \(set.totalTime / 60) minutes")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                
                // Stats
                HStack(spacing: 20) {
                    StatBox(
                        value: "\(historyManager.workoutsThisMonth())",
                        label: "This Month",
                        icon: "calendar"
                    )
                    
                    StatBox(
                        value: "\(historyManager.currentStreak())",
                        label: "Day Streak",
                        icon: "flame.fill"
                    )
                    
                    StatBox(
                        value: "\(Int(historyManager.calculateRegularityRate().percentage))%",
                        label: "Consistency",
                        icon: "chart.line.uptrend.xyaxis"
                    )
                }
                
                VStack(spacing: 16) {
                    // Done Button
                    Button(action: {
                        onComplete()
                        notificationManager.scheduleNotifications()
                        dismiss()
                    }) {
                        Text("Done")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.white)
                            .cornerRadius(30)
                    }
                    
                    // Subtle Review Button
                    Button(action: {
                        requestReview()
                    }) {
                        Text("Your opinion matters! Leave a review ⭐️")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            historyManager.addCompletedWorkout(set)
            workoutSaved = true
            analyticsManager.logEvent(name: "WorkoutCompleteView_appeared", parameters: ["SetName" : set.name, "SetId" : set.id, "CurrentStreak": historyManager.currentStreak(), "Consistency":(Int(historyManager.calculateRegularityRate().percentage))])
            
            // Check if we should show custom rating
            checkForCustomRating()
        }
        .foregroundColor(.white)
        .interactiveDismissDisabled()
        .sheet(isPresented: $showCustomRating) {
            CustomRatingView()
        }
    }
    
    private func checkForCustomRating() {
        let totalWorkouts = historyManager.completedWorkouts.count
        let hasShownCustomRating = dataManager.hasShownCustomReview()
        
        // Show custom rating if:
        // 1. User has completed more than 2 workouts
        // 2. This is exactly after the second workout
        // 3. Haven't shown the custom rating before
        if totalWorkouts >= 2 && !hasShownCustomRating {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                showCustomRating = true
            }
        }
    }
}

struct StatBox: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
            
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(width: 110, height: 110)
        .background(Color(white: 0.1))
        .cornerRadius(20)
    }
} 

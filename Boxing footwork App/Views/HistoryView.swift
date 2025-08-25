import SwiftUI

struct HistoryView: View {
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(historyManager.completedWorkouts) { workout in
                    WorkoutHistoryRow(workout: workout)
                }
            }
            .padding()
        }
        .background(themeManager.colors.background)
    }
}

struct WorkoutHistoryRow: View {
    let workout: CompletedWorkout
    @EnvironmentObject var themeManager: ThemeManager
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        return formatter
    }()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(workout.name.uppercased())
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(themeManager.colors.foreground)
            
            Text("\(workout.exerciseCount) exercises • \(workout.totalTime / 60) minutes • \(workout.difficulty.rawValue.lowercased())")
                .font(.system(size: 14))
                .foregroundColor(themeManager.colors.accent)
            
            Text(dateFormatter.string(from: workout.completedDate))
                .font(.system(size: 14))
                .foregroundColor(themeManager.colors.accent)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(themeManager.colors.secondary)
        .cornerRadius(12)
    }
} 

import SwiftUI

struct ExerciseSetDetailView: View {
    let set: ExerciseSet
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var exerciseTimes: [Int: Int] = [:]
    @State private var showActiveWorkout = false
    @State private var showingSettings = false
    @ObservedObject private var settings = WorkoutSettings.shared
    @EnvironmentObject var themeManager: ThemeManager
    private let analyticsManager = AnalyticsManager.shared
    
    // Computed property to get the total workout time in minutes
    private var totalWorkoutTimeMinutes: Int {
        let totalSeconds = dataManager.calculateTotalWorkoutTime(for: set)
        return totalSeconds / 60
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Header with close button
            HStack {
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(themeManager.colors.foreground)
                }
                
                Spacer()
                
                Text(set.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.colors.foreground)
                
                Spacer()
                
                Button(action: { showingSettings = true }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(themeManager.colors.foreground)
                }
            }
            .padding()
            
            // Content
            VStack(alignment: .center, spacing: 16) {
                // Display dynamically calculated total time based on user's experience level
                Text("\(totalWorkoutTimeMinutes) MINUTES")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(themeManager.colors.accent)
                
                // Display user's experience level
                Text("Adjusted for \(dataManager.userProfile.boxingExperience.rawValue) level")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.colors.accent.opacity(0.8))
                
                Text(set.description)
                    .font(.system(size: 16))
                    .multilineTextAlignment(.center)
                    .foregroundColor(themeManager.colors.foreground)
                    .padding(.horizontal)
            }
            
            // Exercise List
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(dataManager.getExercisesForSet(set)) { exercise in
                        ExerciseRow(
                            exercise: exercise,
                            time: exerciseTimes[exercise.id] ?? dataManager.getAdjustedExerciseTime(for: exercise),
                            onDecrease: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                decreaseTime(for: exercise) },
                            onIncrease: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                increaseTime(for: exercise) }
                        )
                    }
                }
                .padding()
            }
            
            // Start Button
            Button(action: {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showActiveWorkout = true
                analyticsManager.logEvent(name: "StartWorkoutButton_clicked", parameters: ["SetName" : set.name, "SetId" : set.id])
            }) {
                Text("START")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.colors.background)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(themeManager.colors.foreground)
                    .cornerRadius(28)
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .onAppear() {
            // Initialize exercise times with adjusted times based on experience level
            initializeExerciseTimes()
            analyticsManager.logEvent(name: "ExerciseSetDetailView_appears", parameters: ["SetName" : set.name, "SetId" : set.id])
        }
        .background(themeManager.colors.background)
        .sheet(isPresented: $showingSettings) {
            WorkoutSettingsSheet()
        }
        .fullScreenCover(isPresented: $showActiveWorkout) {
            ActiveWorkoutView(
                set: set,
                customExerciseTimes: exerciseTimes,
                onWorkoutComplete: {
                    showActiveWorkout = false
                    dismiss()
                }
            )
        }
    }
    
    private func initializeExerciseTimes() {
        // Initialize exercise times with adjusted times based on experience level
        for exercise in dataManager.getExercisesForSet(set) {
            exerciseTimes[exercise.id] = dataManager.getAdjustedExerciseTime(for: exercise)
        }
    }
    
    private func decreaseTime(for exercise: Exercise) {
        let currentTime = exerciseTimes[exercise.id] ?? dataManager.getAdjustedExerciseTime(for: exercise)
        if currentTime > 15 {
            exerciseTimes[exercise.id] = currentTime - 15
        }
    }
    
    private func increaseTime(for exercise: Exercise) {
        let currentTime = exerciseTimes[exercise.id] ?? dataManager.getAdjustedExerciseTime(for: exercise)
        if currentTime < 360 {
            exerciseTimes[exercise.id] = currentTime + 15
        }
    }
}

//struct ExerciseRow: View {
//    let exercise: Exercise
//    let time: Int
//    let onDecrease: () -> Void
//    let onIncrease: () -> Void
//
//    var body: some View {
//        HStack(spacing: 16) {
//            // Exercise Image
//            AsyncImage(url: URL(string: exercise.photoURL)) { image in
//                image
//                    .resizable()
//                    .aspectRatio(contentMode: .fill)
//            } placeholder: {
//                Circle()
//                    .fill(Color.gray)
//            }
//            .frame(width: 48, height: 48)
//            .clipShape(Circle())
//
//            // Exercise Name
//            Text(exercise.name)
//                .font(.system(size: 16))
//                .foregroundColor(.white)
//
//            Spacer()
//
//            // Time Controls
//            HStack(spacing: 12) {
//                Button(action: onDecrease) {
//                    Image(systemName: "minus")
//                        .foregroundColor(.white)
//                        .frame(width: 32, height: 32)
//                        .background(Color(white: 0.2))
//                        .clipShape(Circle())
//                }
//
//                Text(timeString)
//                    .font(.system(size: 16, weight: .medium))
//                    .foregroundColor(.white)
//                    .frame(width: 56)
//
//                Button(action: onIncrease) {
//                    Image(systemName: "plus")
//                        .foregroundColor(.white)
//                        .frame(width: 32, height: 32)
//                        .background(Color(white: 0.2))
//                        .clipShape(Circle())
//                }
//            }
//        }
//    }
//
//    private var timeString: String {
//        let minutes = time / 60
//        let seconds = time % 60
//        return String(format: "%d:%02d", minutes, seconds)
//    }
//}

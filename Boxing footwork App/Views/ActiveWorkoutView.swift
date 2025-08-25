import SwiftUI
import Combine

struct ActiveWorkoutView: View {
    let set: ExerciseSet
    let customExerciseTimes: [Int: Int]? // Optional custom times from ExerciseSetDetailView
    let onWorkoutComplete: () -> Void
    
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var workoutState = WorkoutStateManager.shared
    @StateObject private var dataManager = DataManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingExerciseDetail = false
    @State private var showingWorkoutComplete = false
    @State private var showingSettings = false
    @State private var timer: AnyCancellable?
    private let analyticsManager = AnalyticsManager.shared
    
    // Use custom exercise times if provided, otherwise fall back to default adjusted times
    private var adjustedExerciseTimes: [Int: Int] {
        customExerciseTimes ?? dataManager.getAdjustedExerciseTimes(for: set)
    }
    
    // Main initializer
    init(set: ExerciseSet, customExerciseTimes: [Int: Int]? = nil, onWorkoutComplete: @escaping () -> Void) {
        self.set = set
        self.customExerciseTimes = customExerciseTimes
        self.onWorkoutComplete = onWorkoutComplete
    }
    
    private var exercises: [Exercise] {
        dataManager.getExercisesForSet(set)
    }
    
    private var currentExercise: Exercise {
        exercises[workoutState.currentExerciseIndex]
    }
    
    private var timeString: String {
        let time = workoutState.isRestPhase ? workoutState.timeRemaining : workoutState.timeRemaining
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var body: some View {
        ZStack {
            themeManager.colors.background.ignoresSafeArea()
            
            WorkoutContentView(
                currentExercise: currentExercise,
                currentExerciseIndex: workoutState.currentExerciseIndex,
                totalExercises: exercises.count,
                timeString: workoutState.isPreparationPhase ? "\(workoutState.preparationTime)" : timeString,
                isTimerPaused: workoutState.isTimerPaused,
                isRestPhase: workoutState.isRestPhase,
                isPreparationPhase: workoutState.isPreparationPhase,
                showingExerciseDetail: $showingExerciseDetail,
                onDismiss: handleDismiss,
                onPrevious: previousExercise,
                onToggleTimer: toggleTimer,
                onNext: nextExercise
            )
        }
        .interactiveDismissDisabled()
        .sheet(isPresented: $showingExerciseDetail) {
            ExerciseDetailView(exercise: currentExercise)
        }
        .onChange(of: showingExerciseDetail) { isShowing in
            if isShowing {
                // Pause timer when showing detail
                workoutState.isTimerPaused = true
            } else {
                // Resume timer when closing detail
                workoutState.isTimerPaused = false
            }
        }
        .sheet(isPresented: $showingSettings) {
            WorkoutSettingsSheet()
        }
        .sheet(isPresented: $showingWorkoutComplete) {
            WorkoutCompleteView(
                set: set,
                onComplete: handleWorkoutComplete
            )
        }
        .onAppear {
            workoutState.startWorkout()
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func handleDismiss() {
        stopTimer()
        workoutState.resetState()
        dismiss()
    }
    
    private func handleWorkoutComplete() {
        analyticsManager.logEvent(name: "WorkoutComplete_handled", parameters: ["SetName" : set.name, "SetId" : set.id])
        stopTimer()
        workoutState.completeWorkout()
        dismiss()
        onWorkoutComplete()
    }
    
    private func toggleTimer() {
        workoutState.isTimerPaused.toggle()
    }
    
    private func nextExercise() {
        if workoutState.currentExerciseIndex < exercises.count - 1 {
            if workoutState.isRestPhase {
                workoutState.isRestPhase = false
                workoutState.timeRemaining = adjustedExerciseTimes[currentExercise.id] ?? currentExercise.defaultTime
            } else {
                workoutState.currentExerciseIndex += 1
                workoutState.isRestPhase = true
                workoutState.timeRemaining = WorkoutSettings.shared.restTime
            }
        } else {
            showWorkoutComplete()
        }
    }
    
    private func previousExercise() {
        if workoutState.currentExerciseIndex > 0 {
            workoutState.isRestPhase = false
            workoutState.currentExerciseIndex -= 1
            workoutState.timeRemaining = adjustedExerciseTimes[currentExercise.id] ?? currentExercise.defaultTime
        }
    }
    
    private func showWorkoutComplete() {
        stopTimer()
        workoutState.isTimerPaused = true
        showingWorkoutComplete = true
    }
    
    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                guard !workoutState.isTimerPaused else { return }
                if workoutState.isPreparationPhase {
                    handlePreparationTimer()
                } else {
                    handleWorkoutTimer()
                }
            }
    }
    
    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    private func handlePreparationTimer() {
        print("⏱️ ActiveWorkoutView: handlePreparationTimer (time: \(workoutState.preparationTime))")
        if workoutState.preparationTime > 0 {
            workoutState.preparationTime -= 1
        } else {
            workoutState.completePreparationPhase()
            workoutState.timeRemaining = adjustedExerciseTimes[currentExercise.id] ?? currentExercise.defaultTime
            SoundPlayer.shared.playSound(named: "exercise-start")
        }
    }
    
    private func handleWorkoutTimer() {
        guard !workoutState.isTimerPaused else { return }
        if workoutState.timeRemaining > 0 {
            workoutState.timeRemaining -= 1
        } else {
            if workoutState.isRestPhase {
                // Rest phase is over, start the next exercise
                workoutState.isRestPhase = false
                workoutState.timeRemaining = adjustedExerciseTimes[currentExercise.id] ?? currentExercise.defaultTime
                SoundPlayer.shared.playSound(named: "exercise-start")
            } else if workoutState.currentExerciseIndex < exercises.count - 1 {
                // Exercise is over, move to next exercise and start rest phase
                workoutState.currentExerciseIndex += 1
                SoundPlayer.shared.playSound(named: "exercise-complete")
                
                // Always enter rest phase after completing an exercise, even before the last one
                workoutState.isRestPhase = true
                workoutState.timeRemaining = WorkoutSettings.shared.restTime
            } else {
                // Last exercise is complete, finish workout
                SoundPlayer.shared.playSound(named: "workout-complete")
                showWorkoutComplete()
            }
        }
    }
}

// Update WorkoutContentView to handle preparation phase
struct WorkoutContentView: View {
    let currentExercise: Exercise
    let currentExerciseIndex: Int
    let totalExercises: Int
    let timeString: String
    let isTimerPaused: Bool
    let isRestPhase: Bool
    let isPreparationPhase: Bool
    @Binding var showingExerciseDetail: Bool
    let onDismiss: () -> Void
    let onPrevious: () -> Void
    let onToggleTimer: () -> Void
    let onNext: () -> Void
    
    @EnvironmentObject var themeManager: ThemeManager
    
    private var isLastExercise: Bool {
        currentExerciseIndex == totalExercises - 1
    }
    
    var body: some View {
        VStack(spacing: 24) {
            // Navigation Bar
            HStack {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                if !isPreparationPhase {
                    Text("\(currentExerciseIndex + 1) of \(totalExercises)")
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Color.clear
                    .frame(width: 24, height: 24)
            }
            .padding()
            
            Spacer()
            
            if isPreparationPhase {
                // Preparation countdown
                VStack(spacing: 24) {
                    Text(timeString)
                        .font(.system(size: 96, weight: .medium))
                        .monospacedDigit()
                    
                    Text("Get Ready!")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(themeManager.colors.accent)
                }
                Spacer()
            } else {
                // Regular workout content
                // ... existing exercise display code ...
                Button(action: { showingExerciseDetail = true }) {
                    VStack(spacing: 16) {
                        if let image = UIImage(named: currentExercise.photoURL) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 280, height: 280)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        } else {
                            Rectangle()
                                .fill(Color.gray)
                                .frame(width: 280, height: 280)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                        HStack {
                            Text(currentExercise.name)
                                .font(.system(size: 24, weight: .bold))
                            Image(systemName: "info.circle")
                                .font(.system(size: 24))
                        }
                        
                    }
                }
                
                Text(isRestPhase ? "REST" : "")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                    .frame(height: 29)
                
                Text(timeString)
                    .font(.system(size: 84, weight: .medium))
                    .monospacedDigit()
                    .foregroundColor(isRestPhase ? .green : .white)
            }
            
            // Control Buttons (show only if not in preparation phase)
            if !isPreparationPhase {
                HStack(spacing: 40) {
                    Button(action: onPrevious) {
                        Image(systemName: "backward.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color(white: 0.2))
                            .clipShape(Circle())
                    }
                    
                    Button(action: onToggleTimer) {
                        Image(systemName: isTimerPaused ? "play.fill" : "pause.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color(white: 0.2))
                            .clipShape(Circle())
                    }
                    
                    Button(action: onNext) {
                        Image(systemName: isLastExercise ? "flag.fill" : "forward.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Color(white: 0.2))
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}


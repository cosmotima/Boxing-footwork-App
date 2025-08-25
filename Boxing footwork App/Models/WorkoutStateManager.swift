import Foundation

class WorkoutStateManager: ObservableObject {
    @Published var isInitialized = false
    @Published var isPreparationPhase = false
    @Published var preparationTime = 5
    @Published var isRestPhase = false
    @Published var timeRemaining: Int = 0
    @Published var isTimerPaused = false
    @Published var currentExerciseIndex = 0
    
    static let shared = WorkoutStateManager()
    
    init() {}
    
    func resetState() {
        isInitialized = false
        isPreparationPhase = false
        preparationTime = WorkoutSettings.shared.preparationTime
        isRestPhase = false
        timeRemaining = 0
        isTimerPaused = false
        currentExerciseIndex = 0
    }
    
    func startWorkout() {
        guard !isInitialized else { return }
        resetState()
        isInitialized = true
        isPreparationPhase = true
        isTimerPaused = false
    }
    
    func completePreparationPhase() {
        isPreparationPhase = false
    }
    
    func completeWorkout() {
        resetState()
    }
} 

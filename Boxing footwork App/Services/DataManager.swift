import Foundation
import RevenueCat

class DataManager: ObservableObject {
    @Published var exercises: [Exercise] = []
    @Published var exerciseSets: [ExerciseSet] = []
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    @Published var showPaywall: Bool = false
    @Published var userProfile: UserProfile = UserProfile()
    
    static let shared = DataManager()
    
    private init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        loadData()
        loadUserProfile()
    }
    
    private func loadData() {
        if let exercisesPath = Bundle.main.path(forResource: "exercises", ofType: "json"),
           let exerciseSetsPath = Bundle.main.path(forResource: "exercise_sets", ofType: "json") {
            
            do {
                let exercisesData = try Data(contentsOf: URL(fileURLWithPath: exercisesPath))
                let exerciseSetsData = try Data(contentsOf: URL(fileURLWithPath: exerciseSetsPath))
                
                let decoder = JSONDecoder()
                exercises = try decoder.decode([Exercise].self, from: exercisesData)
                exerciseSets = try decoder.decode([ExerciseSet].self, from: exerciseSetsData)
            } catch {
                print("Error loading data: \(error)")
            }
        }
    }
    
    // MARK: - User Profile Methods
    
    func saveUserProfile(_ profile: UserProfile) {
        userProfile = profile
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: "userProfile")
        }
    }
    
    private func loadUserProfile() {
        if let data = UserDefaults.standard.data(forKey: "userProfile"),
           let profile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            userProfile = profile
        }
    }
    
    // MARK: - Onboarding Methods
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        // Check subscription status and show paywall if needed
        checkSubscriptionStatus()
    }
    
    private func checkSubscriptionStatus() {
        Task {
            let customerInfo = try? await Purchases.shared.customerInfo()
            DispatchQueue.main.async {
                // Show paywall if user has no active entitlements
                self.showPaywall = customerInfo?.entitlements.active.isEmpty ?? true
            }
        }
    }
    
    // MARK: - Exercise Methods
    
    func getExercisesForSet(_ set: ExerciseSet) -> [Exercise] {
        return set.exerciseIds.compactMap { id in
            exercises.first { $0.id == id }
        }
    }
    
    // Helper methods for filtering by difficulty
    func getSets(byDifficulty difficulty: WorkoutDifficulty) -> [ExerciseSet] {
        return exerciseSets.filter { $0.difficulty == difficulty }
    }
    
    func getSets(byCategory category: WorkoutCategory, difficulty: WorkoutDifficulty? = nil) -> [ExerciseSet] {
        return exerciseSets.filter { set in
            if let difficulty = difficulty {
                return set.category == category && set.difficulty == difficulty
            }
            return set.category == category
        }
    }
    
    // MARK: - Exercise Time Adjustment Methods
    
    // Get adjusted exercise time based on user's experience level
    func getAdjustedExerciseTime(for exercise: Exercise) -> Int {
        let baseTime = exercise.defaultTime
        let adjustment = userProfile.boxingExperience.timeAdjustment
        return baseTime + adjustment
    }
    
    // Get adjusted exercise times for all exercises in a set
    func getAdjustedExerciseTimes(for set: ExerciseSet) -> [Int: Int] {
        var adjustedTimes: [Int: Int] = [:]
        
        for exerciseId in set.exerciseIds {
            if let exercise = exercises.first(where: { $0.id == exerciseId }) {
                adjustedTimes[exerciseId] = getAdjustedExerciseTime(for: exercise)
            }
        }
        
        return adjustedTimes
    }
    
    // Calculate total workout time for a set (including rest periods)
    func calculateTotalWorkoutTime(for set: ExerciseSet) -> Int {
        let exercises = getExercisesForSet(set)
        let restTime = WorkoutSettings.shared.restTime
        let preparationTime = WorkoutSettings.shared.preparationTime
        
        // Sum up all exercise times with experience level adjustment
        let totalExerciseTime = exercises.reduce(0) { sum, exercise in
            sum + getAdjustedExerciseTime(for: exercise)
        }
        
        // Add rest time between exercises (exercises.count - 1 rest periods)
        let totalRestTime = exercises.count > 1 ? restTime * (exercises.count - 1) : 0
        
        // Add preparation time
        return preparationTime + totalExerciseTime + totalRestTime
    }
    
    // Format total time as a string (e.g., "10 min")
    func formatTotalTime(seconds: Int) -> String {
        let minutes = seconds / 60
        return "\(minutes) min"
    }
    
    // MARK: - Custom Review Methods
    
    func hasShownCustomReview() -> Bool {
        return userProfile.customReviewAfterTwoWorkouts
    }
    
    func markCustomReviewAsShown() {
        var updatedProfile = userProfile
        updatedProfile.customReviewAfterTwoWorkouts = true
        saveUserProfile(updatedProfile)
    }
} 

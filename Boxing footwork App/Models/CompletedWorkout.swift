import Foundation

struct CompletedWorkout: Identifiable, Codable {
    let id: UUID
    let setId: Int
    let name: String
    let difficulty: WorkoutDifficulty
    let exerciseCount: Int
    let totalTime: Int // in seconds
    let completedDate: Date
    
    init(set: ExerciseSet, completedDate: Date = Date()) {
        self.id = UUID()
        self.setId = set.id
        self.name = set.name
        self.difficulty = set.difficulty
        self.exerciseCount = set.exerciseIds.count
        self.totalTime = set.totalTime
        self.completedDate = completedDate
    }
} 
import Foundation

enum WorkoutCategory: String, Codable {
    case warmUp = "Warm Up"
    case popular = "Popular"
    case endurance = "Endurance"
    case power = "Power"
    case sovietstyle = "Soviet Style"
    case speed = "Speed"
    case balance = "Balance"
    case others = "Others"
}

enum WorkoutDifficulty: String, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
}

struct ExerciseSet: Identifiable, Codable {
    let id: Int
    let name: String
    let description: String
    let exerciseIds: [Int]
    let totalTime: Int
    let category: WorkoutCategory
    let difficulty: WorkoutDifficulty
    let isPremium: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case exerciseIds = "exercise_ids"
        case totalTime = "total_time"
        case category
        case difficulty
        case isPremium = "is_premium"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        exerciseIds = try container.decode([Int].self, forKey: .exerciseIds)
        totalTime = try container.decode(Int.self, forKey: .totalTime)
        category = try container.decode(WorkoutCategory.self, forKey: .category)
        difficulty = try container.decode(WorkoutDifficulty.self, forKey: .difficulty)
        isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium) ?? false
    }
    
    var formattedTotalTime: String {
        let minutes = totalTime / 60
        let seconds = totalTime % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
} 

import Foundation

enum Difficulty: String, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
}

struct Exercise: Identifiable, Codable {
    let id: Int
    let name: String
    let tips: [String]
    let benefits: [String]
    let difficulty: Difficulty
    let instructions: [String]
    let gifURL: String
    let photoURL: String
    let defaultTime: Int // in seconds
    
    enum CodingKeys: String, CodingKey {
        case id, name, tips, benefits, difficulty, instructions
        case gifURL = "gif_url"
        case photoURL = "photo_url"
        case defaultTime = "default_time"
    }
} 
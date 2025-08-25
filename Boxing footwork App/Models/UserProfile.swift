// Boxing footwork App/Models/UserProfileModel.swift
import Foundation

struct UserProfile: Codable {
    var name: String = ""
    var height: Double = 0.0
    var heightUnit: HeightUnit = .feet
    var weight: Double = 0.0
    var weightUnit: WeightUnit = .lbs
    var boxingExperience: BoxingExperience = .intermediate
    var age: Int = 0
    var workoutsPerWeek: String = ""
    var goalObstacles: [String] = []
    var customReviewAfterTwoWorkouts: Bool = false
    var footworkTraining: FootworkTraining?
    var boxingStyle: BoxingStyle?
    
    enum HeightUnit: String, Codable, CaseIterable {
        case cm
        case feet
        
        var label: String {
            switch self {
            case .cm: return "cm"
            case .feet: return "ft"
            }
        }
    }
    
    enum WeightUnit: String, Codable, CaseIterable {
        case kg
        case lbs
        
        var label: String {
            switch self {
            case .kg: return "kg"
            case .lbs: return "lbs"
            }
        }
    }
    
    enum BoxingExperience: String, Codable, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        case professional = "Professional"
        
        var description: String {
            switch self {
            case .beginner: return "New to boxing (0-1 years)"
            case .intermediate: return "Some experience (1-3 years)"
            case .advanced: return "Experienced boxer (3-5 years)"
            case .professional: return "Professional level (5+ years)"
            }
        }
        
        var timeAdjustment: Int {
            switch self {
            case .beginner: return 0
            case .intermediate: return 15
            case .advanced: return 30
            case .professional: return 45
            }
        }
    }
    
    enum FootworkTraining: String, Codable, CaseIterable {
        case yes = "Yes"
        case no = "No"
        case sometimes = "Sometimes"
        
        var description: String {
            return self.rawValue
        }
    }
    
    enum BoxingStyle: String, Codable, CaseIterable {
        case outBoxer = "Out-Boxer"
        case swarmer = "Swarmer"
        case slugger = "Slugger"
        case boxerPuncher = "Boxer-Puncher"
        case counterpuncher = "Counterpuncher"
        case dontKnow = "I don't know yet"
        
        var description: String {
            switch self {
            case .outBoxer: return "Uses reach and movement to control distance"
            case .swarmer: return "Aggressive in-fighting style"
            case .slugger: return "Power puncher with heavy hands"
            case .boxerPuncher: return "Combination of boxing skills and power"
            case .counterpuncher: return "Defensive style, capitalizes on opponent's mistakes"
            case .dontKnow: return "Still exploring different styles"
            }
        }
    }
    
    // Conversion methods
    func convertHeight(to unit: HeightUnit) -> Double {
        switch (heightUnit, unit) {
        case (.cm, .feet):
            return height / 30.48
        case (.feet, .cm):
            return height * 30.48
        default:
            return height
        }
    }
    
    func convertWeight(to unit: WeightUnit) -> Double {
        switch (weightUnit, unit) {
        case (.kg, .lbs):
            return height * 2.20462
        case (.lbs, .kg):
            return height / 2.20462
        default:
            return weight
        }
    }
}

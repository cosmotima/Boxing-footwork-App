import Foundation

class WorkoutSettings: ObservableObject {
    @Published var restTime: Int = 30 // Default 30 seconds rest
    @Published var preparationTime: Int = 5 // Default 5 seconds preparation
    @Published var soundEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled")
        }
    }
    
    static let shared = WorkoutSettings()
    
    private init() {
        // Load saved sound preference, default to true if not set
        if UserDefaults.standard.object(forKey: "soundEnabled") == nil {
            soundEnabled = true
        } else {
            soundEnabled = UserDefaults.standard.bool(forKey: "soundEnabled")
        }
    }
} 
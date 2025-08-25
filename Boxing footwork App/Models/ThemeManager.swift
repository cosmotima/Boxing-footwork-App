import Foundation
class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: ThemeMode {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    var colors: ColorTheme {
        switch currentTheme {
        case .classic:
            return .classic
        case .nature:
            return .nature
        }
    }
    
    private init() {
        let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme")
        currentTheme = ThemeMode(rawValue: savedTheme ?? "") ?? .classic
    }
} 

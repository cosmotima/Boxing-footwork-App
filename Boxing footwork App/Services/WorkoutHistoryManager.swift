import Foundation
import UIKit
import SwiftUICore

class WorkoutHistoryManager: ObservableObject {
    static let shared = WorkoutHistoryManager()
    
    @Published private(set) var completedWorkouts: [CompletedWorkout] = []
    
    private let fileManager = FileManager.default
    private let oldStorageKey = "completed_workouts" // For UserDefaults migration
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var storageURL: URL {
        documentsDirectory.appendingPathComponent("completed_workouts.json")
    }
    
    private init() {
        migrateFromUserDefaultsIfNeeded()
        loadWorkouts()
    }
    
    func addCompletedWorkout(_ set: ExerciseSet) {
        let completedWorkout = CompletedWorkout(set: set)
        completedWorkouts.append(completedWorkout)
        saveWorkouts()
    }
    
    private func loadWorkouts() {
        guard fileManager.fileExists(atPath: storageURL.path) else {
            print("No workout history file exists yet")
            return
        }
        
        do {
            let data = try Data(contentsOf: storageURL)
            completedWorkouts = try JSONDecoder().decode([CompletedWorkout].self, from: data)
            print("Successfully loaded \(completedWorkouts.count) workouts")
        } catch {
            print("Error loading workouts: \(error)")
            // Create backup of corrupted file if needed
            createBackup()
        }
    }
    
    private func saveWorkouts() {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(completedWorkouts)
            try data.write(to: storageURL)
        } catch {
            print("Error saving workouts: \(error)")
        }
    }
    
    private func migrateFromUserDefaultsIfNeeded() {
        let userDefaults = UserDefaults.standard
        guard let oldData = userDefaults.data(forKey: oldStorageKey) else { return }
        
        do {
            let oldWorkouts = try JSONDecoder().decode([CompletedWorkout].self, from: oldData)
            completedWorkouts.append(contentsOf: oldWorkouts)
            saveWorkouts()
            
            // Clear old storage
            userDefaults.removeObject(forKey: oldStorageKey)
            print("Successfully migrated \(oldWorkouts.count) workouts from UserDefaults")
        } catch {
            print("Error migrating from UserDefaults: \(error)")
        }
    }
    
    private func createBackup() {
        guard fileManager.fileExists(atPath: storageURL.path) else { return }
        
        let backupURL = documentsDirectory.appendingPathComponent("completed_workouts_backup_\(Date()).json")
        
        do {
            try fileManager.copyItem(at: storageURL, to: backupURL)
            print("Created backup at: \(backupURL.path)")
        } catch {
            print("Error creating backup: \(error)")
        }
    }
    
    // MARK: - Debug Methods
    
    func printStorageLocation() {
        print("Workouts are stored at: \(storageURL.path)")
    }
    
    func printCurrentWorkouts() {
        do {
            let data = try Data(contentsOf: storageURL)
            if let json = String(data: data, encoding: .utf8) {
                print("Current workouts JSON:\n\(json)")
            }
        } catch {
            print("Error reading workouts file: \(error)")
        }
    }
    
    func currentStreak() -> Int {
        return calculateStreaks().current
    }
    
    func longestStreak() -> Int {
        return calculateStreaks().longest
    }
    
    func daysUntilStreakBreak() -> Int? {
        guard let lastWorkoutDate = completedWorkouts.sorted(by: { $0.completedDate > $1.completedDate }).first?.completedDate else {
            return nil
        }
        
        let calendar = Calendar.current
        let daysSinceLastWorkout = calendar.dateComponents([.day], from: lastWorkoutDate, to: Date()).day ?? 0
        
        if daysSinceLastWorkout > 2 {
            return nil // Streak already broken
        }
        
        return 2 - daysSinceLastWorkout // Days remaining until streak breaks
    }
    
    func progressRate() -> Double {
        let totalDays = Calendar.current.dateComponents([.day], from: completedWorkouts.first?.completedDate ?? Date(), to: Date()).day ?? 1
        let uniqueDays = Set(completedWorkouts.map { Calendar.current.startOfDay(for: $0.completedDate) }).count
        return (Double(uniqueDays) / Double(totalDays)) * 100
    }
    
    func progressData() -> [Double] {
        // Example: Generate random progress data for demonstration
        return (0..<30).map { _ in Double.random(in: 0...100) }
    }
    
    func workoutsThisMonth() -> Int {
        let calendar = Calendar.current
        let now = Date()
        
        return completedWorkouts.filter { workout in
            calendar.isDate(workout.completedDate, equalTo: now, toGranularity: .month) &&
            calendar.isDate(workout.completedDate, equalTo: now, toGranularity: .year)
        }.count
    }
    
    func workoutsThisYear() -> Int {
        let calendar = Calendar.current
        let now = Date()
        
        return completedWorkouts.filter { workout in
            calendar.isDate(workout.completedDate, equalTo: now, toGranularity: .year)
        }.count
    }
    
    // Helper method to get formatted workout count string
    private func formatWorkoutCount(_ count: Int) -> String {
        if count == 1 {
            return "1 workout"
        }
        return "\(count) workouts"
    }
    
    private struct StreakInfo {
        var length: Int
        var isActive: Bool
    }
    
    private func calculateStreaks() -> (current: Int, longest: Int) {
        let calendar = Calendar.current
        let sortedWorkouts = completedWorkouts.sorted { $0.completedDate < $1.completedDate }
        
        guard !sortedWorkouts.isEmpty else { return (0, 0) }
        
        var currentStreak = 0
        var longestStreak = 0
        var lastWorkoutDate: Date?
        var streakStarted = false
        
        for workout in sortedWorkouts {
            if let lastDate = lastWorkoutDate {
                let daysBetween = calendar.dateComponents([.day], from: lastDate, to: workout.completedDate).day ?? 0
                
                if daysBetween <= 2 {
                    if !streakStarted {
                        // Start new streak after second consecutive workout within limit
                        streakStarted = true
                        currentStreak = 2
                    } else {
                        // Continue existing streak
                        currentStreak += 1
                    }
                } else {
                    // Break in streak
                    streakStarted = false
                    currentStreak = 1
                }
            } else {
                // First workout
                currentStreak = 1
            }
            
            lastWorkoutDate = workout.completedDate
            longestStreak = max(longestStreak, currentStreak)
        }
        
        // Check if current streak is still active (within 2 days of now)
        if let lastDate = lastWorkoutDate {
            let daysSinceLastWorkout = calendar.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
            if daysSinceLastWorkout > 2 {
                currentStreak = 0
            }
        }
        
        return (currentStreak, longestStreak)
    }
    
    func getLastWorkoutDate() -> Date? {
        return completedWorkouts
            .sorted(by: { $0.completedDate > $1.completedDate })
            .first?
            .completedDate
    }
}

extension WorkoutHistoryManager {
    struct RegularityStats {
        let percentage: Double
        let completedWorkouts: Int
        let maxPossibleWorkouts: Int
        
        var colorIndicator: Color {
            switch percentage {
            case 55...100: return .green
            case 20..<55: return .lightYellow
            default: return .lightRed
            }
        }
    }
    
    func calculateRegularityRate() -> RegularityStats {
        let calendar = Calendar.current
        let now = Date()
        
        // Get date 30 days ago
        guard let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: now) else {
            return RegularityStats(percentage: 0, completedWorkouts: 0, maxPossibleWorkouts: 10)
        }
        
        // Count completed workouts in last 30 days
        let completedWorkouts = completedWorkouts.filter { workout in
            workout.completedDate >= thirtyDaysAgo && workout.completedDate <= now
        }.count
        
        // Calculate percentage based on fixed maximum of 10 workouts
        let maxPossibleWorkouts = 10
        let percentage = Double(completedWorkouts) / Double(maxPossibleWorkouts) * 100
        
        return RegularityStats(
            percentage: min(percentage, 100), // Cap at 100%
            completedWorkouts: min(completedWorkouts, maxPossibleWorkouts), // Cap completed at max
            maxPossibleWorkouts: maxPossibleWorkouts
        )
    }
}

extension Color {
    static let lightRed = Color(red: 1.00, green: 0.45, blue: 0.46)
    static let lightYellow = Color(red: 1.00, green: 1.00, blue: 0.77)
}

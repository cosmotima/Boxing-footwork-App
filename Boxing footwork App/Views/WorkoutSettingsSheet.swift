import SwiftUI

struct WorkoutSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = WorkoutSettings.shared
    
    var body: some View {
        NavigationView {
            List {
                Section("Timer Settings") {
                    // Preparation Time
                    HStack {
                        Text("Preparation Time")
                        Spacer()
                        Stepper("\(settings.preparationTime) sec", value: $settings.preparationTime, in: 3...10)
                    }
                    
                    // Rest Time
                    HStack {
                        Text("Rest Between Exercises")
                        Spacer()
                        Stepper("\(settings.restTime) sec", value: $settings.restTime, in: 0...120, step: 5)
                    }
                }
            }
            .navigationTitle("Workout Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
} 
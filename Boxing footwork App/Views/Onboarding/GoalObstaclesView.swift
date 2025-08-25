import SwiftUI

struct GoalObstaclesView: View {
    @Binding var selectedObstacles: Set<String>
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    // Obstacle options with associated colors
    private let obstacleOptions = [
        ObstacleOption(name: "Lack of time", color: Color(red: 0.6, green: 0.2, blue: 0.3)),
        ObstacleOption(name: "Inconsistency", color: Color(red: 0.2, green: 0.4, blue: 0.7)),
        ObstacleOption(name: "Lack of motivation", color: Color(red: 0.7, green: 0.5, blue: 0.2)),
        ObstacleOption(name: "No proper guidance", color: Color(red: 0.2, green: 0.5, blue: 0.5)),
        ObstacleOption(name: "Past injuries", color: Color(red: 0.5, green: 0.2, blue: 0.6)),
        ObstacleOption(name: "Not seeing results fast enough", color: Color(red: 0.3, green: 0.6, blue: 0.3))
    ]
    
    // Light green color for selection
    private let selectionColor = Color(red: 0.5, green: 0.9, blue: 0.5)
    
    var body: some View {
        ZStack {
            themeManager.colors.background.ignoresSafeArea()
            
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    themeManager.colors.background,
                    themeManager.colors.background.opacity(0.8),
                    themeManager.colors.background.opacity(0.6)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Main content with fixed layout
            VStack(alignment: .leading, spacing: 0) {
                // Back button space
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 6)
                
                // Header with left alignment
                VStack(alignment: .leading, spacing: 8) {
                    Text("What's stopping you from reaching your goals?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("Select all that apply")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Obstacles options
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(obstacleOptions, id: \.name) { option in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                toggleSelection(option.name)
                                
                                // Log to Firebase Analytics
                                AnalyticsManager.shared.logEvent(
                                    name: selectedObstacles.contains(option.name) ? "selected_obstacle" : "deselected_obstacle",
                                    parameters: ["obstacle": option.name]
                                )
                            }) {
                                HStack {
                                    Text(option.name)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    // Selection circle with light green fill
                                    ZStack {
                                        Circle()
                                            .stroke(Color.white.opacity(0.4), lineWidth: 2)
                                            .frame(width: 28, height: 28)
                                        
                                        if selectedObstacles.contains(option.name) {
                                            Circle()
                                                .fill(selectionColor)
                                                .frame(width: 22, height: 22)
                                        }
                                    }
                                }
                                .padding(.vertical, 20)
                                .padding(.horizontal, 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(option.color)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            selectedObstacles.contains(option.name) ? Color.white : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                                .opacity(selectedObstacles.contains(option.name) ? 1.0 : 0.85)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.bottom, 10)
                
                Spacer()
                
                // Continue button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    
                    // Log all selected obstacles to Firebase Analytics
                    let selectedArray = Array(selectedObstacles)
                    AnalyticsManager.shared.logEvent(
                        name: "completed_obstacles_selection",
                        parameters: [
                            "selected_count": selectedArray.count,
                            "selected_obstacles": selectedArray.joined(separator: ", ")
                        ]
                    )
                    
                    onContinue()
                }) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 29)
                                .fill(
                                    !selectedObstacles.isEmpty ? 
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.white, Color.white.opacity(0.9)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ) : 
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(white: 0.3), Color(white: 0.3)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .shadow(color: !selectedObstacles.isEmpty ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(selectedObstacles.isEmpty)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
    }
    
    private func toggleSelection(_ option: String) {
        if selectedObstacles.contains(option) {
            selectedObstacles.remove(option)
        } else {
            selectedObstacles.insert(option)
        }
    }
}

// Obstacle option model
struct ObstacleOption {
    let name: String
    let color: Color
} 

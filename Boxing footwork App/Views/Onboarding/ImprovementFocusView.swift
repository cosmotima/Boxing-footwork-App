import SwiftUI

struct ImprovementFocusView: View {
    let onContinue: ([String]) -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var selectedOptions: Set<String> = []
    
    // Goal options with associated icons and colors
    private let goalOptions = [
        GoalOption(name: "Stamina", icon: "bolt.fill", color: .orange),
        GoalOption(name: "Speed", icon: "hare.fill", color: .blue),
        GoalOption(name: "Power", icon: "flame.fill", color: .red),
        GoalOption(name: "Coordination", icon: "hand.raised.fill", color: .green),
        GoalOption(name: "Movement", icon: "figure.walk", color: .purple),
        GoalOption(name: "Technique", icon: "seal.fill", color: .yellow),
        GoalOption(name: "Mental focus", icon: "brain.head.profile", color: .cyan)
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
                    Text("Choose your goals")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("Select the goals you wish to track during your training")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Goal options with improved styling
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(goalOptions, id: \.name) { option in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                toggleSelection(option.name)
                                
                                // Log to Firebase Analytics when an option is selected or deselected
                                AnalyticsManager.shared.logEvent(
                                    name: selectedOptions.contains(option.name) ? "selected_goal" : "deselected_goal",
                                    parameters: ["goal": option.name]
                                )
                            }) {
                                HStack {
                                    // Icon circle - smaller size
                                    ZStack {
                                        Circle()
                                            .fill(option.color)
                                            .frame(width: 32, height: 32)
                                        
                                        Image(systemName: option.icon)
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                    }
                                    .padding(.trailing, 16)
                                    
                                    Text(option.name)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    // Selection circle with light green fill when selected
                                    ZStack {
                                        Circle()
                                            .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                                            .frame(width: 28, height: 28)
                                        
                                        if selectedOptions.contains(option.name) {
                                            Circle()
                                                .fill(selectionColor)
                                                .frame(width: 22, height: 22)
                                        }
                                    }
                                }
                                .padding(.vertical, 16)
                                .padding(.horizontal, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(white: 0.15))
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.vertical, 10)
                }
                
                Spacer()
                
                // Continue button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    
                    // Log all selected options to Firebase Analytics
                    let selectedArray = Array(selectedOptions)
                    AnalyticsManager.shared.logEvent(
                        name: "completed_goals_selection",
                        parameters: [
                            "selected_count": selectedArray.count,
                            "selected_goals": selectedArray.joined(separator: ", ")
                        ]
                    )
                    
                    onContinue(selectedArray)
                }) {
                    Text("Track these goals")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 29)
                                .fill(
                                    !selectedOptions.isEmpty ? 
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
                                .shadow(color: !selectedOptions.isEmpty ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(selectedOptions.isEmpty)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
    }
    
    private func toggleSelection(_ option: String) {
        if selectedOptions.contains(option) {
            selectedOptions.remove(option)
        } else {
            selectedOptions.insert(option)
        }
    }
}

// Goal option model
struct GoalOption {
    let name: String
    let icon: String
    let color: Color
} 

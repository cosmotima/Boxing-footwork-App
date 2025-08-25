import SwiftUI

struct WorkoutsPerWeekView: View {
    @Binding var workoutsPerWeek: String
    let onContinue: () -> Void
    let onSkip: (() -> Void)?
    @EnvironmentObject var themeManager: ThemeManager
    
    // Answer options
    private let options = [
        "0–2: Workouts now and then",
        "3–5: A few workouts per week",
        "6+: Dedicated athlete"
    ]
    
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
                    Text("How often do you train?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("This helps us build your personal training plan")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Workout frequency options
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                workoutsPerWeek = option
                                
                                // Log to Firebase Analytics
                                AnalyticsManager.shared.logEvent(
                                    name: "selected_workouts_per_week",
                                    parameters: ["frequency": option]
                                )
                                AnalyticsManager.shared.setUserProperty(
                                    value: option,
                                    property: "workouts_per_week"
                                )
                            }) {
                                HStack {
                                    Text(option)
                                        .font(.system(size: 18, weight: .regular))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    if workoutsPerWeek == option {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(themeManager.colors.accent)
                                            .font(.system(size: 22))
                                    }
                                }
                                .padding(.vertical, 18)
                                .padding(.horizontal, 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(workoutsPerWeek == option ? 
                                              Color(white: 0.3) : 
                                              Color(white: 0.15))
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            workoutsPerWeek == option ? themeManager.colors.accent : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 2)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 10)
                
                Spacer(minLength: 10)
                
                // Continue button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                                    !workoutsPerWeek.isEmpty ? 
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
                                .shadow(color: !workoutsPerWeek.isEmpty ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(workoutsPerWeek.isEmpty)
                .padding(.horizontal, 20)
                .padding(.bottom, onSkip == nil ? 30 : 16)
                
                // Skip button (only show if onSkip is provided)
                if let onSkip = onSkip {
                    Button(action: {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onSkip()
                    }) {
                        Text("Skip")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color(.lightGray))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .foregroundColor(.white)
    }
} 

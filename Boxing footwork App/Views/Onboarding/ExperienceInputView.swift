import SwiftUI

struct ExperienceInputView: View {
    @Binding var experience: UserProfile.BoxingExperience
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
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
                
                // Header with left alignment (like reference)
                VStack(alignment: .leading, spacing: 8) {
                    Text("What's your level?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("We'll build your training based on your level")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Experience options with improved styling
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(UserProfile.BoxingExperience.allCases, id: \.self) { level in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                experience = level
                                
                                // Log to Firebase Analytics
                                AnalyticsManager.shared.logEvent(
                                    name: "selected_boxing_experience",
                                    parameters: ["experience_level": level.rawValue]
                                )
                                AnalyticsManager.shared.setUserProperty(
                                    value: level.rawValue,
                                    property: "boxing_experience"
                                )
                            }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(level.rawValue)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        Text(level.description)
                                            .font(.system(size: 14))
                                            .foregroundColor(Color(white: 0.8))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(.vertical, 8)
                                    
                                    Spacer()
                                    
                                    if experience == level {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(themeManager.colors.accent)
                                            .font(.system(size: 22))
                                    }
                                }
                                .padding(.vertical, 16)
                                .padding(.horizontal, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(experience == level ? 
                                              Color(white: 0.3) : 
                                              Color(white: 0.15))
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            experience == level ? themeManager.colors.accent : Color.clear,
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
                
                // Continue button with improved styling - fixed at bottom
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
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.white, Color.white.opacity(0.9)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .shadow(color: Color.white.opacity(0.3), radius: 5, x: 0, y: 2)
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
    }
} 

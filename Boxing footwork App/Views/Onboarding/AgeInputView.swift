import SwiftUI

struct AgeInputView: View {
    @Binding var age: Int
    let onContinue: () -> Void
    let onSkip: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    // Reduced predefined age ranges
    private let ageRanges = [
        "18-24",
        "25-34",
        "35-44",
        "45-54",
        "55+"
    ]
    
    // Map to convert range to representative age value
    private let ageValues: [String: Int] = [
        "18-24": 21,
        "25-34": 30,
        "35-44": 40,
        "45-54": 50,
        "55+": 60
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
                
                // Header with left alignment (like reference)
                VStack(alignment: .leading, spacing: 8) {
                    Text("How old are you?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("This helps us customize your training plan")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Age range options with improved styling
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(ageRanges, id: \.self) { range in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                age = ageValues[range] ?? 30
                            }) {
                                HStack {
                                    Text(range)
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    if let rangeValue = ageValues[range], age == rangeValue {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(themeManager.colors.accent)
                                            .font(.system(size: 22))
                                    }
                                }
                                .padding(.vertical, 18)
                                .padding(.horizontal, 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(ageValues[range] == age ? 
                                              Color(white: 0.3) : 
                                              Color(white: 0.15))
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            ageValues[range] == age ? themeManager.colors.accent : Color.clear,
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
                                    age > 0 ? 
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
                                .shadow(color: age > 0 ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(age <= 0)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                
                // Skip button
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
        .foregroundColor(.white)
    }
}

import SwiftUI

struct NameInputView: View {
    @Binding var name: String
    let onContinue: () -> Void
    let onSkip: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    @FocusState private var isTextFieldFocused: Bool
    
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
                    Text("What's your name?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("We'll use this to personalize your experience")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Name input field
                VStack(spacing: 20) {
                    TextField("Enter your name", text: $name)
                        .focused($isTextFieldFocused)
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .padding(.vertical, 18)
                        .padding(.horizontal, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(white: 0.15))
                                .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(
                                    isTextFieldFocused ? themeManager.colors.accent : Color.clear,
                                    lineWidth: 2
                                )
                        )
                        .onSubmit {
                            if !name.isEmpty {
                                // Dismiss keyboard when submitting with Return key
                                isTextFieldFocused = false
                                onContinue()
                            }
                        }
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 20)
                
                // Continue button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    // Dismiss keyboard when continuing
                    isTextFieldFocused = false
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
                                    !name.isEmpty ? 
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
                                .shadow(color: !name.isEmpty ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(name.isEmpty)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                
                // Skip button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    // Dismiss keyboard when skipping
                    isTextFieldFocused = false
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
        .onDisappear {
            // Dismiss keyboard when swiping or navigating away
            isTextFieldFocused = false
        }
    }
} 

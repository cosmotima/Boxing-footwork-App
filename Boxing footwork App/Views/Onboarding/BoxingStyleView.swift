import SwiftUI

struct BoxingStyleView: View {
    @Binding var boxingStyle: UserProfile.BoxingStyle?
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
                
                // Header with left alignment
                VStack(alignment: .leading, spacing: 8) {
                    Text("Which boxing style is closer to you?")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("This helps us tailor your footwork training")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Options with descriptions
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(UserProfile.BoxingStyle.allCases, id: \.self) { style in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                boxingStyle = style
                            }) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(style.rawValue)
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                        
                                        // Selection circle
                                        ZStack {
                                            Circle()
                                                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
                                                .frame(width: 28, height: 28)
                                            
                                            if boxingStyle == style {
                                                Circle()
                                                    .fill(themeManager.colors.accent)
                                                    .frame(width: 22, height: 22)
                                            }
                                        }
                                    }
                                    
                                    Text(style.description)
                                        .font(.system(size: 15))
                                        .foregroundColor(Color(.lightGray))
                                        .multilineTextAlignment(.leading)
                                }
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
                                            boxingStyle == style ? themeManager.colors.accent : Color.clear,
                                            lineWidth: 2
                                        )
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
                                    boxingStyle != nil ? 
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
                                .shadow(color: boxingStyle != nil ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(boxingStyle == nil)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
    }
}

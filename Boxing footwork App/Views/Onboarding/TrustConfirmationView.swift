import SwiftUI

struct TrustConfirmationView: View {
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
                
                // Content focused on trust and security
                VStack(spacing: 40) {
                    // Shield image
                    Image("shield")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 160)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // Trust message
                    VStack(spacing: 16) {
                        Text("Thanks for your trust")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Visual divider
                    RoundedRectangle(cornerRadius: 2)
                        .fill(themeManager.colors.accent)
                        .frame(width: 60, height: 4)
                        .padding(.vertical, 10)
                    
                    // Data protection message
                    Text("Your data is securely protected and will only be used to personalize your experience")
                        .font(.system(size: 18))
                        .foregroundColor(Color(.lightGray))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity)
                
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
        .onAppear {
            // Log to Firebase Analytics
            AnalyticsManager.shared.logEvent(
                name: "viewed_trust_confirmation",
                parameters: nil
            )
        }
    }
} 

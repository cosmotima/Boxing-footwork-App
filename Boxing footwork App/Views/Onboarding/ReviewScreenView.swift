import SwiftUI

struct ReviewScreenView: View {
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.requestReview) var requestReview
    
    @State private var showCard = false
    @State private var showLeaves = false
    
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
                    Text("You're in the right place.")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 60)
                
                Spacer()
                
                // White Rectangular Review Card
                VStack(spacing: 20) {
                    // White rectangular card with proper proportions
                    VStack {
                        // White card background (taller to fit text)
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
                            .frame(height: 180) // Taller height to fit review text
                            .overlay(
                                // Card content in horizontal layout
                                HStack(spacing: 20) {
                                    // Avatar on the left (bigger)
                                    Image("avatar")
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 70, height: 70)
                                        .clipShape(Circle())
                                    
                                    // Text and stars on the right
                                    VStack(alignment: .leading, spacing: 16) {
                                        // Review text (left-aligned and italic)
                                        Text("Lots of different exercises, a handy timer, clear instructions — everything is easy to use and train. Thank you!")
                                            .font(.system(size: 15, weight: .medium))
                                            .italic()
                                            .foregroundColor(.black)
                                            .multilineTextAlignment(.leading)
                                            .lineLimit(nil)
                                            .lineSpacing(2)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        // Star rating (centered)
                                        HStack {
                                            Spacer()
                                            HStack(spacing: 6) {
                                                ForEach(0..<5, id: \.self) { index in
                                                    Image(systemName: "star.fill")
                                                        .font(.system(size: 18))
                                                        .foregroundColor(.orange)
                                                }
                                            }
                                            Spacer()
                                        }
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 20)
                            )
                    }
                    
                    Spacer()
                    
                    // Award leaves with user count underneath the card (centered)
                    HStack(spacing: 16) {
                        Image("award-leaves")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 40)
                        
                        Text("More than 15,000 users")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(.lightGray))
                        
                        Image("award-leaves")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 40)
                            .scaleEffect(x: -1, y: 1, anchor: .center)
                    }
                    .opacity(showLeaves ? 1.0 : 0.0)
                    .scaleEffect(showLeaves ? 1.0 : 0.9)
                    .offset(y: showLeaves ? 0 : 10)
                    .animation(.easeOut(duration: 0.4).delay(0.8), value: showLeaves)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .opacity(showCard ? 1.0 : 0.0)
                .scaleEffect(showCard ? 1.0 : 0.85)
                .rotationEffect(.degrees(showCard ? 0 : -3))
                .offset(y: showCard ? 0 : 30)
                .animation(.easeOut(duration: 0.6).delay(0.2), value: showCard)
                
                Spacer()
                
                // Continue button
                Button(action: {
                    
                    // Request review after showing the review card
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        requestReview()
                    }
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
            showCard = true
            showLeaves = true
        }
    }
}

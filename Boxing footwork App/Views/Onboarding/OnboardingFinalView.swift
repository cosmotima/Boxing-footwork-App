import SwiftUI
import SuperwallKit
import StoreKit
import AVKit

struct OnboardingFinalView: View {
    let onComplete: () -> Void
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @Environment(\.requestReview) var requestReview
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var isLoading = true
    @State private var loadingProgress: CGFloat = 0.0
    @State private var setupMessage = "Setting up programs, exercise duration, and rest times..."
    @State private var player: AVPlayer?
    @State private var isVideoReady = false
    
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
            
            VStack(spacing: 0) {
                // Video Player
                ZStack {
                    // Background placeholder while video loads
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(white: 0.1))
                        .frame(height: UIScreen.main.bounds.height * 0.6)
                    
                    // Video player (only shown when ready)
                    if isVideoReady, let player = player {
                        VideoPlayer(player: player)
                            .frame(height: UIScreen.main.bounds.height * 0.6)
                            .cornerRadius(16)
                            .onDisappear {
                                player.pause()
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                
                Spacer()
                
                // Animated Button
                Button(action: {
                    if !isLoading {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onComplete()
                        Superwall.shared.register(event: "campaign_trigger", feature: {
                            Task {
                                let _ = await subscriptionManager.updatePurchasedSubscriptions()
                            }
                        })
                    }
                }) {
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 29)
                            .fill(Color(white: 0.2))
                            .frame(height: 58)
                        
                        // Loading Progress
                        RoundedRectangle(cornerRadius: 29)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.white, Color.white.opacity(0.9)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: loadingProgress * (UIScreen.main.bounds.width - 40), height: 58)
                        
                        // Text
                        HStack {
                            Spacer()
                            Text(isLoading ? "Personalising..." : "GET STARTED")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(isLoading ? .white : .black)
                            Spacer()
                        }
                    }
                }
                .disabled(isLoading)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            // Setup video player
            if let url = Bundle.main.url(forResource: "onboarding", withExtension: "mp4") {
                player = AVPlayer(url: url)
                player?.isMuted = true // Ensure video is muted
                
                // Add observer to know when the video is ready to play
                NotificationCenter.default.addObserver(forName: .AVPlayerItemNewAccessLogEntry, object: player?.currentItem, queue: .main) { _ in
                    isVideoReady = true
                    player?.play()
                }
                // Fallback in case the notification doesn't fire
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isVideoReady = true
                    player?.play()
                }
            } else {
                // If video file doesn't exist, still mark as ready to avoid showing loading state
                isVideoReady = true
            }
            
            // Start the loading animation
            withAnimation(.linear(duration: 7.5)) {
                loadingProgress = 1.0
            }
            
            // Update setup message during animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation {
                    setupMessage = "Customizing workout intensity based on your experience..."
                }
            }
            
            // Review request removed - now happens on review screen
            
            // After 4 seconds, change to "GET STARTED"
            DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                withAnimation {
                    isLoading = false
                }
            }
        }
    }
}

// Video Player View
struct VideoPlayerView: View {
    @Binding var player: AVPlayer?
    let videoName: String
    
    var body: some View {
        ZStack {
            if player != nil {
                VideoPlayer(player: player)
                    .onDisappear {
                        player?.pause()
                    }
            } else {
                // Fallback if video is not found
                ZStack {
                    Color.black
                    
                    VStack {
                        Image(systemName: "video.slash.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                        
                        Text("Video not available")
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                }
            }
        }
    }
} 

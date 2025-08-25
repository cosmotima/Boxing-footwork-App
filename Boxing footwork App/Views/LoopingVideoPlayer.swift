import SwiftUI
import AVKit

struct LoopingVideoPlayer: View {
    let videoName: String
    @State private var player: AVQueuePlayer?
    @State private var looper: AVPlayerLooper?
    @State private var isSlowMotion = false
    @State private var isPlaying = true
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if let player = player {
                    VideoPlayer(player: player)
                        .disabled(true)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .onAppear {
                            // Remove default player controls
                            UIViewController.attemptRotationToDeviceOrientation()
                            let playerViewController = AVPlayerViewController()
                            playerViewController.showsPlaybackControls = false
                        }
                } else {
                    Color.black // Placeholder while video loads
                }
                
                // Control buttons
                VStack {
                    Spacer()
                    HStack {
                        // Play/Pause button
                        Button(action: togglePlayPause) {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 14))
                                .frame(width: 33, height: 33)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Circle())
                        }
                        .padding(16)
                        
                        Spacer()
                        
                        // Speed toggle button
                        Button(action: toggleSpeed) {
                            Text(isSlowMotion ? "1.0x" : "0.5x")
                                .foregroundColor(.white)
                                .font(.system(size: 14, weight: .medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(20)
                        }
                        .padding(16)
                    }
                }
            }
        }
        .onAppear {
            setupVideo()
        }
        .onDisappear {
            cleanup()
        }
    }
    
    private func togglePlayPause() {
        isPlaying.toggle()
        if isPlaying {
            player?.play()
        } else {
            player?.pause()
        }
    }
    
    private func toggleSpeed() {
        isSlowMotion.toggle()
        player?.rate = isSlowMotion ? 0.5 : 1.0
    }
    
    private func setupVideo() {
        // First try to find video in the Videos folder
        if let videoURL = Bundle.main.url(forResource: videoName, withExtension: "mp4", subdirectory: "Videos") {
            setupPlayerWith(url: videoURL)
        } else {
            // Fallback to root bundle
            if let videoURL = Bundle.main.url(forResource: videoName, withExtension: "mp4") {
                setupPlayerWith(url: videoURL)
            } else {
                print("Video file not found: \(videoName)")
            }
        }
    }
    
    private func setupPlayerWith(url: URL) {
        let playerItem = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer()
        
        // Configure player
        queuePlayer.isMuted = true
        
        // Setup looping
        self.looper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        self.player = queuePlayer
        
        // Start playback
        queuePlayer.play()
    }
    
    private func cleanup() {
        player?.pause()
        looper = nil
        player = nil
    }
}

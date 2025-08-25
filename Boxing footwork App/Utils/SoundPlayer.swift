import AVFoundation
import SwiftUICore

class SoundPlayer {
    static let shared = SoundPlayer()
    private var audioPlayers: [URL: AVAudioPlayer] = [:]
    @ObservedObject private var settings = WorkoutSettings.shared
    
    private init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    func playSound(named filename: String) {
        guard settings.soundEnabled else { return }
        
        guard let url = Bundle.main.url(forResource: filename, withExtension: "mp3") else {
            print("Could not find sound file: \(filename)")
            return
        }
        
        if let player = audioPlayers[url] {
            player.play()
        } else {
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                audioPlayers[url] = player
                player.play()
            } catch {
                print("Could not create audio player: \(error)")
            }
        }
    }
} 

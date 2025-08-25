import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeManager: ThemeManager
    
    private var videoName: String {
        exercise.gifURL.components(separatedBy: "/").last?
            .replacingOccurrences(of: ".mp4", with: "") ?? ""
    }
    
    var body: some View {
        ZStack {
            themeManager.colors.background.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Video container with overlaid close button
                ZStack(alignment: .topTrailing) {
                    // Video container
                    ZStack {
                        themeManager.colors.background
                        LoopingVideoPlayer(videoName: videoName)
                    }
                    
                    // Close button overlaid on video
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(themeManager.colors.foreground)
                            .padding(8)
                    }
                    .padding(16)
                }
                .frame(height: UIScreen.main.bounds.height * 0.6)
                .aspectRatio(4/3, contentMode: .fit)
                
                // Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text(exercise.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(themeManager.colors.foreground)
                            .padding(.top, 24)
                            .padding(.horizontal)
                        
                        // Instructions section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("INSTRUCTIONS")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(themeManager.colors.accent)
                            
                            VStack(alignment: .leading, spacing: 20) {
                                ForEach(exercise.instructions.indices, id: \.self) { index in
                                    HStack(alignment: .top, spacing: 16) {
                                        // Circle indicator
                                        Circle()
                                            .fill(themeManager.colors.accent)
                                            .frame(width: 24, height: 24)
                                            .overlay(
                                                Text("\(index + 1)")
                                                    .foregroundColor(themeManager.colors.background)
                                                    .font(.system(size: 14, weight: .medium))
                                            )
                                        
                                        Text(exercise.instructions[index])
                                            .font(.system(size: 16))
                                            .foregroundColor(themeManager.colors.foreground)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // Tips and Benefits sections with similar updates
                        Group {
                            if !exercise.tips.isEmpty {
                                SectionView(title: "TIPS", items: exercise.tips)
                            }
                            
                            if !exercise.benefits.isEmpty {
                                SectionView(title: "BENEFITS", items: exercise.benefits)
                            }
                        }
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// Add this helper view for Tips and Benefits sections
struct SectionView: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(themeManager.colors.accent)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(items, id: \.self) { item in
                    Text("• \(item)")
                        .font(.system(size: 16))
                        .foregroundColor(themeManager.colors.foreground)
                }
            }
        }
        .padding(.horizontal)
    }
}

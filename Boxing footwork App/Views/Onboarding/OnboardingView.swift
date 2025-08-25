import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct OnboardingView: View {
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var dataManager = DataManager.shared
    @State private var currentStep = 0
    @Environment(\.requestReview) var requestReview
    @EnvironmentObject var themeManager: ThemeManager
    
    // User profile data
    @State private var userProfile = UserProfile()
    @State private var selectedObstacles: Set<String> = []
    
    private let totalSteps = 11 // Updated: added name, goals, footwork training, boxing style, and review screens
    
    var body: some View {
        ZStack {
            themeManager.colors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(height: 4)
                        
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: geometry.size.width * progress, height: 4)
                    }
                }
                .frame(height: 4)
                .padding(.top)
                
                // Back Button
                HStack {
                    // Always reserve the same space for the button
                    Group {
                        if currentStep > 0 {
                            Button(action: previousStep) {
                                Image(systemName: "chevron.left")
                                    .foregroundColor(.white)
                            }
                        } else {
                            // Invisible placeholder with the same size
                            Image(systemName: "chevron.left")
                                .foregroundColor(.clear)
                        }
                    }
                    .padding()
                    
                    Spacer()
                }
                
                // Content
                TabView(selection: $currentStep) {
                    // 1. Welcome screen
                    OnboardingInfoView(
                        image: "onboarding_image_1",
                        title: "Train Like a Champion",
                        subtitle: "Build Power, Speed, and Fight IQ — let's go",
                        onContinue: nextStep
                    )
                    .tag(0)
                    
                    // 2. Name input
                    NameInputView(
                        name: $userProfile.name,
                        onContinue: nextStep,
                        onSkip: skipToWorkoutsPerWeek
                    )
                    .tag(1)
                    
                    // 3. Height and weight
                    HeightWeightInputView(
                        height: $userProfile.height,
                        heightUnit: $userProfile.heightUnit,
                        weight: $userProfile.weight,
                        weightUnit: $userProfile.weightUnit,
                        onContinue: nextStep,
                        onSkip: skipToWorkoutsPerWeek
                    )
                    .tag(2)
                    
                    // 4. Age input
                    AgeInputView(
                        age: $userProfile.age,
                        onContinue: nextStep,
                        onSkip: skipToWorkoutsPerWeek
                    )
                    .tag(3)
                    
                    // 5. How often do you train
                    WorkoutsPerWeekView(
                        workoutsPerWeek: $userProfile.workoutsPerWeek,
                        onContinue: nextStep,
                        onSkip: nil // No skip button
                    )
                    .tag(4)
                    
                    // 6. Footwork training
                    FootworkTrainingView(
                        footworkTraining: $userProfile.footworkTraining,
                        onContinue: nextStep
                    )
                    .tag(5)
                    
                    // 7. Boxing style
                    BoxingStyleView(
                        boxingStyle: $userProfile.boxingStyle,
                        onContinue: nextStep
                    )
                    .tag(6)
                    
                    // 8. Boxing experience
                    ExperienceInputView(
                        experience: $userProfile.boxingExperience,
                        onContinue: nextStep
                    )
                    .tag(7)
                    
                    // 9. Review screen
                    ReviewScreenView(
                        onContinue: nextStep
                    )
                    .tag(8)
                    
//                    // 6. Trust confirmation (moved before goals)
//                    TrustConfirmationView(
//                        onContinue: nextStep
//                    )
//                    .tag(5)
                    
                    // 10. Goals/Primary focus
                    ImprovementFocusView(
                        onContinue: { selections in
                            UserDefaults.standard.set(selections, forKey: "preferredStretchTimes")
                            nextStep()
                        }
                    )
                    .tag(9)
                    
//                    // 7. Obstacles
//                    GoalObstaclesView(
//                        selectedObstacles: $selectedObstacles,
//                        onContinue: {
//                            userProfile.goalObstacles = Array(selectedObstacles)
//                            nextStep()
//                        }
//                    )
//                    .tag(7)
                    
                    // 8. Goals Achievable View
//                    GoalsAchievableView(
//                        onContinue: nextStep
//                    )
//                    .tag(8)
                    
                    // 11. Final screen
                    OnboardingFinalView {
                        // Save user profile data
                        dataManager.saveUserProfile(userProfile)
                        dataManager.completeOnboarding()
                    }
                    .tag(10)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
        .background(themeManager.colors.background)
    }
    
    private var progress: CGFloat {
        CGFloat(currentStep + 1) / CGFloat(totalSteps)
    }
    
    private func requestNotificationAndContinue() {
        notificationManager.requestNotifications()
        nextStep()
    }
    
    private func nextStep() {
        if currentStep < totalSteps - 1 {
            withAnimation {
                currentStep += 1
            }
        }
    }
    
    private func previousStep() {
        withAnimation {
            currentStep -= 1
        }
    }
    
    private func skipToWorkoutsPerWeek() {
        withAnimation {
            currentStep = 4 // Jump to "How often do you train?" screen (tag 4)
        }
    }
}

struct OnboardingInfoView: View {
    let image: String
    let title: String
    let subtitle: String
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var showSubtitle = false
    @State private var showContinueButton = false
    
    var body: some View {
        ZStack {
            // Background Image
            GeometryReader { geometry in
                Image(image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                
                // Bottom Gradient Overlay
                LinearGradient(
                    gradient: Gradient(colors: [
                        .clear,
                        themeManager.colors.background.opacity(0.5),
                        themeManager.colors.background.opacity(0.8),
                        themeManager.colors.background
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // Top Gradient Overlay
                LinearGradient(
                    gradient: Gradient(colors: [
                        themeManager.colors.background,
                        themeManager.colors.background.opacity(0.8),
                        themeManager.colors.background.opacity(0.5),
                        .clear
                    ]),
                    startPoint: .top,
                    endPoint: .center
                )
            }
            .ignoresSafeArea()
            
            // Content
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Text("Welcome to\nBoxing Workout App")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.7)
                        .lineLimit(3)
                        .padding(.bottom, 40)
                        .padding(.top, 50)
                    
                    Text("Made by boxers.\nMade for boxers.")
                        .font(.title2)
                        .fontWeight(.regular)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                        .opacity(showSubtitle ? 1.0 : 0.0)
                        .offset(y: showSubtitle ? 0 : 20)
                        .animation(.easeOut(duration: 0.4).delay(0.25), value: showSubtitle)
                }
                .padding(.top, 10)
                
                Spacer()
                
                // Continue Button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onContinue()
                }) {
                    Text("Start")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 29)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(hex: "017B77"), // Green on left
                                            Color(hex: "CB4D6F")  // Pink on right
                                        ]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(
                                    color: Color.white.opacity(0.3),
                                    radius: 8,
                                    x: 0,
                                    y: 3
                                )
                        )
                }
                .opacity(showContinueButton ? 1.0 : 0.0)
                .offset(y: showContinueButton ? 0 : 30)
                .animation(.easeOut(duration: 0.6).delay(0.5), value: showContinueButton)
                .padding(.horizontal)
                .padding(.bottom, 48)
            }
        }
        .onAppear {
            // Trigger subtitle animation
            showSubtitle = true
            // Trigger continue button animation
            showContinueButton = true
        }
    }
}

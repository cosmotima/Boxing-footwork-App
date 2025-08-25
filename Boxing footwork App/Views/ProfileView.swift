import SwiftUI
import SuperwallKit
import StoreKit

//TODO: добавить имейл
//TODO: добавить ссылку на иснт нормальный или убрать вообще
//TODO: онбординг сделать другой
//TODO: убрать вторую кампанию, пусть будет только одна кампания супервола

struct ProfileView: View {
    @Environment(\.requestReview) var requestReview
    @State private var showingFeedbackSheet = false
    @State private var showingPaywall = false
    @State private var showingCustomRating = false
    @ObservedObject private var settings = WorkoutSettings.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var themeManager: ThemeManager
    private let analyticsManager = AnalyticsManager.shared
    private let superWallManager = SuperWallManager.shared
    @StateObject private var dataManager = DataManager.shared
    @State private var userProfile: UserProfile
    
    init() {
        _userProfile = State(initialValue: DataManager.shared.userProfile)
    }
    
    var body: some View {
        NavigationView {
            List {
                // Premium Section
                Section {
                    Button(action: {
                        Superwall.shared.register(event: "campaign_trigger", feature: {
                            //ReviewManager.shared.requestReview()
                            Task {
                                let _ = await subscriptionManager.updatePurchasedSubscriptions()
                                if subscriptionManager.hasActiveSubscription == true {
                                    requestReview()
                                }
                            }
                        })
                    }) {
                        HStack {
                            Label("Subscription", systemImage: "crown.fill")
                                .foregroundColor(.yellow)
                            Spacer()
                            if subscriptionManager.isSubscribed {
                                Text("Premium Active")
                                    .foregroundColor(.green)
                            } else {
                                Text("Get Premium")
                                    .foregroundColor(themeManager.colors.linkColor)
                            }
                        }
                    }
                }
                .listRowBackground(themeManager.colors.secondary)
                
                // Personal Settings
                Section {
                    NavigationLink {
                        PersonalGoalView()
                    } label: {
                        Label("Personal Goal", systemImage: "target")
                    }
                    
                    Toggle(isOn: $settings.soundEnabled) {
                        Label("Sound", systemImage: "speaker.wave.2.fill")
                    }
                    
                    Toggle(isOn: $notificationManager.isNotificationsEnabled) {
                        Label("Workout Reminders", systemImage: "bell.fill")
                    }
                    .onChange(of: notificationManager.isNotificationsEnabled) { newValue in
                        notificationManager.handleNotificationToggle(isEnabled: newValue)
                    }
                } header: {
                    Text("Personal Settings")
                } footer: {
                    Text("Workout reminders will notify you if you haven't trained for 2 days to help maintain your streak")
                }
                .listRowBackground(themeManager.colors.secondary)
                
                // Appearance
                Section("Appearance") {
                    ForEach(ThemeMode.allCases, id: \.self) { theme in
                        HStack {
                            Text(theme.rawValue.capitalized)
                                .foregroundColor(themeManager.colors.foreground)
                            Spacer()
                            if themeManager.currentTheme == theme {
                                Image(systemName: "checkmark")
                                    .foregroundColor(themeManager.colors.foreground)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                analyticsManager.logEvent(name: "ThemeChoosen", parameters: ["ThemeChoosen_var" : theme.rawValue])
                                themeManager.currentTheme = theme
                            }
                        }
                    }
                }
                .listRowBackground(themeManager.colors.secondary)
                
                // App Integration
                Section {
                    HStack {
                        Label("Apple Health", systemImage: "heart.fill")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("soon")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Label("Community", systemImage: "person.3.fill")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("soon")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Label("Custom Sets", systemImage: "list.bullet")
                            .foregroundColor(.gray)
                        Spacer()
                        Text("soon")
                            .foregroundColor(.gray)
                    }
                    
                }
                .listRowBackground(themeManager.colors.lightPink)

                
                // Support & Social
                Section {
                    Button(action: {
                        if let writeReviewURL = URL(string: "https://apps.apple.com/app/id6738701776?action=write-review") {
                            UIApplication.shared.open(writeReviewURL)
                        }
                    }) {
                        HStack {
                            Label("Give us 5 Stars", systemImage: "star.fill")
                                .underline()
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(themeManager.colors.accent)
                        }
                    }
                    
//                    Button(action: {
//                        if let url = URL(string: "https://instagram.com/boxing_footwork_app") {
//                            UIApplication.shared.open(url)
//                        }
//                    }) {
//                        HStack {
//                            Label("Instagram", systemImage: "camera.fill")
//                            Spacer()
//                            Image(systemName: "arrow.up.right")
//                                .foregroundColor(themeManager.colors.accent)
//                        }
//                    }
                    
                    Button(action: {
                        if let url = URL(string: "https://instagram.com/kuznetsov_vanche") {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        HStack {
                            Label("Coach's Instagram", systemImage: "camera.fill")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(themeManager.colors.accent)
                        }
                    }
                    
                    Button(action: {
                        showingFeedbackSheet = true
                    }) {
                        HStack {
                            Label("Feedback", systemImage: "envelope.fill")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(themeManager.colors.accent)
                        }
                    }
                }
                .listRowBackground(themeManager.colors.secondary)

                
                // App Info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.appVersionString)
                            .foregroundColor(themeManager.colors.accent)
                    }
                }
                .listRowBackground(themeManager.colors.secondary)

                // Debug Section
//                
//                Section("Debug") {
//                    Button(action: {
//                        showingCustomRating = true
//                    }) {
//                        HStack {
//                            Label("Test Rating Screen", systemImage: "star.circle")
//                                .foregroundColor(.orange)
//                            Spacer()
//                            Image(systemName: "arrow.up.right")
//                                .foregroundColor(themeManager.colors.accent)
//                        }
//                    }
//                }
//                .listRowBackground(themeManager.colors.secondary)
               

                // Boxing Experience Section
                Section(header: Text("Workout Settings")) {
                    // Boxing Experience Picker
                    HStack {
                        Text("Boxing Experience")
                        Spacer()
                        Picker("", selection: $userProfile.boxingExperience) {
                            ForEach(UserProfile.BoxingExperience.allCases, id: \.self) { level in
                                Text(level.rawValue).tag(level)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .onChange(of: userProfile.boxingExperience) { _ in
                            saveProfile()
                        }
                    }
                    
                    // Rest Time Picker
                    HStack {
                        Text("Rest Time")
                        Spacer()
                        Picker("", selection: $settings.restTime) {
                            ForEach([15, 30, 45, 60, 75, 90, 105, 120], id: \.self) { seconds in
                                Text("\(seconds) seconds").tag(seconds)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
                .listRowBackground(themeManager.colors.secondary)

            }
            .navigationTitle("Profile")
            .scrollContentBackground(.hidden)
            .background(themeManager.colors.background)
        }
        .sheet(isPresented: $showingFeedbackSheet) {
            FeedbackView()
        }
        .sheet(isPresented: $showingPaywall) {
            RevenueCatPaywall()
                .environmentObject(subscriptionManager)
        }
        .sheet(isPresented: $showingCustomRating) {
            CustomRatingView()
        }
        .onAppear {
            Task {
                await subscriptionManager.updatePurchasedSubscriptions()
            }
        }
        .onDisappear {
            saveProfile()
        }
    }
    
    private func saveProfile() {
        dataManager.saveUserProfile(userProfile)
    }
}

// Helper extension to get app version
extension Bundle {
    var appVersionString: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

// Feedback View
struct FeedbackView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var feedbackText = ""
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tell us what you think")) {
                    TextEditor(text: $feedbackText)
                        .frame(height: 150)
                        .foregroundColor(themeManager.colors.foreground)
                }
                .listRowBackground(themeManager.colors.secondary)
            }
            .scrollContentBackground(.hidden)
            .background(themeManager.colors.background)
            .navigationTitle("Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Send") {
                        sendFeedback()
                        dismiss()
                    }
                    .disabled(feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func sendFeedback() {
        // TODO: Implement feedback sending logic
        print("Sending feedback: \(feedbackText)")
    }
}

// Personal Goal View
struct PersonalGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("weeklyGoal") private var weeklyGoal = 3
    
    var body: some View {
        Form {
            Section(header: Text("Weekly Workout Goal")) {
                Stepper(value: $weeklyGoal, in: 1...7) {
                    Text("\(weeklyGoal) workouts per week")
                }
            }
            
            Section(footer: Text("This helps us track your progress and consistency")) {
                // Additional goal settings can go here
            }
        }
        .navigationTitle("Personal Goal")
        .navigationBarTitleDisplayMode(.inline)
    }
} 

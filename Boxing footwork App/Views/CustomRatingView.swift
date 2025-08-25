import SwiftUI
import MessageUI

struct CustomRatingView: View {
    @State private var selectedRating: Int = 0
    @State private var showingEmailComposer = false
    @State private var showingEmailAlert = false
    @State private var shouldDismissAfterEmail = false
    @State private var isAnimated = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @StateObject private var dataManager = DataManager.shared
    private let analyticsManager = AnalyticsManager.shared
    
    var body: some View {
        ZStack {
            // Gradient background instead of black
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black.opacity(0.95),
                    Color.purple.opacity(0.3),
                    Color.black.opacity(0.95)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                // Animated boxing gloves or app icon
                VStack(spacing: 8) {
                    Image("glove")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 120, height: 120)
                        .scaleEffect(isAnimated ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: isAnimated)
                }
                .padding(.bottom, 16)
                
                // Compelling, personalized copy
                VStack(spacing: 16) {
                    Text("You're crushing it! 💪")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Help us make the app much better!")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white.opacity(0.95))
                        .multilineTextAlignment(.center)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                
                Text("⭐⭐⭐⭐⭐")
                .font(.system(size: 16))
                .padding(.horizontal, 20)
                .multilineTextAlignment(.center)
                
                // Enhanced star rating with better visual appeal
                VStack(spacing: 16) {
                    Text("How would you rate your experience?")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                    
                    HStack(spacing: 12) {
                        ForEach(1...5, id: \.self) { index in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    selectedRating = index
                                }
                                // Haptic feedback for better UX
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                analyticsManager.logEvent(name: "CustomRating_StarSelected", parameters: ["Rating": index])
                            }) {
                                ZStack {
                                    // Glow effect for selected stars
                                    if selectedRating >= index {
                                        Circle()
                                            .fill(Color.yellow.opacity(0.3))
                                            .frame(width: 60, height: 60)
                                            .blur(radius: 8)
                                    }
                                    
                                    // Star
                                    Image(systemName: selectedRating >= index ? "star.fill" : "star")
                                        .font(.system(size: 36, weight: .medium))
                                        .foregroundColor(selectedRating >= index ? .yellow : .gray.opacity(0.5))
                                        .scaleEffect(selectedRating >= index ? 1.1 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedRating)
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Enhanced submit button with better copy
                VStack(spacing: 12) {
                    Button(action: {
                        handleSubmit()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "star.bubble.fill")
                                .font(.system(size: 16))
                            Text("Quick Feedback")
                        }
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(selectedRating > 0 ? .black : .gray)
                        .frame(maxWidth: 280)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .fill(
                                    selectedRating > 0 ?
                                    LinearGradient(
                                        gradient: Gradient(colors: [.yellow, .orange.opacity(0.8)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ) :
                                    LinearGradient(
                                        gradient: Gradient(colors: [.gray.opacity(0.3), .gray.opacity(0.3)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: selectedRating > 0 ? .yellow.opacity(0.4) : .clear, radius: 8, x: 0, y: 4)
                        )
                        .scaleEffect(selectedRating > 0 ? 1.0 : 0.95)
                        .animation(.easeInOut(duration: 0.2), value: selectedRating)
                    }
                    .disabled(selectedRating == 0)
                    
                    // Quick motivation text
                    if selectedRating > 0 {
                        Text(selectedRating >= 4 ? "Takes just 30 seconds ⚡" : "Help us improve your experience")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.7))
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: selectedRating)
                
                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                isAnimated = true
            }
        }
        .sheet(isPresented: $showingEmailComposer) {
            if MFMailComposeViewController.canSendMail() {
                EmailComposerView(
                    subject: "Feedback for Boxing Footwork App",
                    body: "Hi,\n\nI'd like to share my feedback to help improve the app:\n\n",
                    recipients: ["boxingfootworkapp@gmail.com"]
                )
            }
        }
        .alert("Email Not Available", isPresented: $showingEmailAlert) {
            Button("OK") { 
                dismiss()
            }
        } message: {
            Text("Your feedback email address has been copied to clipboard.\n\nPlease send your feedback to:\nboxingfootworkapp@gmail.com")
        }
        .onChange(of: showingEmailComposer) { isShowing in
            if !isShowing && shouldDismissAfterEmail {
                shouldDismissAfterEmail = false
                dismiss()
            }
        }
    }
    
    private func handleSubmit() {
        analyticsManager.logEvent(name: "CustomRating_Submitted", parameters: ["Rating": selectedRating])
        
        // Mark as completed so it won't show again
        dataManager.markCustomReviewAsShown()
        
        if selectedRating >= 4 {
            // Direct to App Store for 4-5 stars
            analyticsManager.logEvent(name: "CustomRating_AppStoreRedirect", parameters: ["Rating": selectedRating])
            openAppStoreReview()
            dismiss()
        } else {
            // Handle feedback for 1-3 stars
            analyticsManager.logEvent(name: "CustomRating_FeedbackRequested", parameters: ["Rating": selectedRating])
            
            if MFMailComposeViewController.canSendMail() {
                shouldDismissAfterEmail = true
                showingEmailComposer = true
            } else {
                // Fallback: Copy email to clipboard and show instructions
                UIPasteboard.general.string = "boxingfootworkapp@gmail.com"
                showingEmailAlert = true
                // Don't dismiss here - let the alert handle it
            }
        }
    }
    
    private func openAppStoreReview() {
        // Replace with your actual App Store ID
        let appStoreID = "id6738701776" // You need to replace this with your actual App Store ID
        
        if let url = URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                // Fallback to general App Store page
                if let fallbackURL = URL(string: "https://apps.apple.com/app/id\(appStoreID)") {
                    UIApplication.shared.open(fallbackURL)
                }
            }
        }
    }
}

// Email Composer View
struct EmailComposerView: UIViewControllerRepresentable {
    let subject: String
    let body: String
    let recipients: [String]
    
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        composer.setSubject(subject)
        composer.setMessageBody(body, isHTML: false)
        composer.setToRecipients(recipients)
        return composer
    }
    
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: EmailComposerView
        
        init(_ parent: EmailComposerView) {
            self.parent = parent
        }
        
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            controller.dismiss(animated: true)
        }
    }
}

#Preview {
    CustomRatingView()
} 

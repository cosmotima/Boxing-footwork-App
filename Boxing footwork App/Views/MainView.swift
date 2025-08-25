import SwiftUI
import SuperwallKit

struct MainView: View {
    @State private var showPaywall = false
    @StateObject private var dataManager = DataManager.shared
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.requestReview) var requestReview
    @State private var hasCheckedPaywall = false
    private let analyticsManager = AnalyticsManager.shared
    private let superWallManager = SuperWallManager.shared

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    DateHeader()
                    
                    MainCarouselSection(
                        title: "FOR YOU",
                        sets: dataManager.exerciseSets.filter { $0.category == .popular }
                    )
                    
                    CompactSection(
                        title: "SOVIET STYLE",
                        sets: dataManager.exerciseSets.filter { $0.category == .sovietstyle }
                    )
                    
                    CompactSection(
                        title: "ENDURANCE",
                        sets: dataManager.exerciseSets.filter { $0.category == .endurance }
                    )
                    
                    CompactSection(
                        title: "SPEED",
                        sets: dataManager.exerciseSets.filter { $0.category == .speed }
                    )
                    
                    CompactSection(
                        title: "OTHERS",
                        sets: dataManager.exerciseSets.filter { $0.category == .others }
                    )
                }
                .padding()
            }
            .background(themeManager.colors.background)
            .foregroundColor(themeManager.colors.foreground)
        }
        .onChange(of: showPaywall) { isShowing in
            if isShowing && subscriptionManager.isSubscribed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    requestReview()
                }
            }
        }
    }
}

struct MainCarouselSection: View {
    @EnvironmentObject var themeManager: ThemeManager
    let title: String
    let sets: [ExerciseSet]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(themeManager.colors.foreground)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(sets) { set in
                        GeometryReader { geometry in
                            MainSetCard(set: set)
                                .scaleEffect(calculateScale(geometry))
                        }
                        .frame(width: 280, height: 280)
                    }
                }
                .padding(.horizontal, 20)
            }
            .frame(height: 300)
        }
    }
    
    private func calculateScale(_ geometry: GeometryProxy) -> CGFloat {
        let midPoint = UIScreen.main.bounds.width / 2
        let itemMidPoint = geometry.frame(in: .global).midX
        let distance = abs(midPoint - itemMidPoint)
        let scale = 1 - (distance / UIScreen.main.bounds.width * 0.3)
        return min(max(scale, 0.8), 1.0)
    }
}

struct MainSetCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    @StateObject private var dataManager = DataManager.shared
    @Environment(\.requestReview) var requestReview

    let set: ExerciseSet
    @State private var showingDetail = false
    @State private var showingPaywall = false
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    private let superWallManager = SuperWallManager.shared

    
    var body: some View {
        Button(action: {
            if set.isPremium && !subscriptionManager.hasActiveSubscription {
                Superwall.shared.register(event: "campaign_trigger", feature: {
                    Task {
                        let _ = await subscriptionManager.updatePurchasedSubscriptions()
                        if subscriptionManager.hasActiveSubscription == true {
                            requestReview()
                        }
                    }
                })
                
                
            } else {
                showingDetail = true
            }
        }) {
            VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(set.name)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(themeManager.colors.foreground)
                            
                            if set.isPremium && subscriptionManager.showPremiumLocks {
                                Spacer()
                                Image(systemName: "crown.fill")
                                    .foregroundColor(.yellow)
                                    .padding(8)
                            }
                        }
                        
                        Text("\(dataManager.calculateTotalWorkoutTime(for: set) / 60) minutes")
                            .font(.system(size: 16))
                            .foregroundColor(themeManager.colors.accent)
                    }
                    
                    // Grid of exercise thumbnails (limited to 6)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(Array(dataManager.getExercisesForSet(set).prefix(6)), id: \.id) { exercise in
                            ExerciseThumbnail(photoURL: exercise.photoURL)
                        }
                    }
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(themeManager.colors.secondary)
//            .overlay(
//                RoundedRectangle(cornerRadius: 25)
//                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
//            )
            .cornerRadius(25)
        }
        .fullScreenCover(isPresented: $showingDetail) {
            ExerciseSetDetailView(set: set)
        }
//        .sheet(isPresented: $showingPaywall) {
//            RevenueCatPaywall()
//                .environmentObject(subscriptionManager)
//        }
    }
}

struct CompactSection: View {
    let title: String
    let sets: [ExerciseSet]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 24, weight: .bold))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(sets) { set in
                        CompactSetCard(set: set)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

struct CompactSetCard: View {
    @EnvironmentObject var themeManager: ThemeManager
    let set: ExerciseSet
    @State private var showingDetail = false
    @State private var showingPaywall = false
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    private let superWallManager = SuperWallManager.shared
    @StateObject private var dataManager = DataManager.shared
    
    @Environment(\.requestReview) var requestReview
    
    var body: some View {
        Button(action: {
            if set.isPremium && subscriptionManager.showPremiumLocks {
                Superwall.shared.register(event: "campaign_trigger", feature: {
                    //ReviewManager.shared.requestReview()
                    Task {
                        let _ = await subscriptionManager.updatePurchasedSubscriptions()
                        if subscriptionManager.hasActiveSubscription == true {
                            requestReview()
                        }
                    }
                })
            } else {
                showingDetail = true
            }
        }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(set.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(themeManager.colors.foreground)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Text("\(dataManager.calculateTotalWorkoutTime(for: set) / 60) minutes")
                        .font(.system(size: 16))
                        .foregroundColor(themeManager.colors.accent)
                    if set.isPremium && subscriptionManager.showPremiumLocks {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                            .padding(.leading, 4)
                    }
                }
            }
            .frame(width: 150)
            .frame(minHeight: 80)
            .padding()
            .background(themeManager.colors.secondary)
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
//            )
            .cornerRadius(16)
        }
        .fullScreenCover(isPresented: $showingDetail) {
            ExerciseSetDetailView(set: set)
        }
//        .sheet(isPresented: $showingPaywall) {
//            RevenueCatPaywall()
//                .environmentObject(subscriptionManager)
//        }
    }
}

struct ExerciseThumbnail: View {
    let photoURL: String
    
    var body: some View {
        #if DEBUG
        print("Attempting to load image: \(photoURL)")
        #endif
        
        return Group {
            if let image = UIImage(named: photoURL) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
    }
} 

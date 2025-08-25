import SwiftUI

struct StatsInfoSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Example Section
                    VStack(spacing: 16) {
                        Text("Example")
                            .font(.title2)
                            .fontWeight(.bold)
                            ConsistencyExampleView(percentage: 80)
                                .frame(height: 200)
                                .padding(.vertical)
                        Text("This shows 80% consistency rate:")
                            .foregroundColor(.gray)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("• 8 workouts completed")
                                .foregroundColor(.gray)
                            Text("• Maximum possible: 10 workouts")
                                .foregroundColor(.gray)
                            Text("• (8 ÷ 10) × 100% = 80%")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Divider()
                        .background(Color.gray)
                    
                    // Consistency Section
                    InfoSection(
                        title: "Consistency Rate",
                        description: "Your consistency rate shows how regularly you work out over the last 30 days.",
                        items: [
                            "Maximum workouts: 10 per 30 days",
                            "Rate = (Your workouts / 10) × 100%",
                            "Green: 55-100% - Excellent consistency",
                            "Yellow: 20-54% - Good consistency",
                            "Red: 0-19% - Needs improvement"
                        ]
                    )
                    
                    Divider()
                        .background(Color.gray)
                    
                    // Streak Section
                    InfoSection(
                        title: "Workout Streak",
                        description: "A streak measures your consistent workout pattern.",
                        items: [
                            "Streak starts: Complete 2 workouts within 2 days",
                            "Maintain streak: Keep max 2 days between workouts",
                            "Break streak: More than 2 days without workout",
                            "Example: Mon(✓) → Wed(✓) starts streak",
                            "Example: Mon(✓) → Thu(✗) breaks streak"
                        ]
                    )
                }
                .padding()
            }
            .navigationTitle("Consistency Rate Rules")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ConsistencyExampleView: View {
    let percentage: Double
    @State private var progressAnimation: Double = 0
    
    var body: some View {
        ZStack {
            // Background Circle
            Circle()
                .stroke(Color(white: 0.15), lineWidth: 25)
            
            // Progress Circle
            Circle()
                .trim(from: 0, to: progressAnimation)
                .stroke(
                    Color.green,
                    style: StrokeStyle(
                        lineWidth: 25,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
            
            // Progress Indicator
            Circle()
                .fill(Color.green)
                .frame(width: 12, height: 12)
                .offset(y: -100)
                .rotationEffect(.degrees(360 * progressAnimation))
            
            // Central Text
            VStack(spacing: 8) {
                Text("\(Int(percentage))%")
                    .font(.system(size: 48, weight: .bold))
                Text("8/10 workouts")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                progressAnimation = percentage / 100
            }
        }
    }
}

struct InfoSection: View {
    let title: String
    let description: String
    let items: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(description)
                .foregroundColor(.gray)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundColor(.gray)
                            .padding(.top, 8)
                        
                        Text(item)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
} 

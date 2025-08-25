import SwiftUI

struct OnboardingConsistencyView: View {
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text("Track Your Progress")
                    .font(.system(size: 28, weight: .bold))
                    .multilineTextAlignment(.center)
                
                Text("Stay motivated by tracking your workout consistency")
                    .font(.system(size: 17))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.top, 40)
            
            // Consistency Example
            VStack(spacing: 16) {
                ConsistencyExampleView(percentage: 85)
                    .frame(height: 200)
                    .padding(.vertical)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("How it works:")
                        .font(.system(size: 17, weight: .bold))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        BulletPoint("Complete workouts to build your consistency")
                        BulletPoint("Green circle (55-100%): Excellent")
                        BulletPoint("Yellow circle (20-54%): Good")
                        BulletPoint("Red circle (0-19%): Keep pushing!")
                    }
                }
                .padding(.horizontal, 32)
            }
            
            Spacer()
            
            // Next Button
            Button(action: onContinue) {
                Text("CONTINUE")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.white)
                    )
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .foregroundColor(.white)
    }
}

struct BulletPoint: View {
    let text: String
    
    init(_ text: String) {
        self.text = text
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.gray)
                .frame(width: 6, height: 6)
                .padding(.top, 8)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.gray)
        }
    }
} 

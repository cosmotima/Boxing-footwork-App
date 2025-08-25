import SwiftUI

struct OnboardingChoiceView: View {
    let question: String
    let subtitle: String
    let options: [String]
    let onContinue: ([String]) -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var selectedOptions: Set<String> = []
    
    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text(question)
                    .font(.system(size: 24, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(themeManager.colors.foreground)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(subtitle)
                    .font(.system(size: 17))
                    .foregroundColor(themeManager.colors.accent)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            
            // Options
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(options, id: \.self) { option in
                        Button(action: { toggleSelection(option) }) {
                            HStack {
                                Text(option)
                                    .font(.system(size: 17))
                                    .foregroundColor(.white)
                                Spacer()
                                
                                if selectedOptions.contains(option) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.white)
                                        .font(.system(size: 17, weight: .bold))
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedOptions.contains(option) ? Color(white: 0.4) : Color(white: 0.2))
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            Spacer()
            
            // Next Button
            Button(action: {
                onContinue(Array(selectedOptions))
                                          
            }) {
                Text("Continue")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(!selectedOptions.isEmpty ? Color.white : Color(white: 0.3))
                    )
            }
            .disabled(selectedOptions.isEmpty)
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .foregroundColor(.white)
    }
    
    private func toggleSelection(_ option: String) {
        if selectedOptions.contains(option) {
            selectedOptions.remove(option)
        } else {
            selectedOptions.insert(option)
        }
    }
} 

import SwiftUI

struct HeightInputView: View {
    @Binding var height: Double
    @Binding var heightUnit: UserProfile.HeightUnit
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    // Reduced predefined height options
    private let cmOptions: [Double] = [155, 160, 165, 170, 175, 180, 185, 190, 195, 200]
    private let feetOptions: [Double] = [5.1, 5.3, 5.5, 5.7, 5.9, 6.1, 6.3, 6.5, 6.7]
    
    var body: some View {
        ZStack {
            themeManager.colors.background.ignoresSafeArea()
            
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    themeManager.colors.background,
                    themeManager.colors.background.opacity(0.8),
                    themeManager.colors.background.opacity(0.6)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Main content with fixed layout
            VStack(spacing: 0) {
                // Header with icon
                VStack(spacing: 8) {
                    Image(systemName: "ruler")
                        .font(.system(size: 40))
                        .foregroundColor(themeManager.colors.accent)
                        .padding(.bottom, 8)
                    
                    Text("What is your height?")
                        .font(.system(size: 26, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text("This helps us personalize your training")
                        .font(.system(size: 17))
                        .foregroundColor(themeManager.colors.accent)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 30)
                .padding(.bottom, 20)
                .padding(.horizontal, 20)
                
                // Unit toggle with improved styling
                Picker("Unit", selection: $heightUnit) {
                    ForEach(UserProfile.HeightUnit.allCases, id: \.self) { unit in
                        Text(unit.label.uppercased())
                            .tag(unit)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 40)
                .padding(.bottom, 10)
                .onChange(of: heightUnit) { newUnit in
                    // Convert height when changing units
                    if newUnit == .cm && height < 100 {
                        // Convert from feet to cm (approximate middle value)
                        height = 175
                    } else if newUnit == .feet && height > 100 {
                        // Convert from cm to feet (approximate middle value)
                        height = 5.9
                    }
                }
                
                // Height options with improved styling
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        let options = heightUnit == .cm ? cmOptions : feetOptions
                        
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                height = option
                            }) {
                                HStack {
                                    Text(formatHeight(option))
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    if height == option {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(themeManager.colors.accent)
                                            .font(.system(size: 20))
                                    }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(height == option ? 
                                              Color(white: 0.3) : 
                                              Color(white: 0.15))
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(
                                            height == option ? themeManager.colors.accent : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 2)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                .padding(.bottom, 10)
                
                // Continue button with improved styling - fixed at bottom
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onContinue()
                }) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 29)
                                .fill(
                                    height > 0 ? 
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.white, Color.white.opacity(0.9)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ) : 
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(white: 0.3), Color(white: 0.3)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .shadow(color: height > 0 ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(height <= 0)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
        .onAppear {
            // Set default height if not already set
            if height <= 0 {
                height = heightUnit == .cm ? 175 : 5.9
            }
        }
    }
    
    private func formatHeight(_ value: Double) -> String {
        if heightUnit == .cm {
            return "\(Int(value)) \(heightUnit.label)"
        } else {
            let feet = Int(value)
            let inches = Int((value - Double(feet)) * 10)
            return "\(feet)'\(inches)\" (\(heightUnit.label))"
        }
    }
} 

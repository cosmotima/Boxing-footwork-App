import SwiftUI

struct WeightInputView: View {
    @Binding var weight: Double
    @Binding var weightUnit: UserProfile.WeightUnit
    let onContinue: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    // Reduced predefined weight options
    private let kgOptions: [Double] = [55, 60, 65, 70, 75, 80, 85, 90, 95, 100, 105, 110]
    private let lbsOptions: [Double] = [120, 130, 140, 150, 160, 170, 180, 190, 200, 210, 220, 230, 240]
    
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
                    Image(systemName: "scalemass.fill")
                        .font(.system(size: 40))
                        .foregroundColor(themeManager.colors.accent)
                        .padding(.bottom, 8)
                    
                    Text("What is your weight?")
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
                Picker("Unit", selection: $weightUnit) {
                    ForEach(UserProfile.WeightUnit.allCases, id: \.self) { unit in
                        Text(unit.label.uppercased())
                            .tag(unit)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 40)
                .padding(.bottom, 10)
                .onChange(of: weightUnit) { newUnit in
                    // Convert weight when changing units
                    if newUnit == .kg && weight > 90 {
                        // Convert from lbs to kg (approximate middle value)
                        weight = 75
                    } else if newUnit == .lbs && weight < 90 {
                        // Convert from kg to lbs (approximate middle value)
                        weight = 165
                    }
                }
                
                // Weight options with improved styling
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        let options = weightUnit == .kg ? kgOptions : lbsOptions
                        
                        ForEach(options, id: \.self) { option in
                            Button(action: {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                weight = option
                            }) {
                                HStack {
                                    Text("\(Int(option)) \(weightUnit.label)")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    if weight == option {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(themeManager.colors.accent)
                                            .font(.system(size: 20))
                                    }
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(weight == option ? 
                                              Color(white: 0.3) : 
                                              Color(white: 0.15))
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(
                                            weight == option ? themeManager.colors.accent : Color.clear,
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
                                    weight > 0 ? 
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
                                .shadow(color: weight > 0 ? Color.white.opacity(0.3) : Color.clear, radius: 5, x: 0, y: 2)
                        )
                }
                .disabled(weight <= 0)
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .foregroundColor(.white)
        .onAppear {
            // Set default weight if not already set
            if weight <= 0 {
                weight = weightUnit == .kg ? 75 : 165
            }
        }
    }
} 

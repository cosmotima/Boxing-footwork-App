import SwiftUI

struct HeightWeightInputView: View {
    @Binding var height: Double
    @Binding var heightUnit: UserProfile.HeightUnit
    @Binding var weight: Double
    @Binding var weightUnit: UserProfile.WeightUnit
    let onContinue: () -> Void
    let onSkip: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    // Height options
    private let cmOptions: [Double] = [155, 160, 165, 170, 175, 180, 185, 190, 195, 200]
    private let feetOptions: [Double] = [2, 3, 4, 5, 6, 7]
    private let inchesOptions: [Int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
    
    // Weight options
    private let kgOptions: [Double] = [55, 60, 65, 70, 75, 80, 85, 90, 95, 100, 105, 110]
    private let lbsOptions: [Double] = [120, 130, 140, 150, 160, 170, 180, 190, 200, 210, 220, 230, 240]
    
    @State private var selectedFeet: Int = 5
    @State private var selectedInches: Int = 9
    
    // Custom initializer to avoid ambiguity
    init(height: Binding<Double>, heightUnit: Binding<UserProfile.HeightUnit>, 
         weight: Binding<Double>, weightUnit: Binding<UserProfile.WeightUnit>, 
         onContinue: @escaping () -> Void, onSkip: @escaping () -> Void) {
        self._height = height
        self._heightUnit = heightUnit
        self._weight = weight
        self._weightUnit = weightUnit
        self.onContinue = onContinue
        self.onSkip = onSkip
    }
    
    var body: some View {
        ZStack {
            themeManager.colors.background.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // Back button space
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 6)
                
                // Title aligned to top left (like reference)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Height & weight")
                        .font(.system(size: 34, weight: .regular))
                        .foregroundColor(.white)
                    
                    Text("We’ll use this to adjust the intensity")
                        .font(.system(size: 17))
                        .foregroundColor(Color(.lightGray))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
                
                // Unit toggle (Imperial/Metric)
                Picker("Unit", selection: Binding(
                    get: { 
                        heightUnit == .cm ? "Metric" : "Imperial"
                    },
                    set: { newValue in
                        if newValue == "Metric" {
                            heightUnit = .cm
                            weightUnit = .kg
                            // Convert to metric if needed
                            if height < 100 {
                                height = 175 // Default cm value
                            }
                            if weight < 100 {
                                weight = 75 // Default kg value
                            }
                        } else {
                            heightUnit = .feet
                            weightUnit = .lbs
                            // Convert to imperial if needed
                            if height > 100 {
                                // Convert feet and inches
                                selectedFeet = 5
                                selectedInches = 9
                                height = Double(selectedFeet) + Double(selectedInches) / 12.0
                            }
                            if weight > 100 {
                                weight = 165 // Default lbs value
                            }
                        }
                    }
                )) {
                    Text("Imperial").tag("Imperial")
                    Text("Metric").tag("Metric")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                
                // Height and Weight labels
                HStack(spacing: 0) {
                    Text("Height")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 20)
                    
                    Text("Weight")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 20)
                }
                .padding(.bottom, 10)
                
                // Height and Weight pickers
                HStack(alignment: .top, spacing: 0) {
                    // Height picker(s)
                    VStack {
                        if heightUnit == .cm {
                            // CM picker
                            Picker("", selection: $height) {
                                ForEach(cmOptions, id: \.self) { value in
                                    Text("\(Int(value))").tag(value)
                                }
                            }
                            .pickerStyle(WheelPickerStyle())
                            .frame(height: 200)
                            .compositingGroup()
                            .clipped()
                            
                            // Label for cm
                            Text("cm")
                                .font(.system(size: 17))
                                .foregroundColor(.gray)
                                .padding(.top, 8)
                        } else {
                            // Feet & inches picker
                            HStack(spacing: 10) {
                                // Feet picker
                                VStack {
                                    Picker("", selection: $selectedFeet) {
                                        ForEach(feetOptions, id: \.self) { value in
                                            Text("\(Int(value))").tag(Int(value))
                                        }
                                    }
                                    .pickerStyle(WheelPickerStyle())
                                    .frame(height: 200)
                                    .compositingGroup()
                                    .clipped()
                                    .onChange(of: selectedFeet) { newValue in
                                        height = Double(newValue) + Double(selectedInches) / 12.0
                                    }
                                    
                                    Text("ft")
                                        .font(.system(size: 17))
                                        .foregroundColor(.gray)
                                        .padding(.top, 8)
                                }
                                
                                // Inches picker
                                VStack {
                                    Picker("", selection: $selectedInches) {
                                        ForEach(inchesOptions, id: \.self) { value in
                                            Text("\(value)").tag(value)
                                        }
                                    }
                                    .pickerStyle(WheelPickerStyle())
                                    .frame(height: 200)
                                    .compositingGroup()
                                    .clipped()
                                    .onChange(of: selectedInches) { newValue in
                                        height = Double(selectedFeet) + Double(newValue) / 12.0
                                    }
                                    
                                    Text("in")
                                        .font(.system(size: 17))
                                        .foregroundColor(.gray)
                                        .padding(.top, 8)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Weight picker
                    VStack {
                        Picker("", selection: $weight) {
                            if weightUnit == .kg {
                                ForEach(kgOptions, id: \.self) { value in
                                    Text("\(Int(value))").tag(value)
                                }
                            } else {
                                ForEach(lbsOptions, id: \.self) { value in
                                    Text("\(Int(value))").tag(value)
                                }
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(height: 200)
                        .compositingGroup()
                        .clipped()
                        
                        // Label for weight unit
                        Text(weightUnit == .kg ? "kg" : "lb")
                            .font(.system(size: 17))
                            .foregroundColor(.gray)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Continue button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onContinue()
                } ) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 29)
                                .fill(Color.white)
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                
                // Skip button
                Button(action: {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onSkip()
                }) {
                    Text("Skip")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(.lightGray))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            // Set defaults if needed
            if height <= 0 {
                height = heightUnit == .cm ? 175 : 5.9
            }
            if weight <= 0 {
                weight = weightUnit == .kg ? 75 : 165
            }
            
            // Initialize feet and inches from height if in imperial
            if heightUnit == .feet {
                selectedFeet = Int(height)
                selectedInches = Int((height - Double(selectedFeet)) * 12.0)
            }
        }
    }
} 

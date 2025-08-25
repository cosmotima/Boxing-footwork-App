import SwiftUI

struct ThemeOptionButton: View {
    let theme: ThemeMode
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading) {
                    Text(theme.rawValue.capitalized)
                        .font(.headline)
                    Text(themeDescription)
                        .font(.subheadline)
                        .foregroundColor(themeManager.colors.accent)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(themeManager.colors.foreground)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(themeManager.colors.secondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? themeManager.colors.foreground : .clear, lineWidth: 2)
                    )
            )
        }
    }
    
    private var themeDescription: String {
        switch theme {
        case .classic:
            return "Classic dark theme"
        case .nature:
            return "Green and pink nature theme"
        }
    }
} 

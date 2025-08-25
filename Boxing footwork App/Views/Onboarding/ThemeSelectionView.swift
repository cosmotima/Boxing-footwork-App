import SwiftUICore
import SwiftUI

struct ThemeSelectionView: View {
    @EnvironmentObject var themeManager: ThemeManager
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            VStack(spacing: 8) {
                Text("Choose Your Style")
                    .font(.system(size: 24, weight: .bold))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("Select the color theme that suits you best")
                    .font(.system(size: 17))
                    .foregroundColor(themeManager.colors.accent)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            Spacer()
            // Theme Options in a row
            HStack(spacing: 16) {
                ForEach(ThemeMode.allCases, id: \.self) { theme in
                    ThemeOptionSquare(
                        theme: theme,
                        isSelected: themeManager.currentTheme == theme,
                        action: {
                            withAnimation {
                                themeManager.currentTheme = theme
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            // Continue Button
            Button(action: onContinue) {
                Text("Continue")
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
        .background(themeManager.colors.background)
        .foregroundColor(themeManager.colors.foreground)
    }
}

struct ThemeOptionSquare: View {
    let theme: ThemeMode
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                // Theme Icon
                Image(systemName: themeIcon(for: theme))
                    .font(.system(size: 32))
                    .foregroundColor(themeManager.colors.foreground)
                
                // Theme Name
                Text(themeDisplayName(for: theme))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(themeManager.colors.foreground)
                    .multilineTextAlignment(.center)
                
                // Selection Indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(themeManager.colors.foreground)
                        .font(.system(size: 24))
                }
            }
            .frame(width: 140, height: 140)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? themeManager.colors.secondary : Color(white: 0.2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? themeManager.colors.foreground : Color.clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
        }
    }
    
    private func themeIcon(for theme: ThemeMode) -> String {
        switch theme {
        case .classic:
            return "moon.fill"
        case .nature:
            return "leaf.fill"
        }
    }
    
    private func themeDisplayName(for theme: ThemeMode) -> String {
        switch theme {
        case .classic:
            return "Classic\nDark"
        case .nature:
            return "Nature\nGreen"
        }
    }
} 

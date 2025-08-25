import SwiftUICore

struct ThemeViewModifier: ViewModifier {
    @EnvironmentObject private var themeManager: ThemeManager
    
    func body(content: Content) -> some View {
        content
            .foregroundColor(themeManager.colors.foreground)
            .background(themeManager.colors.background)
    }
}

extension View {
    func themedStyle() -> some View {
        modifier(ThemeViewModifier())
    }
} 

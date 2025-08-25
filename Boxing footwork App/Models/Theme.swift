import SwiftUICore

enum ThemeMode: String, CaseIterable {
    case classic
    case nature
}

struct ColorTheme {
    let background: Color
    let foreground: Color
    let accent: Color
    let secondary: Color
    let lightPink: Color
    let linkColor: Color
    let secondAccent: Color
    
    static let classic = ColorTheme(
        background: .black,
        foreground: .white,
        accent: .gray,
        secondary: Color(white: 0.15),
        lightPink: Color(white: 0.15),
        linkColor: Color(.blue),
        secondAccent: Color(white: 0.15)
        

    )
    
    static let nature = ColorTheme(
        background: Color("NatureBackground"), // A dark green color
        foreground: .white,
        accent: Color("NatureAccent"), // A white color
        secondary: Color("NatureSecondary"), // A pink color
        lightPink: Color("NatureLightPink"),
        linkColor: Color(white: 0.15),
        secondAccent: Color(.white)


    )
} 

import SwiftUI

// MARK: - Design System
extension Color {
    static let appTeal = Color(red: 0.0, green: 0.82, blue: 0.82)
    static let appPurple = Color(red: 0.58, green: 0.27, blue: 0.98)
    static let appCoral = Color(red: 1.0, green: 0.38, blue: 0.58)
    static let appMint = Color(red: 0.4, green: 0.95, blue: 0.7)
}

extension LinearGradient {
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appTeal, Color.appPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var solarGradient: LinearGradient {
        LinearGradient(
            colors: [Color.orange, Color.yellow],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // ✅ BEHOBEN: Ungültiger RGB-Wert korrigiert
    static var stromGradient: LinearGradient {
        LinearGradient(
            colors: [Color.yellow, Color.red],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var heatingGradient: LinearGradient {
        LinearGradient(
            colors: [Color.red, Color.orange],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var waterGradient: LinearGradient {
        LinearGradient(
            colors: [Color.blue, Color.appTeal],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var autarkieGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appMint, Color.green],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var coralGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appCoral, Color.red],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct AppTypography {
    static let largeTitle = Font.system(size: 34, weight: .bold)
    static let title1 = Font.system(size: 28, weight: .bold)
    static let title2 = Font.system(size: 22, weight: .bold)
    static let title3 = Font.system(size: 20, weight: .semibold)
    static let headline = Font.system(size: 17, weight: .semibold)
    static let body = Font.system(size: 17, weight: .regular)
    static let callout = Font.system(size: 16, weight: .regular)
    static let subheadline = Font.system(size: 15, weight: .regular)
    static let footnote = Font.system(size: 13, weight: .regular)
    static let caption1 = Font.system(size: 12, weight: .regular)
    static let caption2 = Font.system(size: 11, weight: .regular)
}

struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

struct AppRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
}

// MARK: - ✅ NEU: Wiederverwendbare Card-Komponente
struct AppCard<Content: View>: View {
    let gradient: LinearGradient
    let cornerRadius: CGFloat
    let shadowColor: Color
    let content: Content
    
    init(
        gradient: LinearGradient = LinearGradient.primaryGradient,
        cornerRadius: CGFloat = 16,
        shadowColor: Color = .clear,
        @ViewBuilder content: () -> Content
    ) {
        self.gradient = gradient
        self.cornerRadius = cornerRadius
        self.shadowColor = shadowColor
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(gradient.opacity(0.1))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(gradient.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: shadowColor.opacity(0.15), radius: 8, y: 4)
    }
}

// MARK: - View Extension für einfachere Verwendung
extension View {
    func appCard(
        gradient: LinearGradient = LinearGradient.primaryGradient,
        cornerRadius: CGFloat = 16,
        shadowColor: Color = .clear
    ) -> some View {
        AppCard(gradient: gradient, cornerRadius: cornerRadius, shadowColor: shadowColor) {
            self
        }
    }
}

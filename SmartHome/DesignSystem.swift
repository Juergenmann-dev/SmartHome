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
    
    static var stromGradient: LinearGradient {
        LinearGradient(
            colors: [Color.yellow.opacity(0.8), Color(red: 1.0, green: 0.95, blue: 0.2)],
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

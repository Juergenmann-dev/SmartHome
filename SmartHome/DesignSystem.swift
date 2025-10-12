import SwiftUI

// MARK: - 🎨 Design System
/// Sammlung aller wiederverwendbaren Design-Elemente der App.
/// Enthält Farbdefinitionen, Gradients, Typografie, Abstände,
/// Eckenradien und die zentrale `AppCard`-Komponente.
extension Color {
    /// Hauptfarben für die App – für konsistente Farbverwendung
    static let appTeal = Color(red: 0.0, green: 0.82, blue: 0.82)
    static let appPurple = Color(red: 0.58, green: 0.27, blue: 0.98)
    static let appCoral = Color(red: 1.0, green: 0.38, blue: 0.58)
    static let appMint = Color(red: 0.4, green: 0.95, blue: 0.7)
}

// MARK: - 🌈 Farbverläufe
/// Erweiterung für wiederverwendbare Farbverläufe (Gradients)
/// Jeder Gradient steht für einen Themenbereich im SmartHome:
/// - primary → allgemeine Layouts
/// - solar → Solardaten
/// - strom/heating/water → Energiearten
/// - autarkie → Eigenversorgung
extension LinearGradient {
    
    /// Hauptgradient (türkis → violett)
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appTeal, Color.appPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Solarenergie-Gradient (orange → gelb)
    static var solarGradient: LinearGradient {
        LinearGradient(
            colors: [Color.orange, Color.yellow],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Strom-Gradient (gelb → rot)
    static var stromGradient: LinearGradient {
        LinearGradient(
            colors: [Color.yellow, Color.red],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Heizungs-Gradient (rot → orange)
    static var heatingGradient: LinearGradient {
        LinearGradient(
            colors: [Color.red, Color.orange],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Wasser-Gradient (blau → türkis)
    static var waterGradient: LinearGradient {
        LinearGradient(
            colors: [Color.blue, Color.appTeal],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Autarkie-Gradient (mint → grün)
    static var autarkieGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appMint, Color.green],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    /// Korallen-Gradient (rosa → rot)
    static var coralGradient: LinearGradient {
        LinearGradient(
            colors: [Color.appCoral, Color.red],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - 🧾 Typografie-System
/// Einheitliche Schriftgrößen und Gewichtungen für Überschriften,
/// Titel, Fließtext und Beschriftungen – analog zu Apple-Human-Interface-Guidelines.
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

// MARK: - 📏 Abstände & Layout-Konstanten
/// Vereinheitlichte Abstände für Paddings und Margins.
/// Wird in allen Views für Layout-Konsistenz verwendet.
struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

// MARK: - 🔲 Eckenradien
/// Vordefinierte CornerRadius-Werte für UI-Elemente.
/// Sorgt für einheitliche Rundungen in der gesamten App.
struct AppRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
}

// MARK: - 💎 Wiederverwendbare Card-Komponente
/// Zentrale Container-Komponente für „Glassmorphism“-Design.
/// Wird in allen Views (SmartHome, Statistik, Kosten, Status)
/// für Rahmen, Transparenz-Hintergründe und Schattierung verwendet.
struct AppCard<Content: View>: View {
    
    // MARK: - Eigenschaften
    /// Verwendeter Farbverlauf (z. B. `.primaryGradient`)
    let gradient: LinearGradient
    /// Rundungsradius der Ecken
    let cornerRadius: CGFloat
    /// Schattenfarbe (standardmäßig deaktiviert)
    let shadowColor: Color
    /// Eingebetteter Inhalt (generisch)
    let content: Content
    
    // MARK: - Initialisierung
    /// Erstellt eine neue Karte mit optionalem Gradient, Radius und Schattenfarbe.
    /// Beispiel:
    /// ```swift
    /// VStack { Text("Inhalt") }
    ///     .appCard(gradient: .primaryGradient)
    /// ```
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
    
    // MARK: - Body
    var body: some View {
        content
            // Layer 1: Glassmorphism-Grundfläche (Materialeffekt)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        // Layer 2: Gradient-Overlay (leicht transparent)
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(gradient.opacity(0.1))
                    )
            )
            // Layer 3: Gradient-Border mit transparenter Linie
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(gradient.opacity(0.3), lineWidth: 1)
            )
            // Layer 4: Optionaler Schatten für Tiefenwirkung
            .shadow(color: shadowColor.opacity(0.15), radius: 8, y: 4)
    }
}

// MARK: - 🔧 View-Erweiterung
/// Convenience-Modifier für schnelle Anwendung der `AppCard`.
/// Beispiel:
/// ```swift
/// Text("Beispiel")
///     .appCard(gradient: .heatingGradient, shadowColor: .orange)
/// ```
extension View {
    func appCard(
        gradient: LinearGradient = LinearGradient.primaryGradient,
        cornerRadius: CGFloat = 16,
        shadowColor: Color = .clear
    ) -> some View {
        AppCard(
            gradient: gradient,
            cornerRadius: cornerRadius,
            shadowColor: shadowColor
        ) {
            self
        }
    }
}

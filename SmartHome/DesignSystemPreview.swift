import SwiftUI

// MARK: - 🎨 Design System Vorschau
/// Diese View dient zur **visuellen Vorschau des DesignSystems**.
/// Sie zeigt alle zentralen Designelemente der App:
/// - App-Farben (`Color`-Erweiterung)
/// - Farbverläufe (`LinearGradient`-Erweiterung)
/// - Typografie (`AppTypography`)
/// - Abstände und Rundungen (indirekt über Layout)
///
/// Wird typischerweise nur zu Entwicklungszwecken im Preview verwendet.
struct DesignSystemPreview: View {
    
    // MARK: - 💫 Gradient-Daten
    /// Liste aller Farbverläufe mit Namen und zugehörigem Gradient.
    /// Diese wird in der Vorschau iteriert, um alle Varianten anzuzeigen.
    let gradients: [(name: String, gradient: LinearGradient)] = [
        ("Primary", .primaryGradient),
        ("Solar", .solarGradient),
        ("Strom", .stromGradient),
        ("Heizung", .heatingGradient),
        ("Wasser", .waterGradient),
        ("Autarkie", .autarkieGradient),
        ("Coral", .coralGradient)
    ]
    
    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: - Farben
                /// Zeigt alle Hauptfarben aus dem DesignSystem (Teal, Purple, Coral, Mint)
                Text("🎨 Farben")
                    .font(AppTypography.title2)
                
                HStack(spacing: AppSpacing.lg) {
                    colorPreview(name: "Teal", color: .appTeal)
                    colorPreview(name: "Purple", color: .appPurple)
                    colorPreview(name: "Coral", color: .appCoral)
                    colorPreview(name: "Mint", color: .appMint)
                }
                
                Divider().padding(.vertical, AppSpacing.md)
                
                // MARK: - Gradients
                /// Zeigt alle definierten Farbverläufe (Primary, Solar, Strom, usw.)
                Text("🌈 Gradients")
                    .font(AppTypography.title2)
                
                ForEach(gradients, id: \.name) { g in
                    ZStack {
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(g.gradient)
                            .frame(height: 100)
                            .shadow(radius: 4)
                        Text(g.name)
                            .font(AppTypography.title3)
                            .foregroundStyle(.white)
                            .bold()
                    }
                }
                
                Divider().padding(.vertical, AppSpacing.md)
                
                // MARK: - Typografie
                /// Demonstriert die Schriftgrößen und -gewichte der App
                Text("🔤 Typografie")
                    .font(AppTypography.title2)
                
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Large Title").font(AppTypography.largeTitle)
                    Text("Title 1").font(AppTypography.title1)
                    Text("Title 2").font(AppTypography.title2)
                    Text("Headline").font(AppTypography.headline)
                    Text("Body Text").font(AppTypography.body)
                    Text("Caption")
                        .font(AppTypography.caption1)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Design System")
    }
    
    // MARK: - 🧱 Farbkarte (Helper)
    /// Hilfsfunktion zur Darstellung einzelner Farbblöcke mit Beschriftung.
    ///
    /// - Parameter name: Anzeigename der Farbe
    /// - Parameter color: SwiftUI-Color aus dem DesignSystem
    /// - Returns: Eine kleine quadratische Vorschau der Farbe mit Schatten und Label
    func colorPreview(name: String, color: Color) -> some View {
        VStack {
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(color)
                .frame(width: 60, height: 60)
                .shadow(radius: 2)
            Text(name)
                .font(AppTypography.caption1)
        }
    }
}

// MARK: - 📱 Preview
/// Vorschau für Xcode – zeigt das komplette DesignSystem in einer scrollbaren Liste.
#Preview {
    DesignSystemPreview()
}

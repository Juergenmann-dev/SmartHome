import SwiftUI

struct DesignSystemPreview: View {
    let gradients: [(name: String, gradient: LinearGradient)] = [
        ("Primary", .primaryGradient),
        ("Solar", .solarGradient),
        ("Strom", .stromGradient),
        ("Heizung", .heatingGradient),
        ("Wasser", .waterGradient),
        ("Autarkie", .autarkieGradient),
        ("Coral", .coralGradient)
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: - Farben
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
                Text("🔤 Typografie")
                    .font(AppTypography.title2)
                
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Large Title").font(AppTypography.largeTitle)
                    Text("Title 1").font(AppTypography.title1)
                    Text("Title 2").font(AppTypography.title2)
                    Text("Headline").font(AppTypography.headline)
                    Text("Body Text").font(AppTypography.body)
                    Text("Caption").font(AppTypography.caption1)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Design System")
    }
    
    // MARK: - Farbkarte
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

#Preview {
    DesignSystemPreview()
}

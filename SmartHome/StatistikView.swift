import SwiftUI
import Charts
import Combine

// MARK: - StatistikView
/// Hauptansicht für Energie- und Verbrauchsstatistiken.
/// Verantwortlich für:
/// - Anzeige der simulierten Zeit und Geschwindigkeit.
/// - Echtzeit-Auswertung von Energieproduktion, Verbrauch, Wasser und Heizung.
/// - Darstellung von Speicherstand (Autarkie) und interaktiven Charts.
/// - Integration mit dem `StatisticManager` über @EnvironmentObject.
struct StatistikView: View {
    
    /// Zugriff auf die zentrale Statistik-Logik (EnvironmentObject aus App-Root)
    @EnvironmentObject var stats: StatisticManager
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Hintergrund (analog zur Kostenbilanz)
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color.appTeal.opacity(0.03),
                        Color.appPurple.opacity(0.03)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        simulationTimeCard
                        energieÜbersicht
                        autarkieSpeicher
                        energieCharts
                    }
                    .padding(.bottom)
                }
            }
            .navigationTitle("Statistik")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
    
    // MARK: - Simulierte Zeit Card
    /// Zeigt die aktuelle Simulationszeit und den Geschwindigkeitsmodus (normal oder beschleunigt).
    private var simulationTimeCard: some View {
        HStack(spacing: 16) {
            // MARK: - Icon mit Animation
            ZStack {
                Circle()
                    .fill(stats.acceleratedMode ? LinearGradient.heatingGradient : LinearGradient.primaryGradient)
                    .frame(width: 60, height: 60)
                    .blur(radius: 12)
                    .opacity(0.4)
                
                Image(systemName: stats.acceleratedMode ? "hare.fill" : "clock.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(stats.acceleratedMode ? LinearGradient.heatingGradient : LinearGradient.primaryGradient)
                    .symbolEffect(.pulse, options: .repeating, value: stats.acceleratedMode)
            }
            
            // MARK: - Zeit & Info
            VStack(alignment: .leading, spacing: 4) {
                Text(stats.simulatedTimeString)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(LinearGradient.primaryGradient)
                    .monospacedDigit()
                
                HStack(spacing: 8) {
                    Text(stats.simulatedDayString)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                    
                    if stats.acceleratedMode {
                        // Geschwindigkeitshinweis
                        HStack(spacing: 4) {
                            Image(systemName: "forward.fill")
                                .font(.caption2)
                            Text("144x schneller")
                                .font(.caption2)
                        }
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    Capsule()
                                        .fill(LinearGradient.heatingGradient.opacity(0.12))
                                )
                        )
                        .overlay(
                            Capsule()
                                .stroke(LinearGradient.heatingGradient.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
            }
            
            Spacer()
            
            // MARK: - Toggle Button
            /// Startet oder pausiert die Simulation.
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    stats.toggleAcceleratedMode()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Circle()
                                .fill(stats.acceleratedMode ? LinearGradient.heatingGradient.opacity(0.15) : LinearGradient.primaryGradient.opacity(0.15))
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: stats.acceleratedMode ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(stats.acceleratedMode ? LinearGradient.heatingGradient : LinearGradient.autarkieGradient)
                        .symbolRenderingMode(.hierarchical)
                }
            }
            .accessibilityLabel(stats.acceleratedMode ? "Simulation pausieren" : "Simulation starten")
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient.primaryGradient.opacity(0.08))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient.primaryGradient.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: (stats.acceleratedMode ? Color.orange : Color.appTeal).opacity(0.15), radius: 8, y: 4)
        .padding(.horizontal)
    }
    
    // MARK: - Energieübersicht
    /// Zeigt zusammengefasste Echtzeitwerte: Solarerzeugung, Stromverbrauch, Heizung und Wasser.
    private var energieÜbersicht: some View {
        VStack(spacing: 16) {
            Label("Energie- & Verbrauchsübersicht", systemImage: "chart.bar.fill")
                .font(.headline)
                .foregroundStyle(LinearGradient.primaryGradient)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                // Erste Zeile: Solar + Strom
                HStack(spacing: 12) {
                    infoCard(
                        icon: "sun.max.fill",
                        title: "Solar Erzeugung",
                        value: stats.solarPower,
                        unit: "W",
                        gradient: LinearGradient.solarGradient
                    )
                    infoCard(
                        icon: "bolt.fill",
                        title: "Strom Verbrauch",
                        value: stats.powerUsage,
                        unit: "W",
                        gradient: LinearGradient.stromGradient
                    )
                }
                
                // Zweite Zeile: Heizung + Wasser
                HStack(spacing: 12) {
                    infoCard(
                        icon: "flame.fill",
                        title: "Heizung",
                        value: stats.heatingUsage,
                        unit: "kW",
                        gradient: LinearGradient.heatingGradient
                    )
                    infoCard(
                        icon: "drop.fill",
                        title: "Wasser",
                        value: stats.waterUsage,
                        unit: "L",
                        gradient: LinearGradient.waterGradient
                    )
                }
            }
        }
        .padding(.horizontal)
    }
    
    // MARK: - Autarkiespeicher
    /// Visualisiert den Ladezustand des Energiespeichers mit Fortschrittsbalken.
    private var autarkieSpeicher: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Autarkiespeicher", systemImage: "bolt.batteryblock.fill")
                .font(.headline)
                .foregroundStyle(LinearGradient.autarkieGradient)
            
            // Fortschrittsanzeige
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .frame(height: 24)
                
                GeometryReader { geo in
                    let fillRatio = CGFloat(stats.currentAutarkieLevel / stats.maxAutarkieCapacity)
                    let barWidth = fillRatio * geo.size.width
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient.autarkieGradient)
                        .frame(width: barWidth, height: 24)
                        .animation(.easeInOut(duration: 0.8), value: stats.currentAutarkieLevel)
                }
                .frame(height: 24)
                
                Text("\(Int((stats.currentAutarkieLevel / stats.maxAutarkieCapacity) * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 2)
                    .frame(maxWidth: .infinity)
            }
            .accessibilityLabel("Speicherstand")
            .accessibilityValue("\(Int((stats.currentAutarkieLevel / stats.maxAutarkieCapacity) * 100)) Prozent")
            
            // Status & Werte
            HStack {
                Label(stats.autarkieStatusText, systemImage: "battery.100")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                Spacer()
                Text(String(format: "%.2f / %.2f kWh", stats.currentAutarkieLevel, stats.maxAutarkieCapacity))
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                    .monospacedDigit()
            }
            
            // Anpassung der Kapazität
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Speichergröße")
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                    Spacer()
                    Text(String(format: "%.0f kWh", stats.maxAutarkieCapacity))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
                
                Slider(value: $stats.maxAutarkieCapacity, in: 5...30, step: 0.5)
                    .tint(Color.appTeal)
                    .accessibilityLabel("Speichergröße anpassen")
                    .accessibilityValue("\(String(format: "%.0f", stats.maxAutarkieCapacity)) Kilowattstunden")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient.autarkieGradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient.autarkieGradient.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    // MARK: - Energie-Charts
    /// Zeigt Echtzeit-Graphen für Solar, Strom, Heizung und Wasser an.
    private var energieCharts: some View {
        VStack(spacing: 20) {
            energieChart(icon: "sun.max.fill", title: "Solar Erzeugung", data: stats.solarData, gradient: LinearGradient.solarGradient, maxY: 35000)
            energieChart(icon: "bolt.fill", title: "Strom Verbrauch", data: stats.powerData, gradient: LinearGradient.stromGradient, maxY: 800)
            energieChart(icon: "flame.fill", title: "Heizung", data: stats.heatingData, gradient: LinearGradient.heatingGradient, maxY: 150)
            energieChart(icon: "drop.fill", title: "Wasserverbrauch", data: stats.waterData, gradient: LinearGradient.waterGradient, maxY: 60)
        }
        .padding(.horizontal)
    }
    
    // MARK: - InfoCard (Mini-Datenanzeige)
    /// Kleine Karte für Einzelwerte (z. B. Solarleistung oder Verbrauch).
    private func infoCard(icon: String, title: String, value: Double, unit: String, gradient: LinearGradient) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(gradient)
                .symbolRenderingMode(.hierarchical)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                Text(String(format: "%.0f %@", value, unit))
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(gradient)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(gradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(gradient.opacity(0.3), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(String(format: "%.0f", value)) \(unit)")
    }
    
    // MARK: - Energiechart
    /// Generisches Liniendiagramm für Live-Daten (z. B. Solar, Strom, Wasser).
    private func energieChart(icon: String, title: String, data: [StatisticManager.EnergyPoint], gradient: LinearGradient, maxY: Double) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(gradient)
                .symbolRenderingMode(.hierarchical)
            
            Chart(data) { point in
                LineMark(
                    x: .value("Zeit", point.time),
                    y: .value("Wert", point.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(gradient)
                .lineStyle(StrokeStyle(lineWidth: 2.5))
                
                AreaMark(
                    x: .value("Zeit", point.time),
                    y: .value("Wert", point.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(gradient.opacity(0.2))
            }
            .chartYScale(domain: 0...maxY)
            .frame(height: 160)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisValueLabel(format: .dateTime.hour().minute())
                        .font(.caption2)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(gradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(gradient.opacity(0.3), lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title) Diagramm")
    }
}

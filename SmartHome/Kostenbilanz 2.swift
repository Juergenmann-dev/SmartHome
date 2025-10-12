import SwiftUI
import Charts
import Combine

struct KostenBilanzView: View {
    @EnvironmentObject var stats: StatisticManager
    @State private var selectedTab: String = "Tag"
    @State private var selectedEinnahmenPeriod: String = "Tag"
    
    var body: some View {
        NavigationView {
            ZStack {
                // Gradient Background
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
                    VStack(spacing: AppSpacing.xl) {
                        simulationTimeCard
                        
                        Picker("Zeitraum", selection: $selectedTab) {
                            Text("Tag").tag("Tag")
                            Text("Autarkie").tag("Autarkie")
                            Text("Einnahmen").tag("Einnahmen")
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        .tint(Color.appTeal)
                        
                        switch selectedTab {
                        case "Tag":
                            tagesAnsicht
                        case "Autarkie":
                            autarkieAnsicht
                        case "Einnahmen":
                            einnahmenAnsicht
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.bottom)
                }
            }
            .navigationTitle("Kostenbilanz")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                stats.startKostenbilanzTimer()
            }
            .onDisappear {
                stats.stopKostenbilanzTimer()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Simulierte Zeit Card
    private var simulationTimeCard: some View {
        HStack(spacing: AppSpacing.lg) {
            // Icon mit Animation
            ZStack {
                Circle()
                    .fill(stats.acceleratedMode ? LinearGradient.heatingGradient : LinearGradient.primaryGradient)
                    .frame(width: 60, height: 60)
                    .blur(radius: 12)
                    .opacity(0.4)
                
                Image(systemName: stats.acceleratedMode ? "hare.fill" : "clock.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(stats.acceleratedMode ? LinearGradient.heatingGradient : LinearGradient.primaryGradient)
                    .symbolEffect(.pulse, options: .repeating, isActive: stats.acceleratedMode)
            }
            
            // Zeit Info
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(stats.simulatedTimeString)
                    .font(AppTypography.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(LinearGradient.primaryGradient)
                    .monospacedDigit()
                
                HStack(spacing: AppSpacing.sm) {
                    Text(stats.simulatedDayString)
                        .font(AppTypography.subheadline)
                        .foregroundStyle(Color.secondary)
                    
                    if stats.acceleratedMode {
                        HStack(spacing: 4) {
                            Image(systemName: "forward.fill")
                                .font(AppTypography.caption2)
                            Text("144x schneller")
                                .font(AppTypography.caption2)
                        }
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, AppSpacing.xs)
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
            
            // Toggle Button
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
        .appCard(gradient: LinearGradient.primaryGradient, shadowColor: stats.acceleratedMode ? .orange : .teal)
        .padding(.horizontal)
    }
    
    // MARK: - Tagesansicht
    private var tagesAnsicht: some View {
        VStack(spacing: AppSpacing.lg) {
            VStack(spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    miniCard(title: "Tageskosten", value: stats.tagesKosten, gradient: LinearGradient.coralGradient, icon: "calendar")
                    miniCard(title: "Einnahmen", value: stats.tagesEinnahmen, gradient: LinearGradient.autarkieGradient, icon: "arrow.up.circle")
                }
                
                HStack(spacing: AppSpacing.md) {
                    miniCard(title: "Bilanz", value: stats.gesamtBilanz, gradient: stats.gesamtBilanz >= 0 ? LinearGradient.autarkieGradient : LinearGradient.coralGradient, icon: "chart.bar")
                    miniCard(title: "Monatskosten", value: stats.monatsKosten, gradient: LinearGradient.heatingGradient, icon: "calendar.badge.clock")
                }
            }
            .padding(.horizontal)
            
            aktuellerVerbrauch
            kostenVerteilung
            gesamterTagesverbrauch
            energiepreise
        }
    }
    
    // MARK: - Autarkieansicht
    private var autarkieAnsicht: some View {
        VStack(spacing: AppSpacing.xl) {
            autarkieSpeicher
            kostenVerteilungAutarkie
            historischerVerbrauch
        }
    }
    
    // MARK: - Einnahmenansicht
    private var einnahmenAnsicht: some View {
        VStack(spacing: AppSpacing.xl) {
            Picker("Zeitraum", selection: $selectedEinnahmenPeriod) {
                Text("Tag").tag("Tag")
                Text("Woche").tag("Woche")
                Text("Monat").tag("Monat")
                Text("Jahr").tag("Jahr")
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .tint(Color.appTeal)
            
            einnahmenKarten
            einnahmenChart
            einnahmenDetails
        }
    }
    
    // MARK: - Mini Cards
    private func miniCard(title: String, value: Double, gradient: LinearGradient, icon: String) -> some View {
        VStack(spacing: AppSpacing.xs) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(AppTypography.caption2)
                    .foregroundStyle(gradient)
                Text(title)
                    .font(AppTypography.caption2)
                    .foregroundStyle(Color.secondary)
            }
            
            Text(String(format: "%.2f €", value))
                .font(AppTypography.headline)
                .fontWeight(.bold)
                .foregroundStyle(gradient)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.md)
        .appCard(gradient: gradient)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(String(format: "%.2f", value)) Euro")
    }
    
    // MARK: - Aktueller Verbrauch
    private var aktuellerVerbrauch: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Aktueller Verbrauch", systemImage: "arrow.up.arrow.down")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.primaryGradient)
            
            VStack(spacing: AppSpacing.sm) {
                verbrauchRow(icon: "sun.max.fill", label: "Solar Erzeugung", value: String(format: "%.2f kW", stats.solarPower / 1000), gradient: LinearGradient.solarGradient)
                verbrauchRow(icon: "bolt.fill", label: "Strom Verbrauch", value: String(format: "%.2f kW", stats.powerUsage / 1000), gradient: LinearGradient.stromGradient)
                verbrauchRow(icon: "flame.fill", label: "Heizung", value: String(format: "%.2f kW", stats.heatingUsage), gradient: LinearGradient.heatingGradient)
                verbrauchRow(icon: "drop.fill", label: "Wasser", value: String(format: "%.1f L/min", stats.waterUsage), gradient: LinearGradient.waterGradient)
            }
        }
        .padding()
        .appCard(gradient: LinearGradient.primaryGradient)
        .padding(.horizontal)
    }
    
    private func verbrauchRow(icon: String, label: String, value: String, gradient: LinearGradient) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundStyle(gradient)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundStyle(gradient)
                .monospacedDigit()
        }
        .font(AppTypography.subheadline)
    }
    
    // MARK: - Kostenverteilung
    private var kostenVerteilung: some View {
        let calculation = calculateKosten()
        
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Kostenverteilung (heute)", systemImage: "chart.pie.fill")
                .font(AppTypography.headline)
            
            if calculation.total > 0.01 {
                Chart {
                    if calculation.strom > 0 {
                        SectorMark(angle: .value("Strom", calculation.strom), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.stromGradient)
                            .annotation(position: .overlay) {
                                Text("\(Int((calculation.strom / calculation.total) * 100))%")
                                    .font(AppTypography.caption1)
                                    .fontWeight(.semibold)
                            }
                    }
                    if calculation.heizung > 0 {
                        SectorMark(angle: .value("Heizung", calculation.heizung), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.heatingGradient)
                            .annotation(position: .overlay) {
                                Text("\(Int((calculation.heizung / calculation.total) * 100))%")
                                    .font(AppTypography.caption1)
                                    .fontWeight(.semibold)
                            }
                    }
                    if calculation.wasser > 0 {
                        SectorMark(angle: .value("Wasser", calculation.wasser), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.waterGradient)
                            .annotation(position: .overlay) {
                                Text("\(Int((calculation.wasser / calculation.total) * 100))%")
                                    .font(AppTypography.caption1)
                                    .fontWeight(.semibold)
                            }
                    }
                }
                .frame(height: 200)
            } else {
                ZStack {
                    Chart {
                        SectorMark(angle: .value("Autark", 1), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.autarkieGradient)
                    }
                    .frame(height: 200)
                    
                    VStack(spacing: AppSpacing.sm) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(LinearGradient.autarkieGradient)
                        Text("100% Autark")
                            .font(AppTypography.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient.autarkieGradient)
                        Text("Solar + Speicher")
                            .font(AppTypography.caption1)
                            .foregroundStyle(Color.secondary)
                    }
                }
            }
            
            HStack(spacing: AppSpacing.lg) {
                Label("Strom", systemImage: "bolt.fill").foregroundStyle(LinearGradient.stromGradient).font(AppTypography.caption1)
                Label("Heizung", systemImage: "flame.fill").foregroundStyle(LinearGradient.heatingGradient).font(AppTypography.caption1)
                Label("Wasser", systemImage: "drop.fill").foregroundStyle(LinearGradient.waterGradient).font(AppTypography.caption1)
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .appCard()
        .padding(.horizontal)
    }
    
    // MARK: - Gesamter Tagesverbrauch
    private var gesamterTagesverbrauch: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Gesamter Tagesverbrauch", systemImage: "chart.bar.fill")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.autarkieGradient)
            
            VStack(spacing: AppSpacing.sm) {
                verbrauchRow(icon: "sun.max.fill", label: "Solar Erzeugt", value: String(format: "%.2f kWh", calculateTotalSolarProduced()), gradient: LinearGradient.solarGradient)
                verbrauchRow(icon: "bolt.fill", label: "Strom Verbraucht", value: String(format: "%.2f kWh", calculateTotalPowerUsed()), gradient: LinearGradient.stromGradient)
                verbrauchRow(icon: "flame.fill", label: "Heizung Verbraucht", value: String(format: "%.2f kWh", calculateTotalHeatingUsed()), gradient: LinearGradient.heatingGradient)
                verbrauchRow(icon: "drop.fill", label: "Wasser Verbraucht", value: String(format: "%.0f L", calculateTotalWaterUsed()), gradient: LinearGradient.waterGradient)
            }
        }
        .padding()
        .appCard(gradient: LinearGradient.autarkieGradient)
        .padding(.horizontal)
    }
    
    // MARK: - Autarkiespeicher
    private var autarkieSpeicher: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Autarkiespeicher", systemImage: "bolt.batteryblock.fill")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.autarkieGradient)
            
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(Color(.systemGray5))
                    .frame(height: 24)
                
                GeometryReader { geo in
                    let ratio = stats.currentAutarkieLevel / stats.maxAutarkieCapacity
                    let barWidth = ratio * geo.size.width
                    
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .fill(LinearGradient.autarkieGradient)
                        .frame(width: barWidth, height: 24)
                        .animation(.easeInOut(duration: 0.8), value: ratio)
                }
                .frame(height: 24)
                
                Text("\(Int((stats.currentAutarkieLevel / stats.maxAutarkieCapacity) * 100))%")
                    .font(AppTypography.caption1)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 2)
                    .frame(maxWidth: .infinity)
            }
            
            HStack {
                Label(stats.autarkieStatusText, systemImage: "battery.100")
                    .font(AppTypography.caption1)
                    .foregroundStyle(Color.secondary)
                Spacer()
                Text(String(format: "%.2f / %.2f kWh", stats.currentAutarkieLevel, stats.maxAutarkieCapacity))
                    .font(AppTypography.caption1)
                    .foregroundStyle(Color.secondary)
                    .monospacedDigit()
            }
            
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack {
                    Text("Speichergröße")
                        .font(AppTypography.subheadline)
                        .foregroundStyle(Color.secondary)
                    Spacer()
                    Text(String(format: "%.0f kWh", stats.maxAutarkieCapacity))
                        .font(AppTypography.subheadline)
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
        .appCard(gradient: LinearGradient.autarkieGradient)
        .padding(.horizontal)
    }
    
    // MARK: - Kostenverteilung Autarkie
    private var kostenVerteilungAutarkie: some View {
        let calculation = calculateKosten()
        let istAutark = calculation.total <= 0.01
        
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Kostenverteilung (heute)", systemImage: "chart.pie.fill")
                .font(AppTypography.headline)
            
            if istAutark {
                ZStack {
                    Chart {
                        SectorMark(angle: .value("Autark", 1), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.autarkieGradient)
                    }
                    .frame(height: 200)
                    
                    VStack(spacing: AppSpacing.sm) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(LinearGradient.autarkieGradient)
                        Text("100% Autark")
                            .font(AppTypography.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient.autarkieGradient)
                        Text("Solar + Speicher")
                            .font(AppTypography.caption1)
                            .foregroundStyle(Color.secondary)
                    }
                }
            } else {
                Chart {
                    if calculation.strom > 0 {
                        SectorMark(angle: .value("Strom", calculation.strom), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.stromGradient)
                    }
                    if calculation.heizung > 0 {
                        SectorMark(angle: .value("Heizung", calculation.heizung), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.heatingGradient)
                    }
                    if calculation.wasser > 0 {
                        SectorMark(angle: .value("Wasser", calculation.wasser), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.waterGradient)
                    }
                }
                .frame(height: 200)
            }
        }
        .padding()
        .appCard()
        .padding(.horizontal)
    }
    
    // MARK: - Historischer Verbrauch
    private var historischerVerbrauch: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Gesamter Verbrauch", systemImage: "chart.bar.fill")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.primaryGradient)
            
            VStack(spacing: AppSpacing.sm) {
                verbrauchRow(icon: "sun.max.fill", label: "Solar Erzeugt", value: String(format: "%.2f kWh", calculateTotalSolarProduced()), gradient: LinearGradient.solarGradient)
                verbrauchRow(icon: "bolt.fill", label: "Strom Verbraucht", value: String(format: "%.2f kWh", calculateTotalPowerUsed()), gradient: LinearGradient.stromGradient)
                verbrauchRow(icon: "flame.fill", label: "Heizung Verbraucht", value: String(format: "%.2f kWh", calculateTotalHeatingUsed()), gradient: LinearGradient.heatingGradient)
                verbrauchRow(icon: "drop.fill", label: "Wasser Verbraucht", value: String(format: "%.0f L", calculateTotalWaterUsed()), gradient: LinearGradient.waterGradient)
            }
        }
        .padding()
        .appCard(gradient: LinearGradient.primaryGradient)
        .padding(.horizontal)
    }
    
    // MARK: - Einnahmen Karten
    private var einnahmenKarten: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                einnahmenCard(title: "Einnahmen", value: getEinnahmen(), gradient: LinearGradient.autarkieGradient, icon: "arrow.up.circle.fill", isEuro: true)
                einnahmenCard(title: "Kosten", value: getKosten(), gradient: LinearGradient.coralGradient, icon: "arrow.down.circle.fill", isEuro: true)
            }
            HStack(spacing: AppSpacing.md) {
                einnahmenCard(title: "Eingespeist", value: getEingespeistKWh(), gradient: LinearGradient.solarGradient, icon: "bolt.horizontal.fill", isEuro: false)
                einnahmenCard(title: "Einspeisung", value: getEinspeisung(), gradient: LinearGradient.solarGradient, icon: "arrow.up.forward.circle.fill", isEuro: true)
            }
        }
        .padding(.horizontal)
    }

    private func einnahmenCard(title: String, value: Double, gradient: LinearGradient, icon: String, isEuro: Bool = true) -> some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(gradient)
                    .frame(width: 50, height: 50)
                    .blur(radius: 10)
                    .opacity(0.4)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(gradient)
            }
            
            Text(title)
                .font(AppTypography.caption1)
                .foregroundStyle(Color.secondary)
            
            if isEuro {
                Text(String(format: "%.2f €", value))
                    .font(AppTypography.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(gradient)
                    .monospacedDigit()
            } else {
                Text(String(format: "%.1f kWh", value))
                    .font(AppTypography.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(gradient)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .appCard(gradient: gradient)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(isEuro ? String(format: "%.2f Euro", value) : String(format: "%.1f Kilowattstunden", value))")
    }
    
    // MARK: - Einnahmen Chart
    private var einnahmenChart: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Verlauf", systemImage: "chart.line.uptrend.xyaxis")
                .font(AppTypography.headline)
            
            Chart {
                ForEach(stats.monthlyIncomeData) { point in
                    LineMark(x: .value("Tag", point.day), y: .value("Einnahmen", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient.autarkieGradient)
                        .lineStyle(StrokeStyle(lineWidth: 3))
                }
                ForEach(stats.monthlyCostData) { point in
                    LineMark(x: .value("Tag", point.day), y: .value("Kosten", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient.coralGradient)
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [5]))
                }
            }
            .frame(height: 200)
            
            HStack(spacing: AppSpacing.lg) {
                Label("Einnahmen", systemImage: "circle.fill").foregroundStyle(LinearGradient.autarkieGradient).font(AppTypography.caption1)
                Label("Kosten", systemImage: "circle.fill").foregroundStyle(LinearGradient.coralGradient).font(AppTypography.caption1)
            }
        }
        .padding()
        .appCard()
        .padding(.horizontal)
    }
    
    // MARK: - Einnahmen Details
    private var einnahmenDetails: some View {
        VStack(spacing: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Label("Einnahmen", systemImage: "arrow.up.circle.fill")
                    .font(AppTypography.headline)
                    .foregroundStyle(LinearGradient.autarkieGradient)
                
                VStack(spacing: AppSpacing.sm) {
                    verbrauchRow(icon: "sun.max.fill", label: "Solareinspeisung", value: String(format: "+ %.2f €", getEinspeisung()), gradient: LinearGradient.solarGradient)
                    Divider()
                    HStack {
                        Text("Gesamt Einnahmen")
                            .font(AppTypography.subheadline)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(String(format: "%.2f €", getEinnahmen()))
                            .font(AppTypography.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient.autarkieGradient)
                            .monospacedDigit()
                    }
                }
            }
            .padding()
            .appCard(gradient: LinearGradient.autarkieGradient, shadowColor: .green)
            
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Label("Ausgaben", systemImage: "arrow.down.circle.fill")
                    .font(AppTypography.headline)
                    .foregroundStyle(LinearGradient.coralGradient)
                
                VStack(spacing: AppSpacing.sm) {
                    verbrauchRow(icon: "bolt.fill", label: "Stromkosten", value: String(format: "- %.2f €", getStromKosten()), gradient: LinearGradient.stromGradient)
                    verbrauchRow(icon: "flame.fill", label: "Heizkosten", value: String(format: "- %.2f €", getHeizKosten()), gradient: LinearGradient.heatingGradient)
                    verbrauchRow(icon: "drop.fill", label: "Wasserkosten", value: String(format: "- %.2f €", getWasserKosten()), gradient: LinearGradient.waterGradient)
                    Divider()
                    HStack {
                        Text("Gesamt Ausgaben")
                            .font(AppTypography.subheadline)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(String(format: "%.2f €", getKosten()))
                            .font(AppTypography.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient.coralGradient)
                            .monospacedDigit()
                    }
                }
            }
            .padding()
            .appCard(gradient: LinearGradient.coralGradient, shadowColor: .red)
            
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundStyle(getBilanz() >= 0 ? LinearGradient.autarkieGradient : LinearGradient.coralGradient)
                Text("Gesamtbilanz")
                    .font(AppTypography.headline)
                    .fontWeight(.bold)
                Spacer()
                Text(String(format: "%.2f €", getBilanz()))
                    .font(AppTypography.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(getBilanz() >= 0 ? LinearGradient.autarkieGradient : LinearGradient.coralGradient)
                    .monospacedDigit()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(getBilanz() >= 0 ? LinearGradient.autarkieGradient : LinearGradient.coralGradient, lineWidth: 2)
            )
        }
        .padding(.horizontal)
    }
    
    // MARK: - Energiepreise
    private var energiepreise: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Aktuelle Energiepreise", systemImage: "chart.line.downtrend.xyaxis")
                .font(AppTypography.headline)
            
            VStack(spacing: AppSpacing.sm) {
                priceRow(icon: "bolt.fill", label: "Strom", value: stats.stromPreis, unit: "€/kWh", gradient: LinearGradient.stromGradient)
                priceRow(icon: "flame.fill", label: "Pellets", value: stats.pelletPreis, unit: "€/kWh", gradient: LinearGradient.heatingGradient)
                priceRow(icon: "drop.fill", label: "Wasser", value: stats.wasserPreis, unit: "€/L", gradient: LinearGradient.waterGradient, decimals: 4)
                priceRow(icon: "arrow.up.circle.fill", label: "Einspeisung", value: stats.einspeiseVerguetung, unit: "€/kWh", gradient: LinearGradient.autarkieGradient)
            }
        }
        .padding()
        .appCard()
        .padding(.horizontal)
    }
    
    private func priceRow(icon: String, label: String, value: Double, unit: String, gradient: LinearGradient, decimals: Int = 2) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundStyle(gradient)
            Spacer()
            Text(String(format: "%.\(decimals)f \(unit)", value))
                .monospacedDigit()
                .fontWeight(.medium)
                .foregroundStyle(gradient)
        }
        .font(AppTypography.subheadline)
    }
    
    // MARK: - Berechnungen
    
    private func calculateKosten() -> (strom: Double, heizung: Double, wasser: Double, total: Double) {
        let solarVerfuegbar = stats.solarPower / 1000
        let stromBedarf = stats.powerUsage / 1000
        
        let stromKosten: Double
        if stromBedarf <= 0 {
            stromKosten = 0
        } else if solarVerfuegbar >= stromBedarf {
            stromKosten = 0
        } else {
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = stats.currentAutarkieLevel
            if speicherVerfuegbar >= fehlend {
                stromKosten = 0
            } else {
                let stromZukauf = fehlend - speicherVerfuegbar
                stromKosten = stromZukauf * stats.stromPreis
            }
        }
        
        let wasserKosten = stats.waterUsage > 0 ? stats.waterUsage * stats.wasserPreis : 0
        let heizKosten = stats.heatingUsage > 0 ? stats.heatingUsage * stats.pelletPreis : 0
        let total = stromKosten + wasserKosten + heizKosten
        
        return (stromKosten, heizKosten, wasserKosten, total)
    }
    
    private func calculateTotalSolarProduced() -> Double {
        let totalWattSeconds = stats.solarData.reduce(0.0) { $0 + $1.value }
        return (totalWattSeconds * 2) / 3600000
    }
    
    private func calculateTotalPowerUsed() -> Double {
        let totalWattSeconds = stats.powerData.reduce(0.0) { $0 + $1.value }
        return (totalWattSeconds * 2) / 3600000
    }
    
    private func calculateTotalHeatingUsed() -> Double {
        let totalKwSeconds = stats.heatingData.reduce(0.0) { $0 + $1.value }
        return (totalKwSeconds * 2) / 3600
    }
    
    private func calculateTotalWaterUsed() -> Double {
        let totalLiterSeconds = stats.waterData.reduce(0.0) { $0 + $1.value }
        return (totalLiterSeconds * 2) / 60
    }
    
    // MARK: - Einnahmen & Kosten Helper
    
    private func getEinnahmen() -> Double {
        switch selectedEinnahmenPeriod {
        case "Tag":
            return stats.tagesEinnahmen
        case "Woche":
            return stats.monatsEinnahmen / 4
        case "Monat":
            return stats.monatsEinnahmen
        case "Jahr":
            return stats.monatsEinnahmen * 12
        default:
            return 0
        }
    }
    
    private func getKosten() -> Double {
        switch selectedEinnahmenPeriod {
        case "Tag":
            return stats.tagesKosten
        case "Woche":
            return stats.monatsKosten / 4
        case "Monat":
            return stats.monatsKosten
        case "Jahr":
            return stats.monatsKosten * 12
        default:
            return 0
        }
    }
    
    private func getBilanz() -> Double {
        return getEinnahmen() - getKosten()
    }
    
    private func getEinspeisung() -> Double {
        return getEinnahmen()
    }
    
    private func getEingespeistKWh() -> Double {
        return getEinnahmen() / stats.einspeiseVerguetung
    }
    
    // MARK: - Detaillierte Kostenaufschlüsselung
    
    private func getStromKosten() -> Double {
        return getKosten() * 0.6
    }
    
    private func getHeizKosten() -> Double {
        return getKosten() * 0.3
    }
    
    private func getWasserKosten() -> Double {
        return getKosten() * 0.1
    }
}

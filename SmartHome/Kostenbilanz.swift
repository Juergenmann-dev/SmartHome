import SwiftUI
import Charts
import Combine

// MARK: - Kostenbilanz View
/// Hauptansicht für Kosten, Einnahmen und Wirtschaftlichkeit
///
/// Features:
/// - 3 Tab-Ansichten (Tag, Autarkie, Einnahmen)
/// - Simulierte Zeit mit Play/Pause
/// - Live-Kostenberechnung basierend auf Solar/Speicher/Netz
/// - Einspeisung-Einnahmen wenn Speicher voll
/// - Pie-Charts für Kostenverteilung
/// - Detaillierte Aufschlüsselung nach Strom/Heizung/Wasser
///
/// Abhängigkeiten:
/// - @EnvironmentObject StatisticManager: Für alle Energie- und Kostendaten
/// - Charts Framework: Für SectorMark (Pie) und LineMark (Verlauf)
/// - DesignSystem: Für .appCard() und Gradients
///
/// Timer:
/// - Startet Kostenbilanz-Timer bei .onAppear
/// - Stoppt Timer bei .onDisappear
struct KostenBilanzView: View {
    // MARK: - Properties
    
    /// Zentrale Datenquelle für Energie und Kosten
    /// Liest: solarPower, powerUsage, tagesKosten, tagesEinnahmen, etc.
    /// Steuert: startKostenbilanzTimer(), stopKostenbilanzTimer()
    @EnvironmentObject var stats: StatisticManager
    
    /// Aktuell ausgewählter Haupt-Tab
    /// Optionen: "Tag", "Autarkie", "Einnahmen"
    @State private var selectedTab: String = "Tag"
    
    /// Zeitraum-Filter für Einnahmen-Tab
    /// Optionen: "Tag", "Woche", "Monat", "Jahr"
    /// Beeinflusst Berechnung in getEinnahmen() und getKosten()
    @State private var selectedEinnahmenPeriod: String = "Tag"
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack {
                // MARK: Gradient Background
                /// Subtiler Farbverlauf für visuellen Kontext
                /// Verwendet Design System Farben mit sehr geringer Opazität (3%)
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
                        // MARK: Simulierte Zeit Card
                        /// Zeigt aktuelle Simulationszeit und Play/Pause Button
                        /// Identisch mit StatistikView für Konsistenz
                        simulationTimeCard
                        
                        // MARK: Haupt-Tab Picker
                        /// Segmented Control für Hauptnavigation
                        /// Switches zwischen 3 verschiedenen Ansichten
                        Picker("Zeitraum", selection: $selectedTab) {
                            Text("Tag").tag("Tag")
                            Text("Autarkie").tag("Autarkie")
                            Text("Einnahmen").tag("Einnahmen")
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        .tint(Color.appTeal)
                        
                        // MARK: Content Switcher
                        /// Zeigt unterschiedliche Ansichten basierend auf selectedTab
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
            // MARK: Lifecycle
            /// Timer wird bei Erscheinen gestartet (1x pro Minute)
            /// Ermöglicht kontinuierliche Kostenaktualisierung
            .onAppear {
                stats.startKostenbilanzTimer()
            }
            /// Timer wird bei Verschwinden gestoppt
            /// Spart Ressourcen wenn View nicht sichtbar
            .onDisappear {
                stats.stopKostenbilanzTimer()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Simulierte Zeit Card
    /// Zeigt simulierte Zeit, Tag und Beschleunigungsstatus
    ///
    /// Komponenten:
    /// - Animiertes Icon (Hase = schnell, Uhr = normal)
    /// - Zeit-String (HH:mm Uhr)
    /// - Tag-String (Tag X)
    /// - "144x schneller" Badge wenn accelerated
    /// - Play/Pause Button zum Umschalten
    ///
    /// Identisch mit StatistikView für konsistente UX
    private var simulationTimeCard: some View {
        HStack(spacing: AppSpacing.lg) {
            // MARK: Icon mit Animation
            /// Ändert sich je nach Modus:
            /// - Hase + Heating Gradient = Beschleunigt
            /// - Uhr + Primary Gradient = Normal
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
            
            // MARK: Zeit Info
            /// Zeigt simulierte Zeit und optionales Beschleunigungs-Badge
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                // Simulierte Uhrzeit (z.B. "14:23 Uhr")
                Text(stats.simulatedTimeString)
                    .font(AppTypography.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(LinearGradient.primaryGradient)
                    .monospacedDigit() // Verhindert Springen bei Zeitänderung
                
                HStack(spacing: AppSpacing.sm) {
                    // Simulierter Tag (z.B. "Tag 5")
                    Text(stats.simulatedDayString)
                        .font(AppTypography.subheadline)
                        .foregroundStyle(Color.secondary)
                    
                    // MARK: Beschleunigungs-Badge
                    /// Nur sichtbar wenn acceleratedMode = true
                    /// Zeigt visuell den 144x Faktor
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
            
            // MARK: Toggle Button
            /// Play = Simulation starten (144x)
            /// Pause = Zurück zu Echtzeit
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
    /// Zeigt Kosten, Einnahmen und Verbrauch für den aktuellen Tag
    ///
    /// Komponenten:
    /// - 4 Mini-Cards (Tageskosten, Einnahmen, Bilanz, Monatskosten)
    /// - Aktueller Live-Verbrauch (Solar, Strom, Heizung, Wasser)
    /// - Kostenverteilung als Pie-Chart
    /// - Gesamter Tagesverbrauch (kWh/L)
    /// - Aktuelle Energiepreise
    private var tagesAnsicht: some View {
        VStack(spacing: AppSpacing.lg) {
            // MARK: Mini Cards Grid
            /// 2x2 Grid mit wichtigsten Kennzahlen
            /// Farbe zeigt Status (Rot = Kosten, Grün = Gewinn)
            VStack(spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    miniCard(title: "Tageskosten", value: stats.tagesKosten, gradient: LinearGradient.coralGradient, icon: "calendar")
                    miniCard(title: "Einnahmen", value: stats.tagesEinnahmen, gradient: LinearGradient.autarkieGradient, icon: "arrow.up.circle")
                }
                
                HStack(spacing: AppSpacing.md) {
                    // Bilanz färbt sich je nach Wert (positiv = grün, negativ = rot)
                    miniCard(title: "Bilanz", value: stats.gesamtBilanz, gradient: stats.gesamtBilanz >= 0 ? LinearGradient.autarkieGradient : LinearGradient.coralGradient, icon: "chart.bar")
                    miniCard(title: "Monatskosten", value: stats.monatsKosten, gradient: LinearGradient.heatingGradient, icon: "calendar.badge.clock")
                }
            }
            .padding(.horizontal)
            
            // MARK: Detail-Sektionen
            aktuellerVerbrauch
            kostenVerteilung
            gesamterTagesverbrauch
            energiepreise
        }
    }
    
    // MARK: - Autarkieansicht
    /// Fokus auf Unabhängigkeit vom Stromnetz
    ///
    /// Komponenten:
    /// - Autarkie-Speicher mit Slider (anpassbare Größe 5-30 kWh)
    /// - Kostenverteilung (zeigt "100% Autark" wenn keine Kosten)
    /// - Historischer Verbrauch (Gesamt kWh/L)
    private var autarkieAnsicht: some View {
        VStack(spacing: AppSpacing.xl) {
            autarkieSpeicher
            kostenVerteilungAutarkie
            historischerVerbrauch
        }
    }
    
    // MARK: - Einnahmenansicht
    /// Detaillierte Wirtschaftlichkeitsanalyse
    ///
    /// Komponenten:
    /// - Zeitraum-Picker (Tag/Woche/Monat/Jahr)
    /// - 4 Einnahmen-Cards (Einnahmen, Kosten, Eingespeist kWh, Einspeisung €)
    /// - Verlaufs-Chart (Einnahmen vs Kosten über Zeit)
    /// - Detaillierte Aufschlüsselung (Einnahmen, Ausgaben, Gesamtbilanz)
    private var einnahmenAnsicht: some View {
        VStack(spacing: AppSpacing.xl) {
            // MARK: Zeitraum Filter
            /// Beeinflusst alle Berechnungen in diesem Tab
            /// Verwendet getEinnahmen() und getKosten() Funktionen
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
    /// Kompakte Darstellung einer einzelnen Kennzahl
    ///
    /// - Parameters:
    ///   - title: Bezeichnung (z.B. "Tageskosten")
    ///   - value: Betrag in Euro
    ///   - gradient: Farbverlauf für Icon und Wert
    ///   - icon: SF Symbol Name
    ///
    /// Design:
    /// - Icon + Title oben
    /// - Großer Wert unten
    /// - .appCard() mit passendem Gradient
    private func miniCard(title: String, value: Double, gradient: LinearGradient, icon: String) -> some View {
        VStack(spacing: AppSpacing.xs) {
            // Icon + Title Zeile
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(AppTypography.caption2)
                    .foregroundStyle(gradient)
                Text(title)
                    .font(AppTypography.caption2)
                    .foregroundStyle(Color.secondary)
            }
            
            // Großer Wert
            Text(String(format: "%.2f €", value))
                .font(AppTypography.headline)
                .fontWeight(.bold)
                .foregroundStyle(gradient)
                .monospacedDigit() // Verhindert Springen bei Wertänderung
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.md)
        .appCard(gradient: gradient)
        // MARK: Accessibility
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(String(format: "%.2f", value)) Euro")
    }
    
    // MARK: - Aktueller Verbrauch
    /// Live-Anzeige des momentanen Energieflusses
    ///
    /// Zeigt 4 Werte:
    /// 1. Solar Erzeugung (kW) - Wie viel Solar produziert
    /// 2. Strom Verbrauch (kW) - Wie viel gerade verbraucht wird
    /// 3. Heizung (kW) - Heizleistung
    /// 4. Wasser (L/min) - Wasserfluss
    ///
    /// Werte kommen direkt aus stats und werden live aktualisiert
    private var aktuellerVerbrauch: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Aktueller Verbrauch", systemImage: "arrow.up.arrow.down")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.primaryGradient)
            
            VStack(spacing: AppSpacing.sm) {
                // Solar-Erzeugung von Watt in Kilowatt umrechnen
                verbrauchRow(icon: "sun.max.fill", label: "Solar Erzeugung", value: String(format: "%.2f kW", stats.solarPower / 1000), gradient: LinearGradient.solarGradient)
                // Strom-Verbrauch von Watt in Kilowatt umrechnen
                verbrauchRow(icon: "bolt.fill", label: "Strom Verbrauch", value: String(format: "%.2f kW", stats.powerUsage / 1000), gradient: LinearGradient.stromGradient)
                // Heizung bereits in kW
                verbrauchRow(icon: "flame.fill", label: "Heizung", value: String(format: "%.2f kW", stats.heatingUsage), gradient: LinearGradient.heatingGradient)
                // Wasser in Liter pro Minute
                verbrauchRow(icon: "drop.fill", label: "Wasser", value: String(format: "%.1f L/min", stats.waterUsage), gradient: LinearGradient.waterGradient)
            }
        }
        .padding()
        .appCard(gradient: LinearGradient.primaryGradient)
        .padding(.horizontal)
    }
    
    /// Helper für Verbrauch-Zeile
    /// Wiederverwendbar für verschiedene Energie-Typen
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
    /// Pie-Chart zeigt prozentuale Kostenverteilung
    ///
    /// Berechnung:
    /// 1. calculateKosten() ermittelt Strom/Heizung/Wasser-Kosten
    /// 2. Wenn total > 0.01€ → Zeige Pie-Chart mit Prozenten
    /// 3. Wenn total ≤ 0.01€ → Zeige "100% Autark" Feier-Screen
    ///
    /// Special Case "100% Autark":
    /// - Tritt ein wenn Solar + Speicher alles deckt
    /// - Großes Blatt-Icon mit grünem Gradient
    /// - Motiviert Nutzer zu hoher Autarkie
    private var kostenVerteilung: some View {
        let calculation = calculateKosten()
        
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Kostenverteilung (heute)", systemImage: "chart.pie.fill")
                .font(AppTypography.headline)
            
            // MARK: Kosten vorhanden - Zeige Chart
            if calculation.total > 0.01 {
                Chart {
                    // Nur Sektoren zeigen die > 0 sind
                    if calculation.strom > 0 {
                        SectorMark(angle: .value("Strom", calculation.strom), innerRadius: .ratio(0.5))
                            .foregroundStyle(LinearGradient.stromGradient)
                            .annotation(position: .overlay) {
                                // Prozentangabe direkt im Sektor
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
                // MARK: 100% Autark Screen
                /// Celebration Screen wenn keine Kosten anfallen
                /// Zeigt dass Solar + Speicher alles decken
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
            
            // MARK: Legende
            /// Zeigt welche Farbe welchen Energie-Typ repräsentiert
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
    /// Aufsummierte Verbrauchswerte für den ganzen Tag
    ///
    /// Berechnung:
    /// - Solar: calculateTotalSolarProduced() summiert alle solarData Punkte
    /// - Strom: calculateTotalPowerUsed() summiert alle powerData Punkte
    /// - Heizung: calculateTotalHeatingUsed() summiert alle heatingData Punkte
    /// - Wasser: calculateTotalWaterUsed() summiert alle waterData Punkte
    ///
    /// Einheiten:
    /// - Energie: kWh (Kilowattstunden)
    /// - Wasser: L (Liter)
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
    /// Batterie-Visualisierung mit anpassbarer Größe
    ///
    /// Features:
    /// - Fortschrittsbalken (%) mit Animation
    /// - Status-Text (z.B. "Lädt Speicher mit Solar-Überschuss")
    /// - Aktueller Stand / Max Kapazität (kWh)
    /// - Slider zur Anpassung der Speichergröße (5-30 kWh)
    ///
    /// Wichtig:
    /// - Slider ändert stats.maxAutarkieCapacity
    /// - Beeinflusst direkt die Autarkie-Berechnung
    /// - Größerer Speicher = mehr Unabhängigkeit vom Netz
    private var autarkieSpeicher: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Autarkiespeicher", systemImage: "bolt.batteryblock.fill")
                .font(AppTypography.headline)
                .foregroundStyle(LinearGradient.autarkieGradient)
            
            // MARK: Progress Bar
            /// Zeigt Füllstand visuell als Balken
            ZStack(alignment: .leading) {
                // Hintergrund (leer)
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(Color(.systemGray5))
                    .frame(height: 24)
                
                // Füllstand (gefüllt)
                GeometryReader { geo in
                    let ratio = stats.currentAutarkieLevel / stats.maxAutarkieCapacity
                    let barWidth = ratio * geo.size.width
                    
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .fill(LinearGradient.autarkieGradient)
                        .frame(width: barWidth, height: 24)
                        .animation(.easeInOut(duration: 0.8), value: ratio)
                }
                .frame(height: 24)
                
                // Prozent-Text (mittig)
                Text("\(Int((stats.currentAutarkieLevel / stats.maxAutarkieCapacity) * 100))%")
                    .font(AppTypography.caption1)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 2)
                    .frame(maxWidth: .infinity)
            }
            
            // MARK: Status Info
            HStack {
                // Status-Text von StatisticManager
                Label(stats.autarkieStatusText, systemImage: "battery.100")
                    .font(AppTypography.caption1)
                    .foregroundStyle(Color.secondary)
                Spacer()
                // Numerische Werte (aktuell / max)
                Text(String(format: "%.2f / %.2f kWh", stats.currentAutarkieLevel, stats.maxAutarkieCapacity))
                    .font(AppTypography.caption1)
                    .foregroundStyle(Color.secondary)
                    .monospacedDigit()
            }
            
            // MARK: Größen-Slider
            /// Erlaubt Nutzer Speichergröße anzupassen (5-30 kWh)
            /// Typische Heimspeicher: 10-15 kWh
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
    /// Identisch mit kostenVerteilung, aber für Autarkie-Tab
    /// Zeigt ob aktuell autark oder auf Netz angewiesen
    private var kostenVerteilungAutarkie: some View {
        let calculation = calculateKosten()
        let istAutark = calculation.total <= 0.01
        
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Label("Kostenverteilung (heute)", systemImage: "chart.pie.fill")
                .font(AppTypography.headline)
            
            if istAutark {
                // MARK: Autark - Celebration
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
                // MARK: Nicht Autark - Zeige Chart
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
    /// Identisch mit gesamterTagesverbrauch
    /// Separat für Autarkie-Tab (könnte später erweitert werden für längere Zeiträume)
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
    /// 4 Cards mit verschiedenen Einnahmen-Metriken
    ///
    /// Cards:
    /// 1. Einnahmen (€) - Gesamt durch Einspeisung
    /// 2. Kosten (€) - Gesamt für Strom/Heizung/Wasser
    /// 3. Eingespeist (kWh) - Menge eingespeister Energie
    /// 4. Einspeisung (€) - Vergütung für Einspeisung (= Einnahmen)
    ///
    /// Alle Werte werden durch selectedEinnahmenPeriod beeinflusst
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

    /// Einzelne Einnahmen-Card
    /// - isEuro: true = zeigt €, false = zeigt kWh
    private func einnahmenCard(title: String, value: Double, gradient: LinearGradient, icon: String, isEuro: Bool = true) -> some View {
        VStack(spacing: AppSpacing.sm) {
            // MARK: Icon mit Glow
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
            
            // MARK: Wert mit Unit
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
    /// Linien-Chart zeigt Verlauf über Monat
    ///
    /// 2 Linien:
    /// - Grün (durchgezogen): Einnahmen
    /// - Rot (gestrichelt): Kosten
    ///
    /// Daten:
    /// - stats.monthlyIncomeData (max 31 Punkte)
    /// - stats.monthlyCostData (max 31 Punkte)
    ///
    /// Interpolation: catmullRom für glatte Kurven
    private var einnahmenChart: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Verlauf", systemImage: "chart.line.uptrend.xyaxis")
                .font(AppTypography.headline)
            
            Chart {
                // MARK: Einnahmen Linie (grün, durchgezogen)
                ForEach(stats.monthlyIncomeData) { point in
                    LineMark(x: .value("Tag", point.day), y: .value("Einnahmen", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient.autarkieGradient)
                        .lineStyle(StrokeStyle(lineWidth: 3))
                }
                // MARK: Kosten Linie (rot, gestrichelt)
                ForEach(stats.monthlyCostData) { point in
                    LineMark(x: .value("Tag", point.day), y: .value("Kosten", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(LinearGradient.coralGradient)
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [5]))
                }
            }
            .frame(height: 200)
            
            // MARK: Legende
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
    /// Detaillierte Aufschlüsselung von Einnahmen und Ausgaben
    ///
    /// 3 Sektionen:
    /// 1. Einnahmen (grün) - Nur Solareinspeisung
    /// 2. Ausgaben (rot) - Strom/Heizung/Wasser aufgeschlüsselt
    /// 3. Gesamtbilanz - Einnahmen minus Ausgaben
    ///
    /// Farbe der Gesamtbilanz:
    /// - Grün wenn positiv (Gewinn)
    /// - Rot wenn negativ (Verlust)
    private var einnahmenDetails: some View {
        VStack(spacing: AppSpacing.lg) {
            // MARK: Einnahmen Sektion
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
            
            // MARK: Ausgaben Sektion
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Label("Ausgaben", systemImage: "arrow.down.circle.fill")
                    .font(AppTypography.headline)
                    .foregroundStyle(LinearGradient.coralGradient)
                
                VStack(spacing: AppSpacing.sm) {
                    // Aufschlüsselung: 60% Strom, 30% Heizung, 10% Wasser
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
            
            // MARK: Gesamtbilanz
            /// Prominente Anzeige des Bottom Line
            /// Färbt sich grün (Gewinn) oder rot (Verlust)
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
    /// Zeigt aktuelle Preise aus StatisticManager
    ///
    /// 4 Preise:
    /// - Strom: €/kWh (Einkaufspreis)
    /// - Pellets: €/kWh (Heizkosten)
    /// - Wasser: €/L (4 Dezimalstellen wegen kleinem Wert)
    /// - Einspeisung: €/kWh (Verkaufspreis)
    ///
    /// Diese Werte sind in StatisticManager anpassbar
    private var energiepreise: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Label("Aktuelle Energiepreise", systemImage: "chart.line.downtrend.xyaxis")
                .font(AppTypography.headline)
            
            VStack(spacing: AppSpacing.sm) {
                priceRow(icon: "bolt.fill", label: "Strom", value: stats.stromPreis, unit: "€/kWh", gradient: LinearGradient.stromGradient)
                priceRow(icon: "flame.fill", label: "Pellets", value: stats.pelletPreis, unit: "€/kWh", gradient: LinearGradient.heatingGradient)
                // Wasser: 4 Dezimalstellen da sehr kleiner Wert (z.B. 0.0020 €/L)
                priceRow(icon: "drop.fill", label: "Wasser", value: stats.wasserPreis, unit: "€/L", gradient: LinearGradient.waterGradient, decimals: 4)
                priceRow(icon: "arrow.up.circle.fill", label: "Einspeisung", value: stats.einspeiseVerguetung, unit: "€/kWh", gradient: LinearGradient.autarkieGradient)
            }
        }
        .padding()
        .appCard()
        .padding(.horizontal)
    }
    
    /// Helper für Preis-Zeile
    /// - decimals: Anzahl Dezimalstellen (Standard: 2)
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
    
    /// Berechnet aktuelle Kosten basierend auf Solar/Speicher/Netz Balance
    ///
    /// Logik:
    /// 1. Wenn Solar ≥ Bedarf → Keine Stromkosten
    /// 2. Wenn Solar < Bedarf → Prüfe Speicher
    ///    - Wenn Speicher ausreicht → Keine Stromkosten
    ///    - Wenn Speicher leer → Kaufe fehlenden Strom
    /// 3. Heizung: Pelletverbrauch × Preis
    /// 4. Wasser: Verbrauch × Preis
    ///
    /// Returns: Tuple mit (strom, heizung, wasser, total) Kosten
    private func calculateKosten() -> (strom: Double, heizung: Double, wasser: Double, total: Double) {
        // Einheiten umrechnen
        let solarVerfuegbar = stats.solarPower / 1000 // Watt → Kilowatt
        let stromBedarf = stats.powerUsage / 1000 // Watt → Kilowatt
        
        // MARK: Strom-Kosten Berechnung
        let stromKosten: Double
        if stromBedarf <= 0 {
            // Kein Verbrauch = keine Kosten
            stromKosten = 0
        } else if solarVerfuegbar >= stromBedarf {
            // Solar deckt alles = keine Kosten
            stromKosten = 0
        } else {
            // Solar reicht nicht - prüfe Speicher
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = stats.currentAutarkieLevel
            
            if speicherVerfuegbar >= fehlend {
                // Speicher deckt Differenz = keine Kosten
                stromKosten = 0
            } else {
                // Müssen Strom kaufen
                let stromZukauf = fehlend - speicherVerfuegbar
                stromKosten = stromZukauf * stats.stromPreis
            }
        }
        
        // MARK: Andere Kosten
        let wasserKosten = stats.waterUsage > 0 ? stats.waterUsage * stats.wasserPreis : 0
        let heizKosten = stats.heatingUsage > 0 ? stats.heatingUsage * stats.pelletPreis : 0
        let total = stromKosten + wasserKosten + heizKosten
        
        return (stromKosten, heizKosten, wasserKosten, total)
    }
    
    /// Berechnet totale Solar-Produktion des Tages
    /// Summiert alle Punkte aus stats.solarData
    /// Formel: (Σ Watt-Sekunden × 2-Sekunden-Ticks) / 3600000 = kWh
    private func calculateTotalSolarProduced() -> Double {
        let totalWattSeconds = stats.solarData.reduce(0.0) { $0 + $1.value }
        return (totalWattSeconds * 2) / 3600000
    }
    
    /// Berechnet totalen Strom-Verbrauch des Tages
    private func calculateTotalPowerUsed() -> Double {
        let totalWattSeconds = stats.powerData.reduce(0.0) { $0 + $1.value }
        return (totalWattSeconds * 2) / 3600000
    }
    
    /// Berechnet totalen Heizung-Verbrauch des Tages
    private func calculateTotalHeatingUsed() -> Double {
        let totalKwSeconds = stats.heatingData.reduce(0.0) { $0 + $1.value }
        return (totalKwSeconds * 2) / 3600
    }
    
    /// Berechnet totalen Wasser-Verbrauch des Tages
    private func calculateTotalWaterUsed() -> Double {
        let totalLiterSeconds = stats.waterData.reduce(0.0) { $0 + $1.value }
        return (totalLiterSeconds * 2) / 60
    }
    
    // MARK: - Einnahmen & Kosten Helper
    
    /// Gibt Einnahmen für selectedEinnahmenPeriod zurück
    /// - "Tag": Tageseinnahmen
    /// - "Woche": Monat / 4
    /// - "Monat": Monatseinnahmen
    /// - "Jahr": Monat × 12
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
    
    /// Gibt Kosten für selectedEinnahmenPeriod zurück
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
    
    /// Berechnet Bilanz (Einnahmen - Kosten)
    /// Positiv = Gewinn, Negativ = Verlust
    private func getBilanz() -> Double {
        return getEinnahmen() - getKosten()
    }
    
    /// Einspeisung-Betrag (identisch mit Einnahmen, da nur Einspeisung Einnahmen bringt)
    private func getEinspeisung() -> Double {
        return getEinnahmen()
    }
    
    /// Berechnet eingespeiste kWh aus Einnahmen
    /// Formel: Einnahmen € / Vergütung (€/kWh) = kWh
    private func getEingespeistKWh() -> Double {
        return getEinnahmen() / stats.einspeiseVerguetung
    }
    
    // MARK: - Detaillierte Kostenaufschlüsselung
    
    /// Vereinfachte Aufteilung der Gesamtkosten
    /// 60% Strom, 30% Heizung, 10% Wasser
    /// Könnte durch echte Berechnung ersetzt werden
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

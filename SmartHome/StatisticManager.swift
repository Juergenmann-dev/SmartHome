import SwiftUI
import Combine

// MARK: - StatisticManager
/// Zentrale Steuerung der Energie- und Verbrauchssimulation.
/// Verantwortlich für:
/// - Echtzeitsimulation von Solarproduktion, Strom-, Wasser- und Heizverbrauch.
/// - Verwaltung der simulierten Zeit (Tag, Stunde, Beschleunigungsmodus).
/// - Berechnung von Autarkiespeicherzustand, Kosten und Einnahmen.
/// - Bereitstellung der Chartdaten für die Statistik-Ansicht.
/// - Periodische Aktualisierung über Combine-Timer.
@MainActor
class StatisticManager: ObservableObject {
    
    // MARK: - Basiswerte
    /// Aktuelle Solarleistung in Watt (0–30000)
    @Published var solarPower: Double = 0.0
    
    /// Aktueller Stromverbrauch in Watt
    @Published var powerUsage: Double = 0.0
    
    /// Aktueller Wasserverbrauch in Litern
    @Published var waterUsage: Double = 0.0
    
    /// Aktuelle Heizungsleistung in Kilowatt
    @Published var heatingUsage: Double = 0.0
    
    // MARK: - Simulation
    /// Aktuell simulierte Stunde des Tages (0–24)
    @Published var simulatedHour: Double = 6.0 // Startet bei Sonnenaufgang
    
    /// Simulierter Kalendertag
    @Published var simulatedDay: Int = 1
    
    /// Beschleunigungsmodus (144× schneller als Echtzeit)
    @Published var acceleratedMode: Bool = true
    
    // MARK: - Autarkiespeicher
    /// Aktuell gespeicherte Energiemenge (in kWh)
    @Published var currentAutarkieLevel: Double = 8.0
    
    /// Maximale Speicherkapazität (in kWh)
    @Published var maxAutarkieCapacity: Double = 15.0
    
    /// Textbeschreibung des aktuellen Speicherstatus
    @Published var autarkieStatusText: String = "Lädt mit Solarenergie"
    
    // MARK: - Kosten / Einnahmen
    /// Strompreis in €/kWh
    @Published var stromPreis: Double = 0.35
    
    /// Wasserpreis in €/Liter
    @Published var wasserPreis: Double = 0.0020
    
    /// Preis für Heizpellets in €/kWh
    @Published var pelletPreis: Double = 0.10
    
    /// Einspeisevergütung in €/kWh
    @Published var einspeiseVerguetung: Double = 0.50
    
    /// Tageskosten in €
    @Published var tagesKosten: Double = 0.0
    
    /// Monatskosten in €
    @Published var monatsKosten: Double = 0.0
    
    /// Tageseinnahmen in €
    @Published var tagesEinnahmen: Double = 0.0
    
    /// Monatseinnahmen in €
    @Published var monatsEinnahmen: Double = 0.0
    
    /// Gesamtsaldo (Einnahmen – Kosten)
    @Published var gesamtBilanz: Double = 0.0
    
    // MARK: - Simulation Timer
    /// Timer für die kontinuierliche Echtzeitsimulation
    private var timer: AnyCancellable?
    
    /// Timer für Kostenbilanz-Aktualisierung (jede Minute)
    private var kostenbilanzTimer: AnyCancellable?
    
    // MARK: - Chartdaten-Strukturen
    /// Einzelner Datenpunkt für Live-Charts (z. B. Solar, Strom)
    struct EnergyPoint: Identifiable, Equatable {
        let id = UUID()
        let time: Date
        let value: Double
        
        static func == (lhs: EnergyPoint, rhs: EnergyPoint) -> Bool {
            lhs.id == rhs.id
        }
    }
    
    /// Datenpunkt für Monatsstatistiken (Kosten, Einnahmen)
    struct MonthlyPoint: Identifiable, Equatable {
        let id = UUID()
        let day: Int
        let value: Double
        
        static func == (lhs: MonthlyPoint, rhs: MonthlyPoint) -> Bool {
            lhs.id == rhs.id && lhs.day == rhs.day
        }
    }
    
    // MARK: - Chartdaten
    @Published var solarData: [EnergyPoint] = []
    @Published var powerData: [EnergyPoint] = []
    @Published var waterData: [EnergyPoint] = []
    @Published var heatingData: [EnergyPoint] = []
    
    @Published var monthlyIncomeData: [MonthlyPoint] = []
    @Published var monthlyCostData: [MonthlyPoint] = []
    
    // MARK: - Initialisierung
    /// Initialisiert den Manager und startet sofort die Simulation.
    init() {
        startSimulation()
    }
    
    // MARK: - Simulation starten
    /// Startet den Combine-Timer, der alle 2 Sekunden ein Update triggert.
    func startSimulation() {
        timer = Timer.publish(every: 2.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateSimulation()
            }
    }
    
    // MARK: - Hauptupdate
    /// Führt pro Tick alle relevanten Berechnungen aus:
    /// - Zeitfortschritt
    /// - Solarproduktion
    /// - Verbrauch
    /// - Speicherverhalten
    /// - Kosten/Einnahmen
    /// - Chartdaten-Aktualisierung
    private func updateSimulation() {
        if acceleratedMode {
            // Jede 2s ≈ 0.08 Stunden (beschleunigt)
            simulatedHour += 0.08
            
            if simulatedHour >= 24.0 {
                simulatedHour = 0.0
                simulatedDay += 1
                tagesKosten = 0.0
                tagesEinnahmen = 0.0
            }
        } else {
            // Reale Uhrzeit verwenden
            simulatedHour = Double(Calendar.current.component(.hour, from: Date()))
        }
        
        simulateSolarPower()
        simulateConsumption()
        updateAutarkieSpeicher()
        updateCosts()
        appendChartData()
    }
    
    // MARK: - Solarsimulation
    /// Simuliert realistische Solarleistung basierend auf Tageszeit.
    private func simulateSolarPower() {
        let hour = Int(simulatedHour)
        let base: Double
        
        switch hour {
        case 0...5:
            base = 0
        case 6:
            base = Double.random(in: 2000...5000)
        case 7...9:
            base = Double.random(in: 8000...15000)
        case 10...14:
            base = Double.random(in: 22000...30000)
        case 15...17:
            base = Double.random(in: 12000...20000)
        case 18:
            base = Double.random(in: 3000...8000)
        case 19:
            base = Double.random(in: 500...2000)
        default:
            base = 0
        }
        
        solarPower = base
    }
    
    // MARK: - Verbrauchssimulation
    /// Simuliert zufälligen Strom- und Wasserverbrauch (wenn keine Live-Daten gesetzt sind).
    private func simulateConsumption() {
        if powerUsage == 0 {
            powerUsage = Double.random(in: 100...600)
        }
        if waterUsage == 0 {
            waterUsage = Double.random(in: 10...50)
        }
        // Heizungswerte bleiben real (werden extern gesetzt)
    }
    
    // MARK: - Autarkiespeicher aktualisieren
    /// Berechnet Lade- und Entladeverhalten des Energiespeichers.
    /// Bezieht Beschleunigungsfaktor ein und erzeugt Einnahmen bei Überschuss.
    func updateAutarkieSpeicher() {
        let stromBedarf = powerUsage / 1000
        let solarVerfuegbar = solarPower / 1000
        let speedMultiplier: Double = acceleratedMode ? 144.0 : 1.0
        
        if solarVerfuegbar >= stromBedarf {
            let ueberschuss = solarVerfuegbar - stromBedarf
            
            if currentAutarkieLevel >= maxAutarkieCapacity {
                currentAutarkieLevel = maxAutarkieCapacity
                autarkieStatusText = "Speicher voll — Einspeisung aktiv"
                
                if ueberschuss > 0 {
                    let einnahmen = (ueberschuss * einspeiseVerguetung * speedMultiplier) / 1800
                    tagesEinnahmen += einnahmen
                    monatsEinnahmen += einnahmen
                }
            } else {
                let ladekapazitaet = maxAutarkieCapacity - currentAutarkieLevel
                let gain = (ueberschuss * 0.4 * speedMultiplier) / 1800
                
                if gain >= ladekapazitaet {
                    currentAutarkieLevel = maxAutarkieCapacity
                    let rest = ueberschuss - (ladekapazitaet / ((0.4 * speedMultiplier) / 1800))
                    if rest > 0 {
                        let einnahmen = (rest * einspeiseVerguetung * speedMultiplier) / 1800
                        tagesEinnahmen += einnahmen
                        monatsEinnahmen += einnahmen
                        autarkieStatusText = "Speicher wird voll — Einspeisung beginnt"
                    } else {
                        autarkieStatusText = "Speicher fast voll"
                    }
                } else {
                    currentAutarkieLevel += gain
                    autarkieStatusText = "Lädt Speicher mit Solar-Überschuss"
                }
            }
        } else {
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = currentAutarkieLevel
            let entladerate = (fehlend * speedMultiplier) / 1800
            
            if speicherVerfuegbar >= entladerate {
                currentAutarkieLevel -= entladerate
                autarkieStatusText = "Versorgt aus Solar + Speicher"
            } else {
                currentAutarkieLevel = max(0, currentAutarkieLevel - speicherVerfuegbar)
                autarkieStatusText = currentAutarkieLevel <= 0
                    ? "Speicher leer — Strombezug aktiv"
                    : "Nutzt Solar + Speicher + Netz"
            }
        }
        currentAutarkieLevel = max(0, currentAutarkieLevel)
    }
    
    // MARK: - Kosten / Einnahmen aktualisieren
    /// Berechnet aktuelle Tages- und Monatskosten inklusive Beschleunigungsfaktor.
    private func updateCosts() {
        let stromBedarf = powerUsage / 1000
        let solarVerfuegbar = solarPower / 1000
        let speedMultiplier: Double = acceleratedMode ? 144.0 : 1.0
        
        let stromKosten: Double
        if stromBedarf <= 0 {
            stromKosten = 0
        } else if solarVerfuegbar >= stromBedarf {
            stromKosten = 0
        } else {
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = currentAutarkieLevel
            let entladerate = (fehlend * speedMultiplier) / 1800
            
            if speicherVerfuegbar >= entladerate {
                stromKosten = 0
            } else {
                let stromZukauf = max(0, fehlend - (speicherVerfuegbar * 1800 / speedMultiplier))
                stromKosten = (stromZukauf * stromPreis * speedMultiplier) / 1800
            }
        }
        
        let heizKosten = heatingUsage > 0 ? (heatingUsage * pelletPreis * speedMultiplier) / 1800 : 0
        let wasserKosten = waterUsage > 0 ? (waterUsage * wasserPreis * speedMultiplier) / 1800 : 0
        let gesamtKosten = stromKosten + heizKosten + wasserKosten
        
        if gesamtKosten > 0 {
            tagesKosten += gesamtKosten
            monatsKosten += gesamtKosten
        }
        
        gesamtBilanz = tagesEinnahmen - tagesKosten
    }
    
    // MARK: - Chartdaten hinzufügen
    /// Fügt neue Messpunkte zu den Echtzeit- und Monatsdiagrammen hinzu.
    private func appendChartData() {
        let maxDataPoints = 50
        
        solarData.append(EnergyPoint(time: Date(), value: solarPower))
        powerData.append(EnergyPoint(time: Date(), value: powerUsage))
        waterData.append(EnergyPoint(time: Date(), value: waterUsage))
        heatingData.append(EnergyPoint(time: Date(), value: heatingUsage))
        
        if solarData.count > maxDataPoints { solarData.removeFirst() }
        if powerData.count > maxDataPoints { powerData.removeFirst() }
        if waterData.count > maxDataPoints { waterData.removeFirst() }
        if heatingData.count > maxDataPoints { heatingData.removeFirst() }
        
        let calendar = Calendar.current
        let day = calendar.component(.day, from: Date())
        
        if let i = monthlyIncomeData.lastIndex(where: { $0.day == day }) {
            monthlyIncomeData[i] = MonthlyPoint(day: day, value: tagesEinnahmen)
        } else {
            monthlyIncomeData.append(MonthlyPoint(day: day, value: tagesEinnahmen))
        }
        
        if let i = monthlyCostData.lastIndex(where: { $0.day == day }) {
            monthlyCostData[i] = MonthlyPoint(day: day, value: tagesKosten)
        } else {
            monthlyCostData.append(MonthlyPoint(day: day, value: tagesKosten))
        }
        
        if monthlyIncomeData.count > 31 { monthlyIncomeData.removeFirst() }
        if monthlyCostData.count > 31 { monthlyCostData.removeFirst() }
    }
    
    // MARK: - Kostenbilanz (jede Minute)
    /// Aktualisiert Kosten/Einnahmen mit Echtzeit-Takt (1× pro Minute).
    func updateKostenbilanzMinutely() {
        let stromBedarf = powerUsage / 1000
        let solarVerfuegbar = solarPower / 1000
        
        let stromKosten: Double
        if solarVerfuegbar >= stromBedarf {
            stromKosten = 0
        } else {
            let zukauf = stromBedarf - solarVerfuegbar
            stromKosten = (zukauf * stromPreis) / 60
        }
        
        let wasserKosten = (waterUsage * wasserPreis) / 60
        let heizKosten = (heatingUsage * pelletPreis) / 60
        
        let minutenKosten = stromKosten + wasserKosten + heizKosten
        if minutenKosten > 0 {
            tagesKosten += minutenKosten
            monatsKosten += minutenKosten
        }
        
        if currentAutarkieLevel >= maxAutarkieCapacity && solarPower > powerUsage {
            let ueberschuss = (solarPower - powerUsage) / 1000
            let minutenEinnahmen = (ueberschuss * einspeiseVerguetung) / 60
            tagesEinnahmen += minutenEinnahmen
            monatsEinnahmen += minutenEinnahmen
        }
        
        gesamtBilanz = tagesEinnahmen - tagesKosten
    }
    
    // MARK: - Reset-Funktionen
    /// Setzt Tageswerte (Kosten & Einnahmen) zurück.
    func resetTagesWerte() {
        tagesKosten = 0.0
        tagesEinnahmen = 0.0
    }
    
    /// Setzt Monatswerte zurück und leert Monatsdaten.
    func resetMonatsWerte() {
        monatsKosten = 0.0
        monatsEinnahmen = 0.0
        monthlyIncomeData.removeAll()
        monthlyCostData.removeAll()
    }
    
    // MARK: - Zeitdarstellung
    /// Gibt aktuelle simulierte Uhrzeit als formatierten String zurück.
    var simulatedTimeString: String {
        let hour = Int(simulatedHour)
        let minute = Int((simulatedHour - Double(hour)) * 60)
        return String(format: "%02d:%02d Uhr", hour, minute)
    }
    
    /// Gibt den aktuellen Tag als Text aus.
    var simulatedDayString: String {
        return "Tag \(simulatedDay)"
    }
    
    /// Schaltet zwischen beschleunigtem und Echtzeit-Modus um.
    func toggleAcceleratedMode() {
        acceleratedMode.toggle()
        if !acceleratedMode {
            simulatedHour = Double(Calendar.current.component(.hour, from: Date()))
        }
    }
    
    // MARK: - Kostenbilanz-Timer
    /// Startet den periodischen 1-Minuten-Timer für die Echtzeit-Kostenbilanz.
    func startKostenbilanzTimer() {
        kostenbilanzTimer = Timer.publish(every: 60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateKostenbilanzMinutely()
            }
    }
    
    /// Stoppt den Kostenbilanz-Timer.
    func stopKostenbilanzTimer() {
        kostenbilanzTimer?.cancel()
        kostenbilanzTimer = nil
    }
    
    // MARK: - Deinitialisierung
    /// Beendet Timer beim Deinitialisieren der Instanz.
    deinit {
        timer?.cancel()
        kostenbilanzTimer?.cancel()
    }
}

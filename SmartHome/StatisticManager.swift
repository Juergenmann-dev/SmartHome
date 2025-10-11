import SwiftUI
import Combine

@MainActor
class StatisticManager: ObservableObject {
    
    // MARK: - Basiswerte
    @Published var solarPower: Double = 0.0
    @Published var powerUsage: Double = 0.0
    @Published var waterUsage: Double = 0.0
    @Published var heatingUsage: Double = 0.0
    
    // MARK: - Autarkiespeicher
    @Published var currentAutarkieLevel: Double = 8.0
    @Published var maxAutarkieCapacity: Double = 15.0
    @Published var autarkieStatusText: String = "Lädt mit Solarenergie"
    
    // MARK: - Kosten / Einnahmen
    @Published var stromPreis: Double = 0.35
    @Published var wasserPreis: Double = 0.0020
    @Published var pelletPreis: Double = 0.10
    @Published var einspeiseVerguetung: Double = 0.50
    
    @Published var tagesKosten: Double = 0.0
    @Published var monatsKosten: Double = 0.0
    @Published var tagesEinnahmen: Double = 0.0
    @Published var monatsEinnahmen: Double = 0.0
    @Published var gesamtBilanz: Double = 0.0
    
    // MARK: - Simulation Timer
    private var timer: AnyCancellable?
    private var kostenbilanzTimer: AnyCancellable?
    
    // MARK: - Chartdaten
    struct EnergyPoint: Identifiable, Equatable {
        let id = UUID()
        let time: Date
        let value: Double
        
        static func == (lhs: EnergyPoint, rhs: EnergyPoint) -> Bool {
            lhs.id == rhs.id
        }
    }
    
    struct MonthlyPoint: Identifiable, Equatable {
        let id = UUID()
        let day: Int
        let value: Double
        
        static func == (lhs: MonthlyPoint, rhs: MonthlyPoint) -> Bool {
            lhs.id == rhs.id && lhs.day == rhs.day
        }
    }
    
    @Published var solarData: [EnergyPoint] = []
    @Published var powerData: [EnergyPoint] = []
    @Published var waterData: [EnergyPoint] = []
    @Published var heatingData: [EnergyPoint] = []
    
    @Published var monthlyIncomeData: [MonthlyPoint] = []
    @Published var monthlyCostData: [MonthlyPoint] = []
    
    // MARK: - Initialisierung
    init() {
        startSimulation()
    }
    
    // MARK: - Simulation starten
    func startSimulation() {
        timer = Timer.publish(every: 2.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateSimulation()
            }
    }
    
    // MARK: - Hauptupdate
    private func updateSimulation() {
        simulateSolarPower()
        simulateConsumption()
        updateAutarkieSpeicher()
        updateCosts()
        appendChartData()
    }
    
    // MARK: - Solarsimulation
    private func simulateSolarPower() {
        let hour = Calendar.current.component(.hour, from: Date())
        let base: Double
        
        // Tagesabhängige Solarleistung (realistische Schwankung)
        switch hour {
        case 6...10:
            base = Double.random(in: 10000...20000)
        case 11...15:
            base = Double.random(in: 20000...30000)
        case 16...19:
            base = Double.random(in: 10000...18000)
        default:
            base = Double.random(in: 0...2000)
        }
        
        solarPower = base
    }
    
    // MARK: - Verbrauchssimulation
    private func simulateConsumption() {
        // Behalte realen Verbrauch wenn schon gesetzt, sonst simuliere
        if powerUsage == 0 {
            powerUsage = Double.random(in: 100...600)
        }
        if waterUsage == 0 {
            waterUsage = Double.random(in: 10...50)
        }
        // Heizung NICHT simulieren - nur reale Werte verwenden
        // heatingUsage bleibt wie es ist (von Geräten gesetzt)
    }
    
    // MARK: - Autarkie-Speicher aktualisieren
    func updateAutarkieSpeicher() {
        let stromBedarf = powerUsage / 1000 // in kW
        let solarVerfuegbar = solarPower / 1000 // in kW
        
        if solarVerfuegbar >= stromBedarf {
            // Solar deckt Verbrauch komplett
            let ueberschuss = solarVerfuegbar - stromBedarf
            
            // Überschuss lädt Speicher (realistischere Laderate)
            let gain = ueberschuss * 0.4 // 40% Ladeeffizienz
            currentAutarkieLevel += gain
            
            if currentAutarkieLevel >= maxAutarkieCapacity {
                // Speicher voll → Rest ins Netz einspeisen
                currentAutarkieLevel = maxAutarkieCapacity
                autarkieStatusText = "Speicher voll – Einspeisung aktiv"
                
                // Einnahmen durch Einspeisung
                let einspeisungUeberschuss = max(0, ueberschuss)
                let einnahmen = (einspeisungUeberschuss * einspeiseVerguetung) / 1800
                tagesEinnahmen += einnahmen
                monatsEinnahmen += einnahmen
            } else {
                autarkieStatusText = "Lädt Speicher mit Solar-Überschuss"
            }
        } else {
            // Solar reicht nicht - prüfe Speicher
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = currentAutarkieLevel
            
            if speicherVerfuegbar >= fehlend {
                // Speicher kann Differenz decken
                currentAutarkieLevel -= fehlend
                autarkieStatusText = "Versorgt aus Solar + Speicher"
            } else {
                // Speicher reicht auch nicht → Strom kaufen nötig
                currentAutarkieLevel = max(0, currentAutarkieLevel - speicherVerfuegbar)
                
                if currentAutarkieLevel <= 0 {
                    autarkieStatusText = "Speicher leer – Strombezug aktiv"
                } else {
                    autarkieStatusText = "Nutzt Solar + Speicher + Netz"
                }
            }
        }
        
        // Speicher kann nicht unter 0
        currentAutarkieLevel = max(0, currentAutarkieLevel)
    }
    
    // MARK: - Kosten / Einnahmen aktualisieren
    private func updateCosts() {
        let stromBedarf = powerUsage / 1000 // in kW
        let solarVerfuegbar = solarPower / 1000 // in kW
        
        // Berechne wie viel Strom wir kaufen müssen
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
            let speicherVerfuegbar = currentAutarkieLevel
            
            if speicherVerfuegbar >= fehlend {
                // Speicher deckt Differenz = keine Kosten
                stromKosten = 0
            } else {
                // Müssen Strom kaufen (fehlend - was Speicher liefern kann)
                let stromZukauf = fehlend - speicherVerfuegbar
                stromKosten = (stromZukauf * stromPreis) / 1800
            }
        }
        
        // Heizkosten nur wenn tatsächlich geheizt wird
        let heizKosten = heatingUsage > 0 ? (heatingUsage * pelletPreis) / 1800 : 0
        
        // Wasserkosten nur wenn Wasser läuft
        let wasserKosten = waterUsage > 0 ? (waterUsage * wasserPreis) / 1800 : 0
        
        let gesamtKosten = stromKosten + heizKosten + wasserKosten
        
        if gesamtKosten > 0 {
            tagesKosten += gesamtKosten
            monatsKosten += gesamtKosten
        }
        
        gesamtBilanz = tagesEinnahmen - tagesKosten
    }
    
    // MARK: - Daten für Diagramme hinzufügen
    private func appendChartData() {
        let maxDataPoints = 50
        
        solarData.append(EnergyPoint(time: Date(), value: solarPower))
        powerData.append(EnergyPoint(time: Date(), value: powerUsage))
        waterData.append(EnergyPoint(time: Date(), value: waterUsage))
        heatingData.append(EnergyPoint(time: Date(), value: heatingUsage))
        
        // Begrenze Datenpunkte
        if solarData.count > maxDataPoints { solarData.removeFirst() }
        if powerData.count > maxDataPoints { powerData.removeFirst() }
        if waterData.count > maxDataPoints { waterData.removeFirst() }
        if heatingData.count > maxDataPoints { heatingData.removeFirst() }
        
        // Monatsdaten - kontinuierlich aktualisieren für flüssige Kurve
        let calendar = Calendar.current
        let day = calendar.component(.day, from: Date())
        
        // Immer aktualisieren oder neu hinzufügen
        if let lastIndex = monthlyIncomeData.lastIndex(where: { $0.day == day }) {
            // Aktualisiere heutigen Wert
            monthlyIncomeData[lastIndex] = MonthlyPoint(day: day, value: tagesEinnahmen)
        } else {
            // Neuer Tag
            monthlyIncomeData.append(MonthlyPoint(day: day, value: tagesEinnahmen))
        }
        
        if let lastIndex = monthlyCostData.lastIndex(where: { $0.day == day }) {
            // Aktualisiere heutigen Wert
            monthlyCostData[lastIndex] = MonthlyPoint(day: day, value: tagesKosten)
        } else {
            // Neuer Tag
            monthlyCostData.append(MonthlyPoint(day: day, value: tagesKosten))
        }
        
        // Begrenze Monatsdaten auf 31 Tage
        if monthlyIncomeData.count > 31 { monthlyIncomeData.removeFirst() }
        if monthlyCostData.count > 31 { monthlyCostData.removeFirst() }
    }
    
    // MARK: - Kostenbilanz-Aktualisierung (1x pro Minute)
    func updateKostenbilanzMinutely() {
        // Berechne Stromkosten - nur wenn Solar nicht ausreicht
        let stromBedarf = powerUsage / 1000
        let solarVerfuegbar = solarPower / 1000
        
        let stromKosten: Double
        if solarVerfuegbar >= stromBedarf {
            stromKosten = 0 // Solar deckt alles
        } else {
            let zukauf = stromBedarf - solarVerfuegbar
            stromKosten = (zukauf * stromPreis) / 60 // Pro Minute
        }
        
        let wasserKosten = (waterUsage * wasserPreis) / 60
        let heizKosten = (heatingUsage * pelletPreis) / 60
        
        // Nur wenn tatsächlich Kosten anfallen
        let minutenKosten = stromKosten + wasserKosten + heizKosten
        if minutenKosten > 0 {
            tagesKosten += minutenKosten
            monatsKosten += minutenKosten
        }
        
        // Einnahmen - nur wenn Speicher voll und Überschuss
        if currentAutarkieLevel >= maxAutarkieCapacity && solarPower > powerUsage {
            let ueberschuss = (solarPower - powerUsage) / 1000
            let minutenEinnahmen = (ueberschuss * einspeiseVerguetung) / 60
            tagesEinnahmen += minutenEinnahmen
            monatsEinnahmen += minutenEinnahmen
        }
        
        gesamtBilanz = tagesEinnahmen - tagesKosten
    }
    
    // MARK: - Reset Funktionen (für Testing)
    func resetTagesWerte() {
        tagesKosten = 0.0
        tagesEinnahmen = 0.0
    }
    
    func resetMonatsWerte() {
        monatsKosten = 0.0
        monatsEinnahmen = 0.0
        monthlyIncomeData.removeAll()
        monthlyCostData.removeAll()
    }
    
    // MARK: - Kostenbilanz Timer starten/stoppen
    func startKostenbilanzTimer() {
        kostenbilanzTimer = Timer.publish(every: 60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateKostenbilanzMinutely()
            }
    }
    
    func stopKostenbilanzTimer() {
        kostenbilanzTimer?.cancel()
        kostenbilanzTimer = nil
    }
    
    // MARK: - Deinit
    deinit {
        timer?.cancel()
        kostenbilanzTimer?.cancel()
    }
}

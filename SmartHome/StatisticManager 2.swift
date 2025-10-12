import SwiftUI
import Combine

@MainActor
class StatisticManager: ObservableObject {
    
    // MARK: - Basiswerte
    @Published var solarPower: Double = 0.0
    @Published var powerUsage: Double = 0.0
    @Published var waterUsage: Double = 0.0
    @Published var heatingUsage: Double = 0.0
    
    // MARK: - Simulation
    @Published var simulatedHour: Double = 6.0 // Startet um 6 Uhr morgens
    @Published var simulatedDay: Int = 1
    @Published var acceleratedMode: Bool = true // Beschleunigter Modus an/aus
    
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
        // Aktualisiere simulierte Zeit (10 Minuten = 1 Tag)
        // 600 Sekunden / 24 Stunden = 25 Sekunden pro Stunde
        // Bei 2-Sekunden-Ticks: 0.08 Stunden pro Tick
        if acceleratedMode {
            simulatedHour += 0.08
            
            // Neuer Tag wenn 24 Uhr erreicht
            if simulatedHour >= 24.0 {
                simulatedHour = 0.0
                simulatedDay += 1
                
                // Reset Tageswerte
                tagesKosten = 0.0
                tagesEinnahmen = 0.0
            }
        } else {
            // Nutze echte Zeit
            simulatedHour = Double(Calendar.current.component(.hour, from: Date()))
        }
        
        simulateSolarPower()
        simulateConsumption()
        updateAutarkieSpeicher()
        updateCosts()
        appendChartData()
    }
    
    // MARK: - Solarsimulation
    private func simulateSolarPower() {
        let hour = Int(simulatedHour) // Nutze simulierte Zeit
        let base: Double
        
        // Tagesabhängige Solarleistung (realistische Schwankung)
        switch hour {
        case 0...5:
            // Nacht - kein Solar
            base = 0
        case 6:
            // Sonnenaufgang - langsam steigend
            base = Double.random(in: 2000...5000)
        case 7...9:
            // Morgen - steigend
            base = Double.random(in: 8000...15000)
        case 10...14:
            // Mittag - Maximum
            base = Double.random(in: 22000...30000)
        case 15...17:
            // Nachmittag - fallend
            base = Double.random(in: 12000...20000)
        case 18:
            // Abend - stark fallend
            base = Double.random(in: 3000...8000)
        case 19:
            // Sonnenuntergang
            base = Double.random(in: 500...2000)
        default:
            // Nacht
            base = 0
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
    
    // MARK: - Autarkie-Speicher aktualisieren (BEHOBEN + Beschleunigung)
    func updateAutarkieSpeicher() {
        let stromBedarf = powerUsage / 1000 // in kW
        let solarVerfuegbar = solarPower / 1000 // in kW
        
        // Beschleunigungsfaktor: 144x im accelerated mode, 1x sonst
        let speedMultiplier: Double = acceleratedMode ? 144.0 : 1.0
        
        if solarVerfuegbar >= stromBedarf {
            // Solar deckt Verbrauch komplett
            let ueberschuss = solarVerfuegbar - stromBedarf
            
            // Prüfe, ob Speicher voll ist
            if currentAutarkieLevel >= maxAutarkieCapacity {
                // Speicher ist voll → Gesamter Überschuss wird eingespeist
                currentAutarkieLevel = maxAutarkieCapacity
                autarkieStatusText = "Speicher voll — Einspeisung aktiv"
                
                // EINNAHMEN durch Einspeisung (pro 2-Sekunden-Tick, mit Beschleunigung)
                if ueberschuss > 0 {
                    let einnahmen = (ueberschuss * einspeiseVerguetung * speedMultiplier) / 1800
                    tagesEinnahmen += einnahmen
                    monatsEinnahmen += einnahmen
                }
            } else {
                // Speicher ist nicht voll → Versuche zu laden
                let ladekapazitaet = maxAutarkieCapacity - currentAutarkieLevel
                let gain = (ueberschuss * 0.4 * speedMultiplier) / 1800 // Laderate mit Beschleunigung
                
                if gain >= ladekapazitaet {
                    // Mehr Überschuss als in Speicher passt
                    currentAutarkieLevel = maxAutarkieCapacity
                    
                    // Den Rest, der nicht in Speicher passt, einspeisen
                    let nichtGespeichert = ueberschuss - (ladekapazitaet / ((0.4 * speedMultiplier) / 1800))
                    if nichtGespeichert > 0 {
                        let einnahmen = (nichtGespeichert * einspeiseVerguetung * speedMultiplier) / 1800
                        tagesEinnahmen += einnahmen
                        monatsEinnahmen += einnahmen
                        autarkieStatusText = "Speicher wird voll — Einspeisung beginnt"
                    } else {
                        autarkieStatusText = "Speicher fast voll"
                    }
                } else {
                    // Gesamter Überschuss passt in Speicher
                    currentAutarkieLevel += gain
                    autarkieStatusText = "Lädt Speicher mit Solar-Überschuss"
                }
            }
        } else {
            // Solar reicht nicht - prüfe Speicher
            let fehlend = stromBedarf - solarVerfuegbar
            let speicherVerfuegbar = currentAutarkieLevel
            let entladerate = (fehlend * speedMultiplier) / 1800
            
            if speicherVerfuegbar >= entladerate {
                // Speicher kann Differenz decken
                currentAutarkieLevel -= entladerate
                autarkieStatusText = "Versorgt aus Solar + Speicher"
            } else {
                // Speicher reicht auch nicht → Strom kaufen nötig
                currentAutarkieLevel = max(0, currentAutarkieLevel - speicherVerfuegbar)
                
                if currentAutarkieLevel <= 0 {
                    autarkieStatusText = "Speicher leer — Strombezug aktiv"
                } else {
                    autarkieStatusText = "Nutzt Solar + Speicher + Netz"
                }
            }
        }
        
        // Speicher kann nicht unter 0
        currentAutarkieLevel = max(0, currentAutarkieLevel)
    }
    
    // MARK: - Kosten / Einnahmen aktualisieren (mit Beschleunigung)
    private func updateCosts() {
        let stromBedarf = powerUsage / 1000 // in kW
        let solarVerfuegbar = solarPower / 1000 // in kW
        
        // Beschleunigungsfaktor
        let speedMultiplier: Double = acceleratedMode ? 144.0 : 1.0
        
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
            let entladerate = (fehlend * speedMultiplier) / 1800
            
            if speicherVerfuegbar >= entladerate {
                // Speicher deckt Differenz = keine Kosten
                stromKosten = 0
            } else {
                // Müssen Strom kaufen (fehlend - was Speicher liefern kann)
                let stromZukauf = max(0, fehlend - (speicherVerfuegbar * 1800 / speedMultiplier))
                stromKosten = (stromZukauf * stromPreis * speedMultiplier) / 1800
            }
        }
        
        // Heizkosten nur wenn tatsächlich geheizt wird (mit Beschleunigung)
        let heizKosten = heatingUsage > 0 ? (heatingUsage * pelletPreis * speedMultiplier) / 1800 : 0
        
        // Wasserkosten nur wenn Wasser läuft (mit Beschleunigung)
        let wasserKosten = waterUsage > 0 ? (waterUsage * wasserPreis * speedMultiplier) / 1800 : 0
        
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
    
    // MARK: - Simulierte Zeit Helper
    var simulatedTimeString: String {
        let hour = Int(simulatedHour)
        let minute = Int((simulatedHour - Double(hour)) * 60)
        return String(format: "%02d:%02d Uhr", hour, minute)
    }
    
    var simulatedDayString: String {
        return "Tag \(simulatedDay)"
    }
    
    func toggleAcceleratedMode() {
        acceleratedMode.toggle()
        if !acceleratedMode {
            // Zurück zur echten Zeit
            simulatedHour = Double(Calendar.current.component(.hour, from: Date()))
        }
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

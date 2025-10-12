import Foundation

// MARK: - Gerätetypen
/// Repräsentiert die verschiedenen Typen von Smart-Home-Geräten.
/// Jeder Fall besitzt ein Icon, eine lesbare Bezeichnung und ein Accessibility-Label.
/// Diese Enum wird von der `SmartDevice`-Struktur verwendet, um Gerätelogik zu differenzieren.
enum DeviceType: String, CaseIterable, Identifiable {
    case light = "Licht"
    case thermostat = "Thermostat"
    case lock = "Schloss"
    case camera = "Kamera"
    case speaker = "Lautsprecher"
    case plantSensor = "Pflanzensensor"
    case waterValve = "Wasser-Ventil"
    case gameConsole = "Spielkonsole"
    case roboVacuum = "Saugroboter"
    case householdAppliances = "Haushaltsgeräte"
    case entertainment = "Unterhaltung"
    
    /// Eindeutige ID für Identifiable-Protokoll (z. B. für ForEach-Views)
    var id: String { rawValue }

    // MARK: - UI-Darstellung
    
    /// SF Symbol-Name für UI-Icons je nach Gerätetyp
    var iconName: String {
        switch self {
        case .light: return "lightbulb.fill"
        case .thermostat: return "thermometer.medium"
        case .lock: return "lock.fill"
        case .camera: return "video.fill"
        case .speaker: return "hifispeaker.fill"
        case .plantSensor: return "leaf.fill"
        case .waterValve: return "drop.fill"
        case .gameConsole: return "gamecontroller.fill"
        case .roboVacuum: return "circle.circle.fill"
        case .householdAppliances: return "washer.fill"
        case .entertainment: return "tv.fill"
        }
    }

    // MARK: - Accessibility
    
    /// Sprechbare Gerätebezeichnung für VoiceOver / Barrierefreiheit
    var accessibilityLabel: String {
        switch self {
        case .light: return "Licht"
        case .thermostat: return "Heizungsthermostat"
        case .lock: return "Türschloss"
        case .camera: return "Überwachungskamera"
        case .speaker: return "Lautsprecher"
        case .plantSensor: return "Pflanzensensor"
        case .waterValve: return "Wasserventil"
        case .gameConsole: return "Spielkonsole"
        case .roboVacuum: return "Saugroboter"
        case .householdAppliances: return "Haushaltsgeräte"
        case .entertainment: return "Unterhaltungsgerät"
        }
    }
}

// MARK: - SmartDevice
/// Modellstruktur für ein einzelnes Smart-Home-Gerät.
/// Enthält alle relevanten Statuswerte, Energieverbrauch, Sensoren und Zustandslogik.
/// Wird von `SmartHomeView`, `StatusCheckView` etc. genutzt.
struct SmartDevice: Identifiable {
    
    // MARK: - Basisinformationen
    
    /// Eindeutige Geräte-ID (UUID)
    let id: UUID
    
    /// Anzeigename des Geräts, z. B. "Wohnzimmerlampe"
    var name: String
    
    /// Gerätekategorie, z. B. Licht, Kamera, Lautsprecher …
    var type: DeviceType
    
    /// Raumbezeichnung, in dem das Gerät steht
    var room: String

    // MARK: - Hauptstatus
    
    /// Gibt an, ob das Gerät aktiv ist (z. B. eingeschaltet)
    var isOn: Bool
    
    /// Spezieller Status für Schlösser (verriegelt / offen)
    var isLocked: Bool
    
    /// Aktuelle Temperatur (bei Thermostat-Geräten)
    var temperature: Double

    // MARK: - Zusatzsensoren
    
    /// Bodenfeuchtigkeit (0.0–1.0), z. B. für Pflanzensensoren
    var moisture: Double
    
    /// Lichtintensität (0.0–1.0), z. B. für Umgebungslichtsensoren
    var lightLevel: Double
    
    /// Akkustand (0.0–1.0) für Geräte mit Akku (z. B. Saugroboter)
    var battery: Double
    
    /// Gibt an, ob Wasserfluss aktiv ist (bei Ventilen)
    var waterFlow: Bool
    
    /// Aktueller Stromverbrauch in Watt
    var powerUsage: Int

    // MARK: - Energieparameter
    
    /// Entladungsrate pro Simulations-Tick (z. B. Saugroboter)
    var batteryDrainRate: Double = 0.05
    
    /// Ladegeschwindigkeit pro Tick, wenn Gerät am Strom hängt
    var batteryChargeRate: Double = 0.07
    
    /// Stromverbrauch während des Ladevorgangs
    var chargingPowerUsage: Int = 45
    
    /// Standard-Leistungsaufnahme (z. B. Licht = 100 W)
    var defaultWattage: Int = 100

    // MARK: - Initialisierung
    
    /// Erstellt ein neues Smart-Device mit Standardwerten und konfigurierbaren Parametern.
    init(
        id: UUID = UUID(),
        name: String,
        type: DeviceType,
        room: String,
        isOn: Bool = false,
        temperature: Double = 20.0,
        isLocked: Bool = true,
        moisture: Double = 0.6,
        lightLevel: Double = 0.7,
        battery: Double = 0.8,
        waterFlow: Bool = false,
        powerUsage: Int = 0
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.room = room
        self.isOn = isOn
        self.isLocked = isLocked
        self.temperature = temperature
        self.moisture = moisture
        self.lightLevel = lightLevel
        self.battery = battery
        self.waterFlow = waterFlow
        self.powerUsage = powerUsage
    }

    // MARK: - Energie- und Zustandslogik
    /// Aktualisiert den Status und Energieverbrauch des Geräts abhängig vom Typ.
    /// Diese Methode wird in regelmäßigen Intervallen aufgerufen (z. B. durch den Manager),
    /// um dynamische Änderungen wie Akkuverbrauch, Temperatur oder Lichtstärke zu simulieren.
    mutating func updateStatus() {
        switch type {

        case .light:
            // Licht verbraucht Energie nur, wenn es eingeschaltet ist
            powerUsage = isOn ? defaultWattage : 0

        case .thermostat:
            // Energieverbrauch abhängig von der Zieltemperatur
            if isOn {
                let delta = max(0, 22.0 - temperature)
                powerUsage = delta > 0 ? Int(500 + delta * 100) : 50
            } else {
                powerUsage = 0
            }

        case .lock:
            // Elektronisches Schloss – minimaler Verbrauch
            powerUsage = isOn ? 10 : 0

        case .camera:
            // Kamera aktiv = höherer Stromverbrauch
            powerUsage = isOn ? 80 : 0

        case .speaker:
            // Lautsprecher – mittlerer Energiebedarf
            powerUsage = isOn ? 50 : 0

        case .plantSensor:
            // Pflanzensensor – geringe Last, Feuchtigkeitswerte variieren
            powerUsage = isOn ? 5 : 0
            moisture = Double.random(in: 0.4...0.9)

        case .waterValve:
            // Wasser-Ventil schaltet Wasserfluss und Energie um
            powerUsage = isOn ? 30 : 0
            waterFlow = isOn

        case .gameConsole:
            // Spielekonsole mit konstanter Leistungsaufnahme
            powerUsage = isOn ? 150 : 0

        case .roboVacuum:
            // Saugroboter simuliert Entladung und Aufladung
            if isOn {
                battery -= batteryDrainRate
                powerUsage = 80
                if battery <= 0 {
                    battery = 0
                    isOn = false
                    powerUsage = 0
                }
            } else if battery < 1.0 {
                battery += batteryChargeRate
                powerUsage = chargingPowerUsage
            } else {
                battery = 1.0
                powerUsage = 0
            }

        case .householdAppliances:
            // Haushaltsgeräte: wechselnder Verbrauch je nach Phase
            if isOn {
                let cyclePower = Int.random(in: 800...2000)
                powerUsage = cyclePower
            } else {
                // Standby-Verbrauch
                powerUsage = 10
            }

        case .entertainment:
            // Unterhaltungselektronik: variabler Verbrauch & Helligkeit
            if isOn {
                powerUsage = Int.random(in: 60...200)
                lightLevel = Double.random(in: 0.6...1.0)
            } else {
                powerUsage = 5
                lightLevel = 0.2
            }
        }
    }

    // MARK: - Accessibility Helpers
    /// Gibt eine sprechbare Statusbeschreibung für VoiceOver aus.
    /// Hilfreich für Barrierefreiheit oder Debug-Ausgaben in der UI.
    var statusDescription: String {
        switch type {
        case .light:
            return isOn ? "Licht eingeschaltet" : "Licht ausgeschaltet"
        case .thermostat:
            return isOn
                ? "Heizung aktiv, \(Int(temperature)) Grad Celsius"
                : "Heizung ausgeschaltet"
        case .lock:
            return isLocked ? "Tür verriegelt" : "Tür geöffnet"
        case .camera:
            return isOn ? "Kamera aktiv" : "Kamera ausgeschaltet"
        case .speaker:
            return isOn ? "Lautsprecher aktiv" : "Lautsprecher ausgeschaltet"
        case .plantSensor:
            return "Feuchtigkeit \(Int(moisture * 100)) %, Licht \(Int(lightLevel * 100)) %"
        case .waterValve:
            return waterFlow ? "Wasser läuft" : "Wasser ausgeschaltet"
        case .gameConsole:
            return isOn ? "Konsole eingeschaltet" : "Konsole ausgeschaltet"
        case .roboVacuum:
            return isOn
                ? "Saugroboter aktiv, Akku \(Int(battery * 100)) %"
                : "Saugroboter im Standby, Akku \(Int(battery * 100)) %"
        case .householdAppliances:
            return isOn ? "Haushaltsgerät in Betrieb" : "Haushaltsgerät im Standby"
        case .entertainment:
            return isOn ? "Unterhaltung aktiv" : "Unterhaltung ausgeschaltet"
        }
    }
}

import Foundation

// MARK: - Gerätetypen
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

    var id: String { rawValue }

    // Icons für UI (SF Symbols)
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

    // Accessibility Labels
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
struct SmartDevice: Identifiable {
    let id: UUID
    var name: String
    var type: DeviceType
    var room: String

    // Hauptstatus
    var isOn: Bool
    var isLocked: Bool
    var temperature: Double

    // Zusatzsensoren
    var moisture: Double  // Pflanzenfeuchtigkeit (0–1)
    var lightLevel: Double  // Lichtintensität (0–1)
    var battery: Double  // Akkustand (0–1)
    var waterFlow: Bool  // Wasserfluss aktiv/inaktiv
    var powerUsage: Int  // Aktueller Stromverbrauch in Watt

    // Erweiterte Parameter für realistische Energie- & Akku-Logik
    var batteryDrainRate: Double = 0.05  // Akkuverbrauch pro Tick (RoboVac)
    var batteryChargeRate: Double = 0.07  // Akkuaufladung pro Tick (RoboVac)
    var chargingPowerUsage: Int = 45  // Stromverbrauch beim Laden (Watt)
    var defaultWattage: Int = 100  // Basisverbrauch (Licht etc.)

    // MARK: - Initialisierung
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
    /// Liefert den aktuellen Verbrauch abhängig vom Gerätestatus
    mutating func updateStatus() {
        switch type {

        case .light:
            powerUsage = isOn ? defaultWattage : 0

        case .thermostat:
            if isOn {
                let delta = max(0, 22.0 - temperature)
                powerUsage = delta > 0 ? Int(500 + delta * 100) : 50
            } else {
                powerUsage = 0
            }

        case .lock:
            powerUsage = isOn ? 10 : 0

        case .camera:
            powerUsage = isOn ? 80 : 0

        case .speaker:
            powerUsage = isOn ? 50 : 0

        case .plantSensor:
            powerUsage = isOn ? 5 : 0
            moisture = Double.random(in: 0.4...0.9)

        case .waterValve:
            powerUsage = isOn ? 30 : 0
            waterFlow = isOn

        case .gameConsole:
            powerUsage = isOn ? 150 : 0

        case .roboVacuum:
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
            // Haushaltsgeräte – z. B. Waschmaschine, Trockner, Kühlschrank
            if isOn {
                // Simuliere unterschiedliche Energiephasen
                let cyclePower = Int.random(in: 800...2000)
                powerUsage = cyclePower
            } else {
                // Standby-Verbrauch
                powerUsage = 10
            }

        case .entertainment:
            // Unterhaltung – z. B. Fernseher, Beamer, Spielkonsole, Receiver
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

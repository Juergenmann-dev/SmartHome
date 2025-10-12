import SwiftUI

// MARK: - Room View
/// Interaktive Hausübersicht mit 3D-Raumdarstellung
/// Verantwortlich für:
/// - Anzeige aller Räume als interaktive Kacheln mit 3D-Visualisierung
/// - Filtern von Geräten nach ausgewähltem Raum
/// - Anzeige der Raumtemperatur via Gauge
/// - Badge-System für aktive Geräte pro Raum
/// - 3D-Modelle der Räume mit Möbeln und Geräte-Icons
struct RoomView: View {
    
    // MARK: - Properties
    
    /// Steuert Sichtbarkeit der View (für Modal-Präsentation)
    /// Wird von Parent-View gesetzt → View kann sich selbst schließen
    @Binding var isShowing: Bool
    
    /// Aktuell ausgewählter Raum für Filterung in Parent-View
    /// Bidirektionales Binding → Auswahl wird nach oben propagiert
    @Binding var selectedRoom: String
    
    /// Array aller Smart Home Geräte
    /// Read-only → wird nur zum Filtern und Anzeigen verwendet
    var devices: [SmartDevice]
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header mit Titel, Schließen-Button und optionaler Temperaturanzeige
            header
            
            // Scrollbare Raumübersicht
            ScrollView {
                VStack(spacing: 16) {
                    housePlan
                }
                .padding()
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
    }
    
    // MARK: - Header Section
    
    /// Header-Bereich mit Titel, Schließen-Button und optionaler Raumtemperatur
    /// Zeigt Temperatur-Gauge nur wenn ein spezifischer Raum ausgewählt ist
    private var header: some View {
        VStack(spacing: 0) {
            // Titel-Zeile mit Schließen-Button
            HStack {
                Text("Hausübersicht")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isShowing = false
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .symbolRenderingMode(.hierarchical)
                }
                .accessibilityLabel("Schließen")
            }
            .padding()
            
            // Raumtemperatur-Gauge wenn Raum ausgewählt
            // Conditional Rendering: nur sichtbar bei spezifischer Raumauswahl
            if selectedRoom != "Wohnzimmer" || !selectedRoom.isEmpty {
                roomTemperatureGauge
                    .padding(.horizontal)
                    .padding(.bottom, 12)
            }
        }
        .background(Color(.systemBackground))
    }
    
    // MARK: - Raumtemperatur Gauge
    
    /// Zeigt Durchschnittstemperatur des ausgewählten Raums
    /// Berechnung:
    /// - Filtert Geräte nach aktuellem Raum
    /// - Findet alle Thermostate im Raum
    /// - Berechnet Durchschnittstemperatur (Fallback: 20°C)
    /// Features:
    /// - Circular Gauge mit Farbverlauf (blau → rot)
    /// - Dynamische Textfarbe basierend auf Temperatur
    /// - Glasmorphism-Design mit Gradient-Overlay
    private var roomTemperatureGauge: some View {
        // Geräte des ausgewählten Raums filtern
        let roomDevices = devices.filter { $0.room == selectedRoom }
        
        // Nur Thermostate berücksichtigen
        let thermostats = roomDevices.filter { $0.type == .thermostat }
        
        // Durchschnittstemperatur berechnen (oder 20°C als Fallback)
        let avgTemp = thermostats.isEmpty ? 20.0 : thermostats.map { $0.temperature }.reduce(0, +) / Double(thermostats.count)
        
        return VStack(spacing: 8) {
            // Info-Zeile mit Icon, Label und Raumnamen
            HStack {
                Image(systemName: "thermometer.medium")
                    .foregroundStyle(LinearGradient.heatingGradient)
                Text("Raumtemperatur")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(selectedRoom)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            // Circular Gauge mit Temperaturbereich 15-30°C
            Gauge(value: avgTemp, in: 15...30) {
                // Label unter dem Gauge
                Text("\(Int(avgTemp))°C")
                    .font(.caption2)
                    .fontWeight(.semibold)
            } currentValueLabel: {
                // Zentraler Wert im Gauge
                // Farbe abhängig von Temperatur:
                // < 18°C: Blau (kalt)
                // 18-22°C: Grün (optimal)
                // > 22°C: Orange/Rot (warm)
                Text("\(Int(avgTemp))°")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        avgTemp < 18 ? LinearGradient.waterGradient :
                        avgTemp < 22 ? LinearGradient.autarkieGradient :
                        LinearGradient.heatingGradient
                    )
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(
                // Farbverlauf von Blau (kalt) über Grün zu Rot (warm)
                Gradient(colors: [
                    .blue,
                    .cyan,
                    .green,
                    .yellow,
                    .orange,
                    .red
                ])
            )
            .scaleEffect(0.8)
        }
        .padding(12)
        // Glasmorphism-Effekt
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LinearGradient.heatingGradient.opacity(0.08))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(LinearGradient.heatingGradient.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - House Plan Grid
    
    /// 8 Raum-Buttons in 4x2 Grid
    /// Layout:
    /// Row 1: Wohnzimmer, Schlafzimmer
    /// Row 2: Küche, Kinderzimmer
    /// Row 3: Bad, Flur
    /// Row 4: HWR, Garten
    private var housePlan: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                roomButton(icon: "sofa.fill", title: "Wohnzimmer", filter: "Wohnzimmer")
                roomButton(icon: "bed.double.fill", title: "Schlafzimmer", filter: "Schlafzimmer")
            }
            
            HStack(spacing: 12) {
                roomButton(icon: "refrigerator.fill", title: "Küche", filter: "Küche")
                roomButton(icon: "studentdesk", title: "Kinderzimmer", filter: "Kinderzimmer")
            }
            
            HStack(spacing: 12) {
                roomButton(icon: "shower.fill", title: "Bad", filter: "Bad")
                roomButton(icon: "figure.walk", title: "Flur", filter: "Flur")
            }
            
            HStack(spacing: 12) {
                roomButton(icon: "washer.fill", title: "HWR", filter: "HWR")
                roomButton(icon: "leaf.fill", title: "Garten", filter: "Garten")
            }
        }
    }
    
    // MARK: - Room Button
    
    /// Interaktive Raum-Kachel mit 3D-Visualisierung
    /// Features:
    /// - 3D-Modell des Raums mit Möbeln
    /// - Badge mit Anzahl aktiver Geräte
    /// - Geräteanzahl-Label
    /// - Selektions-Highlight via Border
    /// - Accessibility-Support
    ///
    /// - Parameters:
    ///   - icon: SF Symbol für Icon-Darstellung
    ///   - title: Anzeigename des Raums
    ///   - filter: Filterwert für Geräte-Array
    private func roomButton(icon: String, title: String, filter: String) -> some View {
        // Geräte des Raums filtern
        let roomDevices = devices.filter { $0.room == filter }
        
        // Aktive Geräte zählen
        // Aktiv = isOn ODER (Lock && nicht gesperrt)
        let activeCount = roomDevices.filter { device in
            device.isOn || (device.type == .lock && !device.isLocked)
        }.count
        
        return Button {
            // Bei Tap: Raum auswählen und View schließen
            withAnimation(.easeInOut(duration: 0.3)) {
                selectedRoom = filter
                isShowing = false
            }
        } label: {
            VStack(spacing: 0) {
                // 3D-Raum-Visualisierung mit Badge
                ZStack {
                    // 3D-Modell basierend auf Raumtyp
                    room3DModel(for: filter)
                        .frame(height: 80)
                        .frame(maxWidth: .infinity)
                    
                    // Badge mit Anzahl aktiver Geräte
                    // Nur sichtbar wenn Geräte aktiv sind
                    if activeCount > 0 {
                        VStack {
                            HStack {
                                Spacer()
                                Text("\(activeCount)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .frame(width: 22, height: 22)
                                    .background(Color.orange)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                            }
                            Spacer()
                        }
                        .padding(8)
                    }
                }
                
                // Info-Bereich mit Icon, Name und Geräteanzahl
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: icon)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text(title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Spacer()
                    }
                    
                    Text("\(roomDevices.count) Geräte")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemBackground))
            }
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            // Blaue Border bei Selektion
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedRoom == filter ? Color.blue : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(roomDevices.count) Geräte, \(activeCount) aktiv")
    }
    
    // MARK: - 3D Room Models Router
    
    /// Router für 3D-Raum-Modelle
    /// Wählt basierend auf Raumnamen das entsprechende 3D-Modell
    /// Jedes Modell zeigt:
    /// - Boden und Wände in isometrischer Perspektive
    /// - Raumspezifische Möbel und Einrichtung
    /// - Geräte-Icons an passenden Positionen
    @ViewBuilder
    private func room3DModel(for room: String) -> some View {
        let roomDevices = devices.filter { $0.room == room }
        
        switch room {
        case "Wohnzimmer":
            wohnzimmer3D(devices: roomDevices)
        case "Schlafzimmer":
            schlafzimmer3D(devices: roomDevices)
        case "Küche":
            kueche3D(devices: roomDevices)
        case "Kinderzimmer":
            kinderzimmer3D(devices: roomDevices)
        case "Bad":
            bad3D(devices: roomDevices)
        case "Flur":
            flur3D(devices: roomDevices)
        case "HWR":
            hwr3D(devices: roomDevices)
        case "Garten":
            garten3D(devices: roomDevices)
        default:
            EmptyView()
        }
    }
    
    // MARK: - 3D Wohnzimmer
    
    /// 3D-Modell des Wohnzimmers
    /// Enthält:
    /// - Boden, linke Wand, Rückwand (isometrische Perspektive)
    /// - Sofa (braun)
    /// - Teppich (rot)
    /// - Geräte: Licht (Decke), Thermostat (Wand), Lock (Tür)
    private func wohnzimmer3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden (hellgrau, vorne)
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Linke Wand (dunkelgrau)
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            // Rückwand (mittelgrau)
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Sofa (braun, zentral positioniert)
            Path { path in
                path.move(to: CGPoint(x: 60, y: 55))
                path.addLine(to: CGPoint(x: 100, y: 55))
                path.addLine(to: CGPoint(x: 105, y: 60))
                path.addLine(to: CGPoint(x: 55, y: 60))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.7))
            
            // Teppich (roter Akzent)
            Path { path in
                path.move(to: CGPoint(x: 50, y: 65))
                path.addLine(to: CGPoint(x: 110, y: 65))
                path.addLine(to: CGPoint(x: 115, y: 73))
                path.addLine(to: CGPoint(x: 45, y: 73))
                path.closeSubpath()
            }
            .fill(Color.red.opacity(0.5))
            
            // Geräte-Icons an definierten Positionen
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),       // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 45),  // Heizung an Wand
                .lock: CGPoint(x: 120, y: 50)        // Terrassentür
            ])
        }
    }
    
    // MARK: - 3D Schlafzimmer
    
    /// 3D-Modell des Schlafzimmers
    /// Enthält:
    /// - Isometrische Raum-Geometrie
    /// - Doppelbett mit 2 Kissen
    /// - Geräte: Licht, Thermostat, Saugroboter
    private func schlafzimmer3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Wände (linke Wand + Rückwand)
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Bett (blaue Bettdecke)
            Path { path in
                path.move(to: CGPoint(x: 50, y: 45))
                path.addLine(to: CGPoint(x: 110, y: 45))
                path.addLine(to: CGPoint(x: 115, y: 55))
                path.addLine(to: CGPoint(x: 45, y: 55))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.3))
            
            // Kissen links
            Path { path in
                path.move(to: CGPoint(x: 55, y: 40))
                path.addLine(to: CGPoint(x: 75, y: 40))
                path.addLine(to: CGPoint(x: 77, y: 45))
                path.addLine(to: CGPoint(x: 53, y: 45))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.8))
            
            // Kissen rechts
            Path { path in
                path.move(to: CGPoint(x: 85, y: 40))
                path.addLine(to: CGPoint(x: 105, y: 40))
                path.addLine(to: CGPoint(x: 107, y: 45))
                path.addLine(to: CGPoint(x: 83, y: 45))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.8))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),         // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 45),    // Heizung
                .roboVacuum: CGPoint(x: 100, y: 65)    // Saugroboter
            ])
        }
    }
    
    // MARK: - 3D Küche
    
    /// 3D-Modell der Küche
    /// Enthält:
    /// - Küchenzeile mit Arbeitsplatte (weiß)
    /// - Kühlschrank (weiß)
    /// - Geräte: Licht, Thermostat, Lautsprecher
    private func kueche3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Wände
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Küchenzeile (graue Unterschränke)
            Path { path in
                path.move(to: CGPoint(x: 35, y: 40))
                path.addLine(to: CGPoint(x: 120, y: 40))
                path.addLine(to: CGPoint(x: 125, y: 50))
                path.addLine(to: CGPoint(x: 30, y: 50))
                path.closeSubpath()
            }
            .fill(Color.gray.opacity(0.6))
            
            // Arbeitsplatte (weiß, dünn)
            Path { path in
                path.move(to: CGPoint(x: 35, y: 38))
                path.addLine(to: CGPoint(x: 120, y: 38))
                path.addLine(to: CGPoint(x: 125, y: 42))
                path.addLine(to: CGPoint(x: 30, y: 42))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.9))
            
            // Kühlschrank (weiß)
            Path { path in
                path.move(to: CGPoint(x: 105, y: 30))
                path.addLine(to: CGPoint(x: 120, y: 30))
                path.addLine(to: CGPoint(x: 125, y: 50))
                path.addLine(to: CGPoint(x: 100, y: 50))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),       // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 35),  // Heizung
                .speaker: CGPoint(x: 60, y: 32)      // Smart Speaker
            ])
        }
    }
    
    // MARK: - 3D Kinderzimmer
    
    /// 3D-Modell des Kinderzimmers
    /// Enthält:
    /// - Spielteppich (grün)
    /// - Schreibtisch (braun)
    /// - Spielzeugkiste (blau)
    /// - Geräte: Licht, Thermostat, Spielekonsole
    private func kinderzimmer3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Wände
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Spielteppich (grün)
            Path { path in
                path.move(to: CGPoint(x: 50, y: 60))
                path.addLine(to: CGPoint(x: 110, y: 60))
                path.addLine(to: CGPoint(x: 115, y: 70))
                path.addLine(to: CGPoint(x: 45, y: 70))
                path.closeSubpath()
            }
            .fill(Color.green.opacity(0.4))
            
            // Schreibtisch (braun)
            Path { path in
                path.move(to: CGPoint(x: 35, y: 45))
                path.addLine(to: CGPoint(x: 70, y: 45))
                path.addLine(to: CGPoint(x: 73, y: 52))
                path.addLine(to: CGPoint(x: 32, y: 52))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.6))
            
            // Spielzeugkiste (blau)
            Path { path in
                path.move(to: CGPoint(x: 90, y: 50))
                path.addLine(to: CGPoint(x: 110, y: 50))
                path.addLine(to: CGPoint(x: 113, y: 58))
                path.addLine(to: CGPoint(x: 87, y: 58))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.5))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),          // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 40),     // Heizung
                .gameConsole: CGPoint(x: 100, y: 45)    // Spielekonsole
            ])
        }
    }
    
    // MARK: - 3D Bad
    
    /// 3D-Modell des Badezimmers
    /// Enthält:
    /// - Fliesenboden (weiß)
    /// - Badewanne (weiß)
    /// - Waschbecken (weiß)
    /// - Geräte: Licht, Thermostat, Lautsprecher
    private func bad3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden (Fliesen - weiß)
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.9))
            
            // Wände
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Badewanne (weiß)
            Path { path in
                path.move(to: CGPoint(x: 35, y: 50))
                path.addLine(to: CGPoint(x: 80, y: 50))
                path.addLine(to: CGPoint(x: 83, y: 60))
                path.addLine(to: CGPoint(x: 32, y: 60))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Waschbecken (weiß)
            Path { path in
                path.move(to: CGPoint(x: 95, y: 45))
                path.addLine(to: CGPoint(x: 115, y: 45))
                path.addLine(to: CGPoint(x: 118, y: 50))
                path.addLine(to: CGPoint(x: 92, y: 50))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),       // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 40),  // Heizung
                .speaker: CGPoint(x: 110, y: 25)     // Wasserfester Lautsprecher
            ])
        }
    }
    
    // MARK: - 3D Flur
    
    /// 3D-Modell des Flurs
    /// Enthält:
    /// - Haustür (braun) mit Türgriff (gelb)
    /// - Garderobe (braun)
    /// - Geräte: Licht, Türschloss, Kamera
    private func flur3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Wände
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Haustür (braun)
            Path { path in
                path.move(to: CGPoint(x: 110, y: 30))
                path.addLine(to: CGPoint(x: 130, y: 30))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 120, y: 70))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.8))
            
            // Türgriff (gelber Kreis)
            Circle()
                .fill(Color.yellow.opacity(0.8))
                .frame(width: 3, height: 3)
                .position(x: 125, y: 50)
            
            // Garderobe (braun, links an Wand)
            Path { path in
                path.move(to: CGPoint(x: 35, y: 35))
                path.addLine(to: CGPoint(x: 70, y: 35))
                path.addLine(to: CGPoint(x: 72, y: 55))
                path.addLine(to: CGPoint(x: 33, y: 55))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.5))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),      // Deckenlampe
                .lock: CGPoint(x: 125, y: 40),      // Smartes Türschloss
                .camera: CGPoint(x: 135, y: 25)     // Türkamera
            ])
        }
    }
    
    // MARK: - 3D HWR (Hauswirtschaftsraum)
    
    /// 3D-Modell des Hauswirtschaftsraums
    /// Enthält:
    /// - Waschmaschine (weiß) mit rundem Bullauge
    /// - Trockner (weiß) mit rundem Bullauge
    /// - Regal (braun)
    /// - Geräte: Licht, Thermostat, Lautsprecher
    private func hwr3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray5))
            
            // Wände
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Waschmaschine (weiß)
            Path { path in
                path.move(to: CGPoint(x: 40, y: 40))
                path.addLine(to: CGPoint(x: 65, y: 40))
                path.addLine(to: CGPoint(x: 67, y: 55))
                path.addLine(to: CGPoint(x: 38, y: 55))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Bullauge Waschmaschine
            Circle()
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 12, height: 12)
                .position(x: 52, y: 45)
            
            // Trockner (weiß)
            Path { path in
                path.move(to: CGPoint(x: 75, y: 40))
                path.addLine(to: CGPoint(x: 100, y: 40))
                path.addLine(to: CGPoint(x: 102, y: 55))
                path.addLine(to: CGPoint(x: 73, y: 55))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Bullauge Trockner
            Circle()
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 12, height: 12)
                .position(x: 87, y: 45)
            
            // Regal (braun)
            Path { path in
                path.move(to: CGPoint(x: 110, y: 35))
                path.addLine(to: CGPoint(x: 125, y: 35))
                path.addLine(to: CGPoint(x: 127, y: 60))
                path.addLine(to: CGPoint(x: 108, y: 60))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.6))
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),       // Deckenlampe
                .thermostat: CGPoint(x: 25, y: 40),  // Heizung
                .speaker: CGPoint(x: 52, y: 38)      // Lautsprecher
            ])
        }
    }
    
    // MARK: - 3D Garten
    
    /// 3D-Modell des Gartens
    /// Enthält:
    /// - Grasfläche (grün)
    /// - Himmel (hellblau)
    /// - Zaun (braun, 5 Pfosten)
    /// - Pflanzen (grüne und rote Kreise)
    /// - Geräte: Außenlicht, Pflanzensensor, Wasserventil, Kamera
    private func garten3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Gras (grüner Boden)
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color.green.opacity(0.4))
            
            // Himmel/Hintergrund (hellblau)
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 30))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.2))
            
            // Zaun (5 braune Pfosten)
            ForEach(0..<5) { i in
                Path { path in
                    let x = 40 + Double(i * 20)
                    path.move(to: CGPoint(x: x, y: 40))
                    path.addLine(to: CGPoint(x: x, y: 60))
                }
                .stroke(Color.brown.opacity(0.7), lineWidth: 2)
            }
            
            // Pflanzen (grüne Kreise)
            Circle()
                .fill(Color.green.opacity(0.7))
                .frame(width: 15, height: 15)
                .position(x: 50, y: 55)
            
            Circle()
                .fill(Color.green.opacity(0.7))
                .frame(width: 12, height: 12)
                .position(x: 90, y: 58)
            
            // Blume (roter Akzent)
            Circle()
                .fill(Color.red.opacity(0.6))
                .frame(width: 8, height: 8)
                .position(x: 110, y: 60)
            
            // Geräte-Icons
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 30, y: 35),          // Außenbeleuchtung
                .plantSensor: CGPoint(x: 90, y: 52),    // Bodensensor
                .waterValve: CGPoint(x: 110, y: 54),    // Bewässerung
                .camera: CGPoint(x: 130, y: 30)         // Außenkamera
            ])
        }
    }
    
    // MARK: - Device Icons Helper
    
    /// Platziert Geräte-Icons an definierten Positionen im 3D-Raum
    /// Filtert Geräte nach Typ und positioniert sie gemäß positions-Dictionary
    ///
    /// - Parameters:
    ///   - devices: Array der anzuzeigenden Geräte
    ///   - positions: Dictionary mit DeviceType als Key und CGPoint als Position
    @ViewBuilder
    private func deviceIcons(devices: [SmartDevice], positions: [DeviceType: CGPoint]) -> some View {
        ForEach(devices) { device in
            if let position = positions[device.type] {
                deviceIcon(for: device)
                    .position(position)
            }
        }
    }
    
    // MARK: - Device Icon
    
    /// Erstellt ein einzelnes Geräte-Icon mit Status-Effekten
    /// Features:
    /// - Glow-Effekt für aktive Geräte
    /// - Farbcodierung nach Gerätestatus
    /// - SF Symbol mit Hierarchical Rendering
    /// - Pulse und VariableColor Animationen
    ///
    /// Aktiv-Logik:
    /// - isOn = true ODER
    /// - Lock && nicht gesperrt ODER
    /// - WaterValve && Wasserfluss aktiv
    @ViewBuilder
    private func deviceIcon(for device: SmartDevice) -> some View {
        let isActive = device.isOn || (device.type == .lock && !device.isLocked) ||
                      (device.type == .waterValve && device.waterFlow)
        
        ZStack {
            // Glow-Effekt für aktive Geräte (sanfter Schein)
            if isActive {
                Circle()
                    .fill(iconColor(for: device).opacity(0.3))
                    .frame(width: 16, height: 16)
                    .blur(radius: 3)
            }
            
            // Geräte-Icon mit Status-Farbe
            Image(systemName: device.type.iconName)
                .font(.system(size: 10))
                .foregroundStyle(isActive ? iconColor(for: device) : Color(.systemGray3))
                .symbolRenderingMode(.hierarchical)
                // Pulsierender Effekt bei Aktivität
                .symbolEffect(.pulse, isActive: isActive)
                // Variable Color nur für Licht und Wasserventil
                .symbolEffect(.variableColor, isActive: isActive && (device.type == .light || device.type == .waterValve))
        }
    }
    
    // MARK: - Icon Color Helper
    
    /// Bestimmt Icon-Farbe basierend auf Gerätetyp und Status
    /// Farbcodierung:
    /// - Licht: Gelb
    /// - Thermostat: Orange
    /// - Lock: Rot (gesperrt) / Grün (offen)
    /// - Kamera: Blau
    /// - Lautsprecher: Lila
    /// - Pflanzensensor: Grün
    /// - Wasserventil: Blau
    /// - Spielekonsole: Lila
    /// - Saugroboter: Orange
    /// - Haushaltsgeräte: Lila
    /// - Entertainment: Lila
    private func iconColor(for device: SmartDevice) -> Color {
        switch device.type {
        case .light:
            return .yellow
        case .thermostat:
            return .orange
        case .lock:
            return device.isLocked ? .red : .green
        case .camera:
            return .blue
        case .speaker:
            return .purple
        case .plantSensor:
            return .green
        case .waterValve:
            return .blue
        case .gameConsole:
            return .purple
        case .roboVacuum:
            return .orange
        case .householdAppliances:
            return .purple
        case .entertainment:
            return .purple
        }
    }
}

// MARK: - Preview
/// Preview Helper für RoomView mit Sample-Daten
/// Zeigt 5 Test-Geräte in verschiedenen Räumen
struct RoomView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            RoomView(
                isShowing: .constant(true),
                selectedRoom: .constant("Wohnzimmer"),
                devices: [
                    SmartDevice(name: "Deckenlampe", type: .light, room: "Wohnzimmer", isOn: true),
                    SmartDevice(name: "Heizung", type: .thermostat, room: "Wohnzimmer", isOn: false),
                    SmartDevice(name: "Terrassentür", type: .lock, room: "Wohnzimmer"),
                    SmartDevice(name: "Deckenlampe", type: .light, room: "Schlafzimmer"),
                    SmartDevice(name: "Nachttischlampe", type: .light, room: "Schlafzimmer", isOn: true)
                ]
            )
            .padding()
        }
    }
}

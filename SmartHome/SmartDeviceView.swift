import SwiftUI

// MARK: - SmartDeviceView
/// Einzelansicht für ein Smart-Home-Gerät.
/// Verantwortlich für:
/// - Darstellung von Icon, Name, Raum und Gerätestatus.
/// - Interaktive Steuerung (z. B. Schalter, Slider, Buttons).
/// - Dynamische Anpassung von Farben, Symbolen und Animationen.
/// - Barrierefreie Labels (VoiceOver-Unterstützung).
struct SmartDeviceView: View {
    
    /// Bindung auf ein einzelnes `SmartDevice`.
    /// Änderungen hier aktualisieren automatisch den Gerätezustand in der Elternansicht.
    @Binding var device: SmartDevice

    // MARK: - View Body
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            iconHeader
            deviceInfo
            control
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 230)
        .appCard(gradient: deviceGradient, shadowColor: shadowColor)
    }
    
    // MARK: - Icon Header
    /// Zeigt das Hauptsymbol des Geräts mit Farbverlauf, Animation und Helligkeitseffekt.
    private var iconHeader: some View {
        VStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(deviceGradient)
                    .frame(width: 50, height: 50)
                    .blur(radius: 12)
                    .opacity(device.isOn ? 0.5 : 0.2)
                
                Image(systemName: device.type.iconName)
                    .font(.system(size: 28))
                    .foregroundStyle(deviceGradient)
                    .symbolEffect(.pulse, isActive: device.isOn)
            }
        }
    }
    
    // MARK: - Device Info
    /// Zeigt den Gerätenamen, den Raum und den Typ unter dem Symbol.
    private var deviceInfo: some View {
        VStack(spacing: AppSpacing.xs) {
            Text(device.name)
                .font(AppTypography.headline)
                .fontWeight(.semibold)
                .foregroundStyle(Color.primary)
                .lineLimit(1)
            
            HStack(spacing: 4) {
                Text(device.room)
                Text("•")
                Text(device.type.rawValue)
            }
            .font(AppTypography.caption1)
            .foregroundStyle(Color.secondary)
        }
    }

    // MARK: - Controls
    /// Dynamische Steuerungsansicht basierend auf dem Gerätetyp.
    /// Je nach Typ: Toggle, Button, Slider oder Sensoranzeige.
    @ViewBuilder
    private var control: some View {
        switch device.type {
            
        // MARK: Licht / Kamera / Speaker / Konsole / Unterhaltung
        case .light, .camera, .speaker, .gameConsole, .entertainment:
            VStack(spacing: AppSpacing.sm) {
                Toggle("", isOn: $device.isOn)
                    .labelsHidden()
                    .tint(Color.appTeal)
                
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(AppTypography.caption2)
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .symbolEffect(.pulse, isActive: device.isOn && device.powerUsage > 0)
                    
                    Text("\(device.powerUsage) W")
                        .font(AppTypography.caption1)
                        .fontWeight(.medium)
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .monospacedDigit()
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(device.name), \(device.isOn ? "eingeschaltet" : "ausgeschaltet"), \(device.powerUsage) Watt")
            .accessibilityAddTraits(.isButton)

        // MARK: Thermostat
        case .thermostat:
            VStack(spacing: AppSpacing.sm) {
                Toggle("", isOn: $device.isOn)
                    .labelsHidden()
                    .tint(Color.appTeal)
                
                Slider(value: $device.temperature, in: 15...30, step: 1)
                    .tint(device.temperature > 23 ? .orange : .blue)
                    .accessibilityLabel("Temperatur einstellen")
                    .accessibilityValue("\(Int(device.temperature)) Grad Celsius")
                
                HStack(spacing: 6) {
                    Image(systemName: "thermometer.medium")
                        .font(AppTypography.caption2)
                        .foregroundStyle(LinearGradient.heatingGradient)
                    
                    Text("\(Int(device.temperature))°C")
                        .font(AppTypography.caption1)
                        .fontWeight(.medium)
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .monospacedDigit()
                    
                    Spacer()
                    
                    Text(device.isOn ? "\(device.powerUsage) W" : "0 W")
                        .font(AppTypography.caption2)
                        .foregroundStyle(Color.secondary)
                        .monospacedDigit()
                }
            }

        // MARK: Schloss
        case .lock:
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    device.isLocked.toggle()
                }
            } label: {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: device.isLocked ? "lock.fill" : "lock.open.fill")
                        .symbolEffect(.bounce, value: device.isLocked)
                    Text(device.isLocked ? "Verriegelt" : "Öffnen")
                        .fontWeight(.semibold)
                }
                .font(AppTypography.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(device.isLocked ? LinearGradient.coralGradient : LinearGradient.autarkieGradient)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(device.isLocked ? "Tür verriegelt. Tippen zum Öffnen" : "Tür geöffnet. Tippen zum Verriegeln")

        // MARK: Pflanzensensor
        case .plantSensor:
            VStack(spacing: 6) {
                // Feuchtigkeit
                HStack {
                    Image(systemName: "drop.fill")
                        .font(AppTypography.caption2)
                        .foregroundStyle(LinearGradient.waterGradient)
                    ProgressView(value: device.moisture)
                        .tint(device.moisture > 0.7 ? .green : device.moisture > 0.4 ? .orange : .red)
                    Text("\(Int(device.moisture * 100))%")
                        .font(AppTypography.caption2)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Feuchtigkeit \(Int(device.moisture * 100)) Prozent")
                
                // Lichtstärke
                HStack {
                    Image(systemName: "sun.max.fill")
                        .font(AppTypography.caption2)
                        .foregroundStyle(LinearGradient.solarGradient)
                    ProgressView(value: device.lightLevel)
                        .tint(.yellow)
                    Text("\(Int(device.lightLevel * 100))%")
                        .font(AppTypography.caption2)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Lichtstärke \(Int(device.lightLevel * 100)) Prozent")
            }

        // MARK: Wasser-Ventil
        case .waterValve:
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    device.waterFlow.toggle()
                }
            } label: {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: device.waterFlow ? "drop.fill" : "drop")
                        .symbolEffect(.pulse, isActive: device.waterFlow)
                    Text(device.waterFlow ? "Läuft" : "Starten")
                        .fontWeight(.semibold)
                }
                .font(AppTypography.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(device.waterFlow ? LinearGradient.waterGradient : LinearGradient(colors: [Color(.systemGray4)], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(device.waterFlow ? "Wasser läuft. Tippen zum Stoppen" : "Wasser gestoppt. Tippen zum Starten")

        // MARK: Saugroboter
        case .roboVacuum:
            VStack(spacing: AppSpacing.sm) {
                // Start/Pause-Button
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        device.isOn.toggle()
                    }
                } label: {
                    HStack(spacing: AppSpacing.sm) {
                        Image(systemName: device.isOn ? "pause.circle.fill" : "play.circle.fill")
                        Text(device.isOn ? "Pause" : "Start")
                            .fontWeight(.semibold)
                    }
                    .font(AppTypography.subheadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(device.isOn ? LinearGradient.heatingGradient : LinearGradient.autarkieGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(device.isOn ? "Saugroboter pausieren" : "Saugroboter starten")

                // Akku-Anzeige
                HStack {
                    Image(systemName: "battery.100")
                        .font(AppTypography.caption2)
                    ProgressView(value: device.battery)
                        .tint(device.battery > 0.3 ? .green : .red)
                    Text("\(Int(device.battery * 100))%")
                        .font(AppTypography.caption2)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Akkustand \(Int(device.battery * 100)) Prozent")
            }

        // MARK: Haushaltsgeräte
        case .householdAppliances:
            VStack(spacing: AppSpacing.sm) {
                Toggle("Start", isOn: $device.isOn)
                    .tint(.orange)
                    .font(AppTypography.subheadline)
                
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(AppTypography.caption2)
                        .foregroundStyle(.orange)
                        .symbolEffect(.pulse, isActive: device.isOn)
                    Text("\(device.powerUsage) W")
                        .font(AppTypography.caption1)
                        .fontWeight(.medium)
                        .foregroundStyle(.orange)
                        .monospacedDigit()
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(device.name), \(device.isOn ? "in Betrieb" : "ausgeschaltet"), \(device.powerUsage) Watt")
        }
    }

    // MARK: - Farbverläufe
    /// Liefert den passenden Farbverlauf je nach Gerätekategorie und Zustand.
    private var deviceGradient: LinearGradient {
        switch device.type {
        case .light:
            return device.isOn ? LinearGradient.stromGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .thermostat:
            return device.isOn ? LinearGradient.heatingGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .lock:
            return device.isLocked ? LinearGradient.coralGradient : LinearGradient.autarkieGradient
        case .camera, .speaker, .gameConsole, .entertainment:
            return device.isOn ? LinearGradient.primaryGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .plantSensor:
            return LinearGradient.autarkieGradient
        case .waterValve:
            return device.waterFlow ? LinearGradient.waterGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .roboVacuum:
            return device.isOn ? LinearGradient.heatingGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .householdAppliances:
            return device.isOn ? LinearGradient.heatingGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        }
    }

    // MARK: - Schattenfarbe
    /// Definiert die Schattenfarbe der Karte, abgestimmt auf den Gerätezustand.
    private var shadowColor: Color {
        switch device.type {
        case .light:
            return device.isOn ? .yellow : .clear
        case .thermostat:
            return device.isOn ? .orange : .clear
        case .lock:
            return device.isLocked ? .red : .green
        case .camera, .speaker, .gameConsole, .entertainment:
            return device.isOn ? Color.appTeal : .clear
        case .plantSensor:
            return .green
        case .waterValve:
            return device.waterFlow ? .blue : .clear
        case .roboVacuum:
            return device.isOn ? .orange : .clear
        case .householdAppliances:
            return device.isOn ? .orange : .clear
        }
    }
}

import SwiftUI

struct SmartDeviceView: View {
    @Binding var device: SmartDevice

    var body: some View {
        VStack(spacing: 10) {
            iconHeader
            deviceInfo
            control
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 230)
        .background(cardBackground)
        .overlay(cardBorder)
        .shadow(color: shadowColor, radius: 8, y: 4)
    }
    
    // MARK: - Icon Header
    private var iconHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(deviceGradient)
                    .frame(width: 50, height: 50)
                    .blur(radius: 12)
                    .opacity(device.isOn ? 0.5 : 0.2)
                
                Image(systemName: device.type.iconName)
                    .font(.system(size: 28))
                    .foregroundStyle(deviceGradient)
            }
        }
    }
    
    // MARK: - Device Info
    private var deviceInfo: some View {
        VStack(spacing: 4) {
            Text(device.name)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(Color.primary)
                .lineLimit(1)
            
            HStack(spacing: 4) {
                Text(device.room)
                Text("•")
                Text(device.type.rawValue)
            }
            .font(.caption)
            .foregroundStyle(Color.secondary)
        }
    }

    // MARK: - Background & Border
    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .fill(deviceGradient.opacity(0.08))
            )
    }
    
    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(deviceGradient.opacity(0.3), lineWidth: 1)
    }

    // MARK: - Controls
    @ViewBuilder
    private var control: some View {
        switch device.type {
        case .light, .camera, .speaker, .gameConsole:
            VStack(spacing: 8) {
                Toggle("", isOn: $device.isOn)
                    .labelsHidden()
                    .tint(Color.appTeal)
                
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.caption2)
                        .foregroundStyle(LinearGradient.heatingGradient)
                    Text("\(device.powerUsage) W")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .monospacedDigit()
                }
            }

        case .thermostat:
            VStack(spacing: 8) {
                Toggle("", isOn: $device.isOn)
                    .labelsHidden()
                    .tint(Color.appTeal)
                
                Slider(value: $device.temperature, in: 15...30, step: 1)
                    .tint(device.temperature > 23 ? .orange : .blue)
                
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.caption2)
                        .foregroundStyle(LinearGradient.heatingGradient)
                    Text(device.isOn ? "\(device.powerUsage) W" : "0 W")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(LinearGradient.heatingGradient)
                        .monospacedDigit()
                }
            }

        case .lock:
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    device.isLocked.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: device.isLocked ? "lock.fill" : "lock.open.fill")
                    Text(device.isLocked ? "Verriegelt" : "Öffnen")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(device.isLocked ? LinearGradient.coralGradient : LinearGradient.autarkieGradient)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

        case .plantSensor:
            VStack(spacing: 6) {
                HStack {
                    Image(systemName: "drop.fill")
                        .font(.caption2)
                        .foregroundStyle(LinearGradient.waterGradient)
                    ProgressView(value: device.moisture)
                        .tint(device.moisture > 0.7 ? .green : device.moisture > 0.4 ? .orange : .red)
                    Text("\(Int(device.moisture * 100))%")
                        .font(.caption2)
                        .monospacedDigit()
                }
                
                HStack {
                    Image(systemName: "sun.max.fill")
                        .font(.caption2)
                        .foregroundStyle(LinearGradient.solarGradient)
                    ProgressView(value: device.lightLevel)
                        .tint(.yellow)
                    Text("\(Int(device.lightLevel * 100))%")
                        .font(.caption2)
                        .monospacedDigit()
                }
            }

        case .waterValve:
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    device.waterFlow.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: device.waterFlow ? "drop.fill" : "drop")
                    Text(device.waterFlow ? "Läuft" : "Starten")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(device.waterFlow ? LinearGradient.waterGradient : LinearGradient(colors: [Color(.systemGray4)], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)

        case .roboVacuum:
            VStack(spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        device.isOn.toggle()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: device.isOn ? "pause.circle.fill" : "play.circle.fill")
                        Text(device.isOn ? "Pause" : "Start")
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(device.isOn ? LinearGradient.heatingGradient : LinearGradient.autarkieGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                HStack {
                    Image(systemName: "battery.100")
                        .font(.caption2)
                    ProgressView(value: device.battery)
                        .tint(device.battery > 0.3 ? .green : .red)
                    Text("\(Int(device.battery * 100))%")
                        .font(.caption2)
                        .monospacedDigit()
                }
            }
        }
    }

    // MARK: - Device Gradient
    private var deviceGradient: LinearGradient {
        switch device.type {
        case .light:
            return device.isOn ? LinearGradient.stromGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .thermostat:
            return device.isOn ? LinearGradient.heatingGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .lock:
            return device.isLocked ? LinearGradient.coralGradient : LinearGradient.autarkieGradient
        case .camera, .speaker, .gameConsole:
            return device.isOn ? LinearGradient.primaryGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .plantSensor:
            return LinearGradient.autarkieGradient
        case .waterValve:
            return device.waterFlow ? LinearGradient.waterGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        case .roboVacuum:
            return device.isOn ? LinearGradient.heatingGradient : LinearGradient(colors: [.gray], startPoint: .leading, endPoint: .trailing)
        }
    }

    private var shadowColor: Color {
        switch device.type {
        case .light:
            return device.isOn ? .yellow.opacity(0.15) : .gray.opacity(0.08)
        case .thermostat:
            return device.isOn ? .orange.opacity(0.15) : .gray.opacity(0.08)
        case .lock:
            return device.isLocked ? .red.opacity(0.15) : .green.opacity(0.15)
        case .camera, .speaker, .gameConsole:
            return device.isOn ? Color.appTeal.opacity(0.15) : .gray.opacity(0.08)
        case .plantSensor:
            return .green.opacity(0.15)
        case .waterValve:
            return device.waterFlow ? .blue.opacity(0.15) : .gray.opacity(0.08)
        case .roboVacuum:
            return device.isOn ? .orange.opacity(0.15) : .gray.opacity(0.08)
        }
    }
}

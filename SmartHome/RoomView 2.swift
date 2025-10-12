import SwiftUI

struct RoomView: View {
    @Binding var isShowing: Bool
    @Binding var selectedRoom: String
    var devices: [SmartDevice]
    
    var body: some View {
        VStack(spacing: 0) {
            header
            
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
    
    private var header: some View {
        VStack(spacing: 0) {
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
            if selectedRoom != "Wohnzimmer" || !selectedRoom.isEmpty {
                roomTemperatureGauge
                    .padding(.horizontal)
                    .padding(.bottom, 12)
            }
        }
        .background(Color(.systemBackground))
    }
        // MARK: - Raumtemperatur Gauge
        private var roomTemperatureGauge: some View {
            let roomDevices = devices.filter { $0.room == selectedRoom }
            let thermostats = roomDevices.filter { $0.type == .thermostat }
            let avgTemp = thermostats.isEmpty ? 20.0 : thermostats.map { $0.temperature }.reduce(0, +) / Double(thermostats.count)
            
            return VStack(spacing: 8) {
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
                
                Gauge(value: avgTemp, in: 15...30) {
                    Text("\(Int(avgTemp))°C")
                        .font(.caption2)
                        .fontWeight(.semibold)
                } currentValueLabel: {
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
    
    private func roomButton(icon: String, title: String, filter: String) -> some View {
        let roomDevices = devices.filter { $0.room == filter }
        let activeCount = roomDevices.filter { device in
            device.isOn || (device.type == .lock && !device.isLocked)
        }.count
        
        return Button {
            withAnimation(.easeInOut(duration: 0.3)) {
                selectedRoom = filter
                isShowing = false
            }
        } label: {
            VStack(spacing: 0) {
                // 3D Room Model
                ZStack {
                    room3DModel(for: filter)
                        .frame(height: 80)
                        .frame(maxWidth: .infinity)
                    
                    // Active Count Badge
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
                
                // Room Info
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
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedRoom == filter ? Color.blue : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.05), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(roomDevices.count) Geräte, \(activeCount) aktiv")
    }
    
    // MARK: - 3D Room Models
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
    
    // MARK: - Wohnzimmer
    private func wohnzimmer3D(devices: [SmartDevice]) -> some View {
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
            
            // Linke Wand
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color(.systemGray4))
            
            // Rückwand
            Path { path in
                path.move(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 30, y: 70))
                path.closeSubpath()
            }
            .fill(Color(.systemGray3))
            
            // Sofa
            Path { path in
                path.move(to: CGPoint(x: 60, y: 55))
                path.addLine(to: CGPoint(x: 100, y: 55))
                path.addLine(to: CGPoint(x: 105, y: 60))
                path.addLine(to: CGPoint(x: 55, y: 60))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.7))
            
            // Teppich
            Path { path in
                path.move(to: CGPoint(x: 50, y: 65))
                path.addLine(to: CGPoint(x: 110, y: 65))
                path.addLine(to: CGPoint(x: 115, y: 73))
                path.addLine(to: CGPoint(x: 45, y: 73))
                path.closeSubpath()
            }
            .fill(Color.red.opacity(0.5))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 45),
                .lock: CGPoint(x: 120, y: 50)
            ])
        }
    }
    
    // MARK: - Schlafzimmer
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
            
            // Bett
            Path { path in
                path.move(to: CGPoint(x: 50, y: 45))
                path.addLine(to: CGPoint(x: 110, y: 45))
                path.addLine(to: CGPoint(x: 115, y: 55))
                path.addLine(to: CGPoint(x: 45, y: 55))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.3))
            
            // Kissen
            Path { path in
                path.move(to: CGPoint(x: 55, y: 40))
                path.addLine(to: CGPoint(x: 75, y: 40))
                path.addLine(to: CGPoint(x: 77, y: 45))
                path.addLine(to: CGPoint(x: 53, y: 45))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.8))
            
            Path { path in
                path.move(to: CGPoint(x: 85, y: 40))
                path.addLine(to: CGPoint(x: 105, y: 40))
                path.addLine(to: CGPoint(x: 107, y: 45))
                path.addLine(to: CGPoint(x: 83, y: 45))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.8))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 45),
                .roboVacuum: CGPoint(x: 100, y: 65)
            ])
        }
    }
    
    // MARK: - Küche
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
            
            // Küchenzeile
            Path { path in
                path.move(to: CGPoint(x: 35, y: 40))
                path.addLine(to: CGPoint(x: 120, y: 40))
                path.addLine(to: CGPoint(x: 125, y: 50))
                path.addLine(to: CGPoint(x: 30, y: 50))
                path.closeSubpath()
            }
            .fill(Color.gray.opacity(0.6))
            
            // Arbeitsplatte
            Path { path in
                path.move(to: CGPoint(x: 35, y: 38))
                path.addLine(to: CGPoint(x: 120, y: 38))
                path.addLine(to: CGPoint(x: 125, y: 42))
                path.addLine(to: CGPoint(x: 30, y: 42))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.9))
            
            // Kühlschrank
            Path { path in
                path.move(to: CGPoint(x: 105, y: 30))
                path.addLine(to: CGPoint(x: 120, y: 30))
                path.addLine(to: CGPoint(x: 125, y: 50))
                path.addLine(to: CGPoint(x: 100, y: 50))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 35),
                .speaker: CGPoint(x: 60, y: 32)
            ])
        }
    }
    
    // MARK: - Kinderzimmer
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
            
            // Spielteppich
            Path { path in
                path.move(to: CGPoint(x: 50, y: 60))
                path.addLine(to: CGPoint(x: 110, y: 60))
                path.addLine(to: CGPoint(x: 115, y: 70))
                path.addLine(to: CGPoint(x: 45, y: 70))
                path.closeSubpath()
            }
            .fill(Color.green.opacity(0.4))
            
            // Schreibtisch
            Path { path in
                path.move(to: CGPoint(x: 35, y: 45))
                path.addLine(to: CGPoint(x: 70, y: 45))
                path.addLine(to: CGPoint(x: 73, y: 52))
                path.addLine(to: CGPoint(x: 32, y: 52))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.6))
            
            // Spielzeugkiste
            Path { path in
                path.move(to: CGPoint(x: 90, y: 50))
                path.addLine(to: CGPoint(x: 110, y: 50))
                path.addLine(to: CGPoint(x: 113, y: 58))
                path.addLine(to: CGPoint(x: 87, y: 58))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.5))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 40),
                .gameConsole: CGPoint(x: 100, y: 45)
            ])
        }
    }
    
    // MARK: - Bad
    private func bad3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Boden (Fliesen)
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
            
            // Badewanne
            Path { path in
                path.move(to: CGPoint(x: 35, y: 50))
                path.addLine(to: CGPoint(x: 80, y: 50))
                path.addLine(to: CGPoint(x: 83, y: 60))
                path.addLine(to: CGPoint(x: 32, y: 60))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            // Waschbecken
            Path { path in
                path.move(to: CGPoint(x: 95, y: 45))
                path.addLine(to: CGPoint(x: 115, y: 45))
                path.addLine(to: CGPoint(x: 118, y: 50))
                path.addLine(to: CGPoint(x: 92, y: 50))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 40),
                .speaker: CGPoint(x: 110, y: 25)
            ])
        }
    }
    
    // MARK: - Flur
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
            
            // Haustür
            Path { path in
                path.move(to: CGPoint(x: 110, y: 30))
                path.addLine(to: CGPoint(x: 130, y: 30))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 120, y: 70))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.8))
            
            // Türgriff
            Circle()
                .fill(Color.yellow.opacity(0.8))
                .frame(width: 3, height: 3)
                .position(x: 125, y: 50)
            
            // Garderobe
            Path { path in
                path.move(to: CGPoint(x: 35, y: 35))
                path.addLine(to: CGPoint(x: 70, y: 35))
                path.addLine(to: CGPoint(x: 72, y: 55))
                path.addLine(to: CGPoint(x: 33, y: 55))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.5))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .lock: CGPoint(x: 125, y: 40),
                .camera: CGPoint(x: 135, y: 25)
            ])
        }
    }
    
    // MARK: - HWR (Hauswirtschaftsraum)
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
            
            // Waschmaschine
            Path { path in
                path.move(to: CGPoint(x: 40, y: 40))
                path.addLine(to: CGPoint(x: 65, y: 40))
                path.addLine(to: CGPoint(x: 67, y: 55))
                path.addLine(to: CGPoint(x: 38, y: 55))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            Circle()
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 12, height: 12)
                .position(x: 52, y: 45)
            
            // Trockner
            Path { path in
                path.move(to: CGPoint(x: 75, y: 40))
                path.addLine(to: CGPoint(x: 100, y: 40))
                path.addLine(to: CGPoint(x: 102, y: 55))
                path.addLine(to: CGPoint(x: 73, y: 55))
                path.closeSubpath()
            }
            .fill(Color.white.opacity(0.95))
            
            Circle()
                .stroke(Color.gray, lineWidth: 1)
                .frame(width: 12, height: 12)
                .position(x: 87, y: 45)
            
            // Regal
            Path { path in
                path.move(to: CGPoint(x: 110, y: 35))
                path.addLine(to: CGPoint(x: 125, y: 35))
                path.addLine(to: CGPoint(x: 127, y: 60))
                path.addLine(to: CGPoint(x: 108, y: 60))
                path.closeSubpath()
            }
            .fill(Color.brown.opacity(0.6))
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 80, y: 15),
                .thermostat: CGPoint(x: 25, y: 40),
                .speaker: CGPoint(x: 52, y: 38)
            ])
        }
    }
    
    // MARK: - Garten
    private func garten3D(devices: [SmartDevice]) -> some View {
        ZStack {
            // Gras
            Path { path in
                path.move(to: CGPoint(x: 30, y: 70))
                path.addLine(to: CGPoint(x: 130, y: 70))
                path.addLine(to: CGPoint(x: 140, y: 80))
                path.addLine(to: CGPoint(x: 20, y: 80))
                path.closeSubpath()
            }
            .fill(Color.green.opacity(0.4))
            
            // Himmel/Hintergrund
            Path { path in
                path.move(to: CGPoint(x: 20, y: 30))
                path.addLine(to: CGPoint(x: 30, y: 20))
                path.addLine(to: CGPoint(x: 140, y: 20))
                path.addLine(to: CGPoint(x: 130, y: 30))
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.2))
            
            // Zaun
            ForEach(0..<5) { i in
                Path { path in
                    let x = 40 + Double(i * 20)
                    path.move(to: CGPoint(x: x, y: 40))
                    path.addLine(to: CGPoint(x: x, y: 60))
                }
                .stroke(Color.brown.opacity(0.7), lineWidth: 2)
            }
            
            // Pflanzen
            Circle()
                .fill(Color.green.opacity(0.7))
                .frame(width: 15, height: 15)
                .position(x: 50, y: 55)
            
            Circle()
                .fill(Color.green.opacity(0.7))
                .frame(width: 12, height: 12)
                .position(x: 90, y: 58)
            
            Circle()
                .fill(Color.red.opacity(0.6))
                .frame(width: 8, height: 8)
                .position(x: 110, y: 60)
            
            deviceIcons(devices: devices, positions: [
                .light: CGPoint(x: 30, y: 35),
                .plantSensor: CGPoint(x: 90, y: 52),
                .waterValve: CGPoint(x: 110, y: 54),
                .camera: CGPoint(x: 130, y: 30)
            ])
        }
    }
    
    // MARK: - Device Icons Helper
    @ViewBuilder
    private func deviceIcons(devices: [SmartDevice], positions: [DeviceType: CGPoint]) -> some View {
        ForEach(devices) { device in
            if let position = positions[device.type] {
                deviceIcon(for: device)
                    .position(position)
            }
        }
    }
    
    @ViewBuilder
    private func deviceIcon(for device: SmartDevice) -> some View {
        let isActive = device.isOn || (device.type == .lock && !device.isLocked) ||
                      (device.type == .waterValve && device.waterFlow)
        
        ZStack {
            // Glow effect für aktive Geräte
            if isActive {
                Circle()
                    .fill(iconColor(for: device).opacity(0.3))
                    .frame(width: 16, height: 16)
                    .blur(radius: 3)
            }
            
            Image(systemName: device.type.iconName)
                .font(.system(size: 10))
                .foregroundStyle(isActive ? iconColor(for: device) : Color(.systemGray3))
                .symbolRenderingMode(.hierarchical)
                .symbolEffect(.pulse, isActive: isActive)
                        .symbolEffect(.variableColor, isActive: isActive && (device.type == .light || device.type == .waterValve))        }
    }
    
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
            case . entertainment:
                return .purple
        }
    }
}

// Preview Helper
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

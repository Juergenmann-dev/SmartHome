import SwiftUI
import Combine

struct SmartHomeView: View {
    @EnvironmentObject var stats: StatisticManager
    @Binding var sharedDevices: [SmartDevice]

    @State private var inputText = ""
    @State private var selectedType: DeviceType = .light
    @State private var selectedRoom = "Wohnzimmer"
    @State private var showGrid = true
    @State private var showRooms = false
    
    @State private var powerUsage: Int = 0
    @State private var waterUsage: Double = 0.0
    
    let rooms = ["Wohnzimmer", "Schlafzimmer", "Küche", "Kinderzimmer", "Bad", "Flur", "HWR", "Garten"]
    
    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Gradient Background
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
                    VStack(spacing: 20) {
                        consumptionHeader
                        roomSelector
                        addSection
                        layoutSwitch
                        deviceList
                        roomToggle
                    }
                    .padding(.bottom)
                }
            }
            .navigationTitle("Smart Home")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if sharedDevices.isEmpty {
                    initializeDevices()
                }
            }
            .onReceive(timer) { _ in
                updateValues()
            }
            .onChange(of: sharedDevices.map { "\($0.id)-\($0.isOn)-\($0.waterFlow)" }.joined()) { _ in
                updateImmediately()
            }
            .onChange(of: sharedDevices.first(where: { $0.name == "Haustür" })?.isLocked) { oldValue, newValue in
                if newValue == false {
                    heizungenAufKomforttemperatur()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Verbrauchsanzeige (Modern)
    private var consumptionHeader: some View {
        let verbrauch = Double(powerUsage)
        let solarVerfuegbar = stats.solarPower
        let speicherVerfuegbar = stats.currentAutarkieLevel * 1000
        
        let ausSolar = min(solarVerfuegbar, verbrauch)
        let nachSolar = max(0, verbrauch - ausSolar)
        let ausSpeicher = min(speicherVerfuegbar, nachSolar)
        let gekauft = max(0, verbrauch - ausSolar - ausSpeicher)
        
        return VStack(spacing: 12) {
            HStack(spacing: 12) {
                energyMiniCard(
                    icon: "sun.max.fill",
                    title: "Solar",
                    value: String(format: "%.1f kW", ausSolar / 1000),
                    gradient: LinearGradient.solarGradient
                )
                
                energyMiniCard(
                    icon: "bolt.fill",
                    title: gekauft > 0 ? "Gekauft" : "Autark",
                    value: String(format: "%.1f kW", gekauft / 1000),
                    gradient: gekauft > 0 ? LinearGradient.coralGradient : LinearGradient.autarkieGradient
                )
            }
            
            HStack(spacing: 12) {
                energyMiniCard(
                    icon: "bolt.batteryblock.fill",
                    title: "Speicher",
                    value: String(format: "%.1f kWh", stats.currentAutarkieLevel),
                    gradient: LinearGradient.primaryGradient
                )
                
                energyMiniCard(
                    icon: "drop.fill",
                    title: "Wasser",
                    value: String(format: "%.0f %%", waterUsage),
                    gradient: LinearGradient.waterGradient
                )
            }
        }
        .padding(.horizontal)
    }
    
    private func energyMiniCard(icon: String, title: String, value: String, gradient: LinearGradient) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(gradient)
                    .frame(width: 40, height: 40)
                    .blur(radius: 10)
                    .opacity(0.4)
                
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(gradient)
                    .symbolRenderingMode(.hierarchical)
            }
            
            Text(title)
                .font(.caption2)
                .foregroundStyle(Color.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(gradient)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(gradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(gradient.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Raumwahl (Modern)
    private var roomSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(rooms, id: \.self) { room in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedRoom = room
                        }
                    } label: {
                        Text(room)
                            .font(.subheadline)
                            .fontWeight(selectedRoom == room ? .semibold : .regular)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(
                                Capsule()
                                    .fill(selectedRoom == room ? LinearGradient.primaryGradient : LinearGradient(colors: [Color(.secondarySystemBackground)], startPoint: .leading, endPoint: .trailing))
                            )
                            .foregroundColor(selectedRoom == room ? .white : .primary)
                            .shadow(color: selectedRoom == room ? Color.appTeal.opacity(0.3) : .clear, radius: 8, y: 4)
                    }
                    .accessibilityLabel("\(room) auswählen")
                    .accessibilityAddTraits(selectedRoom == room ? [.isSelected] : [])
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Gerät hinzufügen (Modern)
    private var addSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.primaryGradient)
                        .frame(width: 40, height: 40)
                        .shadow(color: Color.appTeal.opacity(0.3), radius: 8)
                    
                    Image(systemName: selectedType.iconName)
                        .foregroundStyle(.white)
                        .font(.system(size: 20))
                }
                
                TextField("Neues Gerät", text: $inputText)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.tertiarySystemBackground))
                    )
                    .submitLabel(.done)
                    .onSubmit {
                        if !inputText.isEmpty {
                            addDevice()
                        }
                    }
                
                Button(action: addDevice) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(LinearGradient.primaryGradient.opacity(inputText.isEmpty ? 0.3 : 1.0))
                        .symbolRenderingMode(.hierarchical)
                }
                .disabled(inputText.isEmpty)
                .accessibilityLabel("Gerät hinzufügen")
            }
            
            Picker("Gerätetyp", selection: $selectedType) {
                ForEach(DeviceType.allCases) { type in
                    Label(type.rawValue, systemImage: type.iconName)
                        .tag(type)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .tint(Color.appTeal)
            .accessibilityLabel("Gerätetyp auswählen")
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient.primaryGradient.opacity(0.05))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient.primaryGradient.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    private func addDevice() {
        let newDevice = SmartDevice(name: inputText, type: selectedType, room: selectedRoom)
        withAnimation(.easeInOut(duration: 0.3)) {
            sharedDevices.append(newDevice)
            inputText = ""
        }
    }
    
    // MARK: - Layout-Umschalter (Modern) - BEHOBEN
    private var layoutSwitch: some View {
        HStack {
            HStack(spacing: 12) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showGrid = false
                    }
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.title3)
                        .foregroundStyle(showGrid ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(LinearGradient.primaryGradient))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(showGrid ? Color.clear : Color.appTeal.opacity(0.15))
                        )
                }
                .accessibilityLabel("Listenansicht")
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showGrid = true
                    }
                } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.title3)
                        .foregroundStyle(showGrid ? AnyShapeStyle(LinearGradient.primaryGradient) : AnyShapeStyle(Color.secondary))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(showGrid ? Color.appTeal.opacity(0.15) : Color.clear)
                        )
                }
                .accessibilityLabel("Rasteransicht")
            }
            
            Spacer()
            
            Text(showGrid ? "Raster" : "Liste")
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Geräteliste
    @ViewBuilder
    private var deviceList: some View {
        let filteredDevices = sharedDevices.enumerated().filter { $0.element.room == selectedRoom }
        
        if filteredDevices.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "antenna.radiowaves.left.and.right.slash")
                    .font(.system(size: 48))
                    .foregroundStyle(LinearGradient.primaryGradient.opacity(0.5))
                Text("Keine Geräte")
                    .font(.headline)
                Text("Fügen Sie ein Gerät für \(selectedRoom) hinzu")
                    .font(.subheadline)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .frame(maxWidth: .infinity)
        } else if showGrid {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(filteredDevices, id: \.element.id) { index, _ in
                    SmartDeviceView(device: $sharedDevices[index])
                        .contextMenu {
                            Button(role: .destructive) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    if index < sharedDevices.count {
                                        sharedDevices.remove(at: index)
                                    }
                                }
                            } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(.horizontal)
        } else {
            VStack(spacing: 12) {
                ForEach(filteredDevices, id: \.element.id) { index, _ in
                    SmartDeviceView(device: $sharedDevices[index])
                        .contextMenu {
                            Button(role: .destructive) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    if index < sharedDevices.count {
                                        sharedDevices.remove(at: index)
                                    }
                                }
                            } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    if index < sharedDevices.count {
                                        sharedDevices.remove(at: index)
                                    }
                                }
                            } label: {
                                Label("Löschen", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Hausübersicht
    private var roomToggle: some View {
        VStack(spacing: 12) {
            Toggle("Hausübersicht anzeigen", isOn: $showRooms)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(LinearGradient.primaryGradient.opacity(0.05))
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(LinearGradient.primaryGradient.opacity(0.2), lineWidth: 1)
                )
                .tint(Color.appTeal)
                .padding(.horizontal)
            
            if showRooms {
                RoomView(isShowing: $showRooms, selectedRoom: $selectedRoom, devices: sharedDevices)
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    // MARK: - Update-Logik
    private func updateValues() {
        var newPowerUsage = 0
        
        for i in sharedDevices.indices {
            switch sharedDevices[i].type {
            case .light, .camera, .speaker, .gameConsole:
                if sharedDevices[i].isOn {
                    newPowerUsage += sharedDevices[i].powerUsage
                }
                
            case .thermostat:
                if sharedDevices[i].isOn {
                    newPowerUsage += sharedDevices[i].powerUsage
                }
                
            case .roboVacuum:
                if sharedDevices[i].isOn {
                    sharedDevices[i].battery = max(0.0, sharedDevices[i].battery - sharedDevices[i].batteryDrainRate)
                    sharedDevices[i].powerUsage = 0
                    
                    if sharedDevices[i].battery <= 0.05 {
                        sharedDevices[i].isOn = false
                        sharedDevices[i].powerUsage = sharedDevices[i].chargingPowerUsage
                        newPowerUsage += sharedDevices[i].chargingPowerUsage
                    }
                } else if sharedDevices[i].battery < 1.0 {
                    sharedDevices[i].battery = min(1.0, sharedDevices[i].battery + sharedDevices[i].batteryChargeRate)
                    sharedDevices[i].powerUsage = sharedDevices[i].chargingPowerUsage
                    newPowerUsage += sharedDevices[i].chargingPowerUsage
                } else {
                    sharedDevices[i].battery = 1.0
                    sharedDevices[i].powerUsage = 0
                }
                
            case .waterValve:
                if sharedDevices[i].waterFlow {
                    newPowerUsage += 30
                }
            default:
                break
            }
        }
        
        powerUsage = newPowerUsage
        
        if sharedDevices.contains(where: { $0.type == .waterValve && $0.waterFlow }) {
            waterUsage = 100
        } else {
            waterUsage = 0
        }
        
        // Bewässerungslogik - Gruppiere Pflanzen nach Räumen
        let roomsWithPlants = Set(sharedDevices.filter { $0.type == .plantSensor }.map { $0.room })
        
        for room in roomsWithPlants {
            let plantsInRoom = sharedDevices.indices.filter {
                sharedDevices[$0].type == .plantSensor && sharedDevices[$0].room == room
            }
            
            let hasActiveWater = sharedDevices.contains(where: {
                $0.type == .waterValve && $0.waterFlow && $0.room == room
            })
            
            for plantIndex in plantsInRoom {
                if hasActiveWater {
                    sharedDevices[plantIndex].moisture = min(1.0, sharedDevices[plantIndex].moisture + 0.1)
                } else {
                    sharedDevices[plantIndex].moisture = max(0.0, sharedDevices[plantIndex].moisture - 0.01)
                }
            }
            
            if let valveIndex = sharedDevices.firstIndex(where: {
                $0.type == .waterValve && $0.room == room
            }) {
                let allPlantsFull = plantsInRoom.allSatisfy { sharedDevices[$0].moisture >= 1.0 }
                let anyPlantDry = plantsInRoom.contains { sharedDevices[$0].moisture <= 0.35 }
                
                if allPlantsFull {
                    sharedDevices[valveIndex].waterFlow = false
                } else if anyPlantDry {
                    sharedDevices[valveIndex].waterFlow = true
                }
            }
        }
        
        stats.powerUsage = Double(newPowerUsage)
        stats.waterUsage = waterUsage
        
        var heatingUsage = 0.0
        for device in sharedDevices where device.type == .thermostat && device.isOn {
            let delta = max(0, 22.0 - device.temperature)
            heatingUsage += (delta > 0 ? 0.5 + delta * 0.1 : 0.05)
        }
        stats.heatingUsage = heatingUsage
    }
    
    private func updateImmediately() {
        var newPowerUsage = 0
        
        for device in sharedDevices {
            switch device.type {
            case .light, .camera, .speaker, .gameConsole, .thermostat:
                if device.isOn {
                    newPowerUsage += device.powerUsage
                }
            case .waterValve:
                if device.waterFlow {
                    newPowerUsage += 30
                }
            case .roboVacuum:
                if !device.isOn && device.battery < 1.0 {
                    newPowerUsage += device.chargingPowerUsage
                }
            default:
                break
            }
        }
        
        powerUsage = newPowerUsage
        stats.powerUsage = Double(newPowerUsage)
    }
    
    private func initializeDevices() {
        sharedDevices = [
            SmartDevice(name: "Deckenlampe", type: .light, room: "Wohnzimmer", isOn: true, powerUsage: 60),
            SmartDevice(name: "Leselampe", type: .light, room: "Wohnzimmer", isOn: false, powerUsage: 15),
            SmartDevice(name: "Smart TV", type: .speaker, room: "Wohnzimmer", isOn: false, powerUsage: 120),
            SmartDevice(name: "Soundbar", type: .speaker, room: "Wohnzimmer", isOn: false, powerUsage: 40),
            SmartDevice(name: "Heizung", type: .thermostat, room: "Wohnzimmer", isOn: false, temperature: 22, powerUsage: 120),
            SmartDevice(name: "Terrassentür", type: .lock, room: "Wohnzimmer"),
            SmartDevice(name: "Deckenlampe", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 40),
            SmartDevice(name: "Nachttischlampe L", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
            SmartDevice(name: "Nachttischlampe R", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
            SmartDevice(name: "Heizung", type: .thermostat, room: "Schlafzimmer", isOn: false, temperature: 20, powerUsage: 100),
            SmartDevice(name: "RoboVac", type: .roboVacuum, room: "Schlafzimmer", battery: 0.85, powerUsage: 60),
            SmartDevice(name: "Küchenlampe", type: .light, room: "Küche", isOn: false, powerUsage: 45),
            SmartDevice(name: "Arbeitsplatte LED", type: .light, room: "Küche", isOn: false, powerUsage: 25),
            SmartDevice(name: "Kühlschrank", type: .speaker, room: "Küche", isOn: true, powerUsage: 150),
            SmartDevice(name: "Kaffeemaschine", type: .speaker, room: "Küche", isOn: false, powerUsage: 1000),
            SmartDevice(name: "Heizung", type: .thermostat, room: "Küche", isOn: false, temperature: 21, powerUsage: 80),
            SmartDevice(name: "Deckenlampe", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 35),
            SmartDevice(name: "Schreibtischlampe", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 18),
            SmartDevice(name: "Nachtlicht", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 5),
            SmartDevice(name: "PlayBox", type: .gameConsole, room: "Kinderzimmer", isOn: false, powerUsage: 150),
            SmartDevice(name: "Heizung", type: .thermostat, room: "Kinderzimmer", isOn: false, temperature: 21, powerUsage: 90),
            SmartDevice(name: "Spiegellampe", type: .light, room: "Bad", isOn: false, powerUsage: 30),
            SmartDevice(name: "Deckenlampe", type: .light, room: "Bad", isOn: false, powerUsage: 25),
            SmartDevice(name: "Heizung", type: .thermostat, room: "Bad", isOn: false, temperature: 23, powerUsage: 110),
            SmartDevice(name: "Lüftung", type: .speaker, room: "Bad", isOn: false, powerUsage: 35),
            SmartDevice(name: "Deckenlampe", type: .light, room: "Flur", isOn: false, powerUsage: 40),
            SmartDevice(name: "Garderobe LED", type: .light, room: "Flur", isOn: false, powerUsage: 15),
            SmartDevice(name: "Haustür", type: .lock, room: "Flur"),
            SmartDevice(name: "Türkamera", type: .camera, room: "Flur", isOn: true, powerUsage: 8),
            SmartDevice(name: "Deckenlampe", type: .light, room: "HWR", isOn: false, powerUsage: 20),
            SmartDevice(name: "Waschmaschine", type: .speaker, room: "HWR", isOn: false, powerUsage: 2000),
            SmartDevice(name: "Trockner", type: .speaker, room: "HWR", isOn: false, powerUsage: 2500),
            SmartDevice(name: "Gefrierschrank", type: .speaker, room: "HWR", isOn: true, powerUsage: 100),
            SmartDevice(name: "Heizung", type: .thermostat, room: "HWR", isOn: false, temperature: 18, powerUsage: 70),
            SmartDevice(name: "Gartentür", type: .lock, room: "HWR"),
            SmartDevice(name: "Außenlampe", type: .light, room: "Garten", isOn: false, powerUsage: 15),
            SmartDevice(name: "Wegleuchte", type: .light, room: "Garten", isOn: false, powerUsage: 20),
            SmartDevice(name: "Bonsai", type: .plantSensor, room: "Garten", moisture: 0.7, lightLevel: 0.8),
            SmartDevice(name: "Tomaten", type: .plantSensor, room: "Garten", moisture: 0.6, lightLevel: 0.75),
            SmartDevice(name: "Gartenventil", type: .waterValve, room: "Garten"),
            SmartDevice(name: "Gartenkamera", type: .camera, room: "Garten", isOn: true, powerUsage: 12)
        ]
    }
    
    private func heizungenAufKomforttemperatur() {
        withAnimation {
            for i in sharedDevices.indices where sharedDevices[i].type == .thermostat {
                switch sharedDevices[i].room {
                case "Wohnzimmer", "Küche", "Kinderzimmer":
                    sharedDevices[i].temperature = 21
                case "Schlafzimmer":
                    sharedDevices[i].temperature = 19
                case "Bad":
                    sharedDevices[i].temperature = 23
                case "HWR", "Flur":
                    sharedDevices[i].temperature = 18
                default:
                    sharedDevices[i].temperature = 20
                }
                sharedDevices[i].isOn = true
            }
        }
    }
}

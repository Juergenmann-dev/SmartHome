//import SwiftUI
//import Combine
//
//struct SmartHomeView: View {
//    @EnvironmentObject var stats: StatisticManager
//    @Binding var sharedDevices: [SmartDevice]
//
//    @State private var inputText = ""
//    @State private var selectedType: DeviceType = .light
//    @State private var selectedRoom = "Wohnzimmer"
//    @State private var showGrid = true
//    @State private var showRooms = false
//    
//    @State private var powerUsage: Int = 0
//    @State private var waterUsage: Double = 0.0
//    
//    let rooms = ["Wohnzimmer", "Schlafzimmer", "Küche", "Kinderzimmer", "Bad", "Flur", "HWR", "Garten"]
//    
//    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                // Gradient Background
//                LinearGradient(
//                    colors: [
//                        Color(.systemBackground),
//                        Color.appTeal.opacity(0.03),
//                        Color.appPurple.opacity(0.03)
//                    ],
//                    startPoint: .topLeading,
//                    endPoint: .bottomTrailing
//                )
//                .ignoresSafeArea()
//                
//                ScrollView {
//                    VStack(spacing: AppSpacing.xl) {
//                        consumptionHeader
//                        roomSelector
//                        addSection
//                        layoutSwitch
//                        deviceList
//                        roomToggle
//                    }
//                    .padding(.bottom)
//                }
//            }
//            .navigationTitle("Smart Home")
//            .navigationBarTitleDisplayMode(.inline)
//            .onAppear {
//                if sharedDevices.isEmpty {
//                    initializeDevices()
//                }
//            }
//            .onReceive(timer) { _ in
//                updateValues()
//            }
//            .onChange(of: sharedDevices.map { "\($0.id)-\($0.isOn)-\($0.waterFlow)" }.joined()) {
//                updateImmediately()
//            }
//            .onChange(of: sharedDevices.first(where: { $0.name == "Haustür" })?.isLocked) { isLocked in
//                if isLocked == false {
//                    heizungenAufKomforttemperatur()
//                }
//            }
//        }
//        .navigationViewStyle(StackNavigationViewStyle())
//    }
//    
//    // MARK: - Verbrauchsanzeige (Modern)
//    private var consumptionHeader: some View {
//        let verbrauch = Double(powerUsage)
//        let solarVerfuegbar = stats.solarPower
//        let speicherVerfuegbar = stats.currentAutarkieLevel * 1000
//        
//        let ausSolar = min(solarVerfuegbar, verbrauch)
//        let nachSolar = max(0, verbrauch - ausSolar)
//        let ausSpeicher = min(speicherVerfuegbar, nachSolar)
//        let gekauft = max(0, verbrauch - ausSolar - ausSpeicher)
//        
//        return VStack(spacing: AppSpacing.md) {
//            HStack(spacing: AppSpacing.md) {
//                energyMiniCard(
//                    icon: "sun.max.fill",
//                    title: "Solar",
//                    value: String(format: "%.1f kW", ausSolar / 1000),
//                    gradient: LinearGradient.solarGradient
//                )
//                
//                energyMiniCard(
//                    icon: "bolt.fill",
//                    title: gekauft > 0 ? "Gekauft" : "Autark",
//                    value: String(format: "%.1f kW", gekauft / 1000),
//                    gradient: gekauft > 0 ? LinearGradient.coralGradient : LinearGradient.autarkieGradient
//                )
//            }
//            
//            HStack(spacing: AppSpacing.md) {
//                energyMiniCard(
//                    icon: "bolt.batteryblock.fill",
//                    title: "Speicher",
//                    value: String(format: "%.1f kWh", stats.currentAutarkieLevel),
//                    gradient: LinearGradient.primaryGradient
//                )
//                
//                energyMiniCard(
//                    icon: "drop.fill",
//                    title: "Wasser",
//                    value: String(format: "%.0f %%", waterUsage),
//                    gradient: LinearGradient.waterGradient
//                )
//            }
//        }
//        .padding(.horizontal)
//    }
//    
//    private func energyMiniCard(icon: String, title: String, value: String, gradient: LinearGradient) -> some View {
//        VStack(spacing: AppSpacing.sm) {
//            ZStack {
//                Circle()
//                    .fill(gradient)
//                    .frame(width: 40, height: 40)
//                    .blur(radius: 10)
//                    .opacity(0.4)
//                
//                Image(systemName: icon)
//                    .font(.title3)
//                    .foregroundStyle(gradient)
//                    .symbolRenderingMode(.hierarchical)
//                    .symbolEffect(.pulse, options: .repeating)
//            }
//            
//            Text(title)
//                .font(AppTypography.caption2)
//                .foregroundStyle(Color.secondary)
//            
//            Text(value)
//                .font(AppTypography.subheadline)
//                .fontWeight(.bold)
//                .foregroundStyle(gradient)
//                .monospacedDigit()
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, AppSpacing.md)
//        .appCard(gradient: gradient)
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("\(title): \(value)")
//    }
//    
//    // MARK: - Raumwahl (Modern)
//    private var roomSelector: some View {
//        ScrollView(.horizontal, showsIndicators: false) {
//            HStack(spacing: AppSpacing.md) {
//                ForEach(rooms, id: \.self) { room in
//                    Button {
//                        withAnimation(.easeInOut(duration: 0.2)) {
//                            selectedRoom = room
//                        }
//                    } label: {
//                        Text(room)
//                            .font(AppTypography.subheadline)
//                            .fontWeight(selectedRoom == room ? .semibold : .regular)
//                            .padding(.vertical, AppSpacing.sm)
//                            .padding(.horizontal, AppSpacing.lg)
//                            .background(
//                                Capsule()
//                                    .fill(selectedRoom == room ? LinearGradient.primaryGradient : LinearGradient(colors: [Color(.secondarySystemBackground)], startPoint: .leading, endPoint: .trailing))
//                            )
//                            .foregroundColor(selectedRoom == room ? .white : .primary)
//                            .shadow(color: selectedRoom == room ? Color.appTeal.opacity(0.3) : .clear, radius: 8, y: 4)
//                    }
//                    .accessibilityLabel("\(room) auswählen")
//                    .accessibilityAddTraits(selectedRoom == room ? [.isSelected] : [])
//                }
//            }
//            .padding(.horizontal)
//        }
//    }
//    
//    // MARK: - Gerät hinzufügen (Modern)
//    private var addSection: some View {
//        VStack(spacing: AppSpacing.md) {
//            HStack(spacing: AppSpacing.md) {
//                ZStack {
//                    Circle()
//                        .fill(LinearGradient.primaryGradient)
//                        .frame(width: 40, height: 40)
//                        .shadow(color: Color.appTeal.opacity(0.3), radius: 8)
//                    
//                    Image(systemName: selectedType.iconName)
//                        .foregroundStyle(.white)
//                        .font(.system(size: 20))
//                }
//                
//                TextField("Neues Gerät", text: $inputText)
//                    .textFieldStyle(.plain)
//                    .padding(AppSpacing.md)
//                    .background(
//                        RoundedRectangle(cornerRadius: 10)
//                            .fill(Color(.tertiarySystemBackground))
//                    )
//                    .submitLabel(.done)
//                    .onSubmit {
//                        if !inputText.isEmpty {
//                            addDevice()
//                        }
//                    }
//                    .accessibilityLabel("Gerätename eingeben")
//                
//                Button(action: addDevice) {
//                    Image(systemName: "plus.circle.fill")
//                        .font(.system(size: 32))
//                        .foregroundStyle(LinearGradient.primaryGradient.opacity(inputText.isEmpty ? 0.3 : 1.0))
//                        .symbolRenderingMode(.hierarchical)
//                }
//                .disabled(inputText.isEmpty)
//                .accessibilityLabel("Gerät hinzufügen")
//                .accessibilityHint(inputText.isEmpty ? "Geben Sie zuerst einen Namen ein" : "Fügt \(inputText) als \(selectedType.rawValue) im \(selectedRoom) hinzu")
//            }
//            
//            Picker("Gerätetyp", selection: $selectedType) {
//                ForEach(DeviceType.allCases) { type in
//                    Label(type.rawValue, systemImage: type.iconName)
//                        .tag(type)
//                }
//            }
//            .pickerStyle(MenuPickerStyle())
//            .tint(Color.appTeal)
//            .accessibilityLabel("Gerätetyp auswählen")
//        }
//        .padding()
//        .appCard(gradient: LinearGradient.primaryGradient)
//        .padding(.horizontal)
//    }
//    
//    private func addDevice() {
//        let newDevice = SmartDevice(name: inputText, type: selectedType, room: selectedRoom)
//        withAnimation(.easeInOut(duration: 0.3)) {
//            sharedDevices.append(newDevice)
//            inputText = ""
//        }
//    }
//    
//    // MARK: - Layout-Umschalter (Modern) - ✅ BEHOBEN
//    private var layoutSwitch: some View {
//        HStack {
//            HStack(spacing: AppSpacing.md) {
//                Button {
//                    withAnimation(.easeInOut(duration: 0.2)) {
//                        showGrid = false
//                    }
//                } label: {
//                    Image(systemName: "list.bullet")
//                        .font(.title3)
//                        .foregroundColor(showGrid ? .secondary : .teal)
//                        .frame(width: 44, height: 44)
//                        .background(
//                            Circle()
//                                .fill(showGrid ? Color.clear : Color.appTeal.opacity(0.15))
//                        )
//                }
//                .accessibilityLabel("Listenansicht")
//                .accessibilityAddTraits(showGrid ? [] : [.isSelected])
//                
//                Button {
//                    withAnimation(.easeInOut(duration: 0.2)) {
//                        showGrid = true
//                    }
//                } label: {
//                    Image(systemName: "square.grid.2x2")
//                        .font(.title3)
//                        .foregroundColor(showGrid ? .teal : .secondary)
//                        .frame(width: 44, height: 44)
//                        .background(
//                            Circle()
//                                .fill(showGrid ? Color.appTeal.opacity(0.15) : Color.clear)
//                        )
//                }
//                .accessibilityLabel("Rasteransicht")
//                .accessibilityAddTraits(showGrid ? [.isSelected] : [])
//            }
//            
//            Spacer()
//            
//            Text(showGrid ? "Raster" : "Liste")
//                .font(AppTypography.subheadline)
//                .foregroundStyle(Color.secondary)
//        }
//        .padding(.horizontal)
//    }
//    
//    // MARK: - Geräteliste - ✅ BEHOBEN: Index-Safety
//    @ViewBuilder
//    private var deviceList: some View {
//        let filteredDevices = sharedDevices.filter { $0.room == selectedRoom }
//        
//        if filteredDevices.isEmpty {
//            VStack(spacing: AppSpacing.md) {
//                Image(systemName: "antenna.radiowaves.left.and.right.slash")
//                    .font(.system(size: 48))
//                    .foregroundStyle(LinearGradient.primaryGradient.opacity(0.5))
//                Text("Keine Geräte")
//                    .font(AppTypography.headline)
//                Text("Fügen Sie ein Gerät für \(selectedRoom) hinzu")
//                    .font(AppTypography.subheadline)
//                    .foregroundStyle(Color.secondary)
//                    .multilineTextAlignment(.center)
//            }
//            .padding()
//            .frame(maxWidth: .infinity)
//        } else if showGrid {
//            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.lg) {
//                ForEach(filteredDevices) { device in
//                    if let deviceIndex = sharedDevices.firstIndex(where: { $0.id == device.id }) {
//                        SmartDeviceView(device: $sharedDevices[deviceIndex])
//                            .contextMenu {
//                                Button(role: .destructive) {
//                                    withAnimation(.easeInOut(duration: 0.2)) {
//                                        sharedDevices.removeAll { $0.id == device.id }
//                                    }
//                                } label: {
//                                    Label("Löschen", systemImage: "trash")
//                                }
//                            }
//                    }
//                }
//            }
//            .padding(.horizontal)
//        } else {
//            VStack(spacing: AppSpacing.md) {
//                ForEach(filteredDevices) { device in
//                    if let deviceIndex = sharedDevices.firstIndex(where: { $0.id == device.id }) {
//                        SmartDeviceView(device: $sharedDevices[deviceIndex])
//                            .contextMenu {
//                                Button(role: .destructive) {
//                                    withAnimation(.easeInOut(duration: 0.2)) {
//                                        sharedDevices.removeAll { $0.id == device.id }
//                                    }
//                                } label: {
//                                    Label("Löschen", systemImage: "trash")
//                                }
//                            }
//                            .swipeActions(edge: .trailing) {
//                                Button(role: .destructive) {
//                                    withAnimation(.easeInOut(duration: 0.2)) {
//                                        sharedDevices.removeAll { $0.id == device.id }
//                                    }
//                                } label: {
//                                    Label("Löschen", systemImage: "trash")
//                                }
//                            }
//                    }
//                }
//            }
//            .padding(.horizontal)
//        }
//    }
//    
//    // MARK: - Hausübersicht
//    private var roomToggle: some View {
//        VStack(spacing: AppSpacing.md) {
//            Toggle("Hausübersicht anzeigen", isOn: $showRooms)
//                .padding()
//                .appCard(gradient: LinearGradient.primaryGradient)
//                .tint(Color.appTeal)
//                .padding(.horizontal)
//            
//            if showRooms {
//                RoomView(isShowing: $showRooms, selectedRoom: $selectedRoom, devices: sharedDevices)
//                    .padding(.horizontal)
//                    .transition(.scale.combined(with: .opacity))
//            }
//        }
//    }
//    
//    // MARK: - Update-Logik
//    private func updateValues() {
//        var newPowerUsage = 0
//        
//        for i in sharedDevices.indices {
//            switch sharedDevices[i].type {
//            case .light, .camera, .speaker, .gameConsole:
//                if sharedDevices[i].isOn {
//                    newPowerUsage += sharedDevices[i].powerUsage
//                }
//                
//            case .thermostat:
//                if sharedDevices[i].isOn {
//                    newPowerUsage += sharedDevices[i].powerUsage
//                }
//                
//            case .roboVacuum:
//                if sharedDevices[i].isOn {
//                    sharedDevices[i].battery = max(0.0, sharedDevices[i].battery - sharedDevices[i].batteryDrainRate)
//                    sharedDevices[i].powerUsage = 0
//                    
//                    if sharedDevices[i].battery <= 0.05 {
//                        sharedDevices[i].isOn = false
//                        sharedDevices[i].powerUsage = sharedDevices[i].chargingPowerUsage
//                        newPowerUsage += sharedDevices[i].chargingPowerUsage
//                    }
//                } else if sharedDevices[i].battery < 1.0 {
//                    sharedDevices[i].battery = min(1.0, sharedDevices[i].battery + sharedDevices[i].batteryChargeRate)
//                    sharedDevices[i].powerUsage = sharedDevices[i].chargingPowerUsage
//                    newPowerUsage += sharedDevices[i].chargingPowerUsage
//                } else {
//                    sharedDevices[i].battery = 1.0
//                    sharedDevices[i].powerUsage = 0
//                }
//                
//            case .waterValve:
//                if sharedDevices[i].waterFlow {
//                    newPowerUsage += 30
//                }
//            default:
//                break
//            }
//        }
//        
//        powerUsage = newPowerUsage
//        
//        if sharedDevices.contains(where: { $0.type == .waterValve && $0.waterFlow }) {
//            waterUsage = 100
//        } else {
//            waterUsage = 0
//        }
//        
//        // Bewässerungslogik - Gruppiere Pflanzen nach Räumen
//        let roomsWithPlants = Set(sharedDevices.filter { $0.type == .plantSensor }.map { $0.room })
//        
//        for room in roomsWithPlants {
//            let plantsInRoom = sharedDevices.indices.filter {
//                sharedDevices[$0].type == .plantSensor && sharedDevices[$0].room == room
//            }
//            
//            let hasActiveWater = sharedDevices.contains(where: {
//                $0.type == .waterValve && $0.waterFlow && $0.room == room
//            })
//            
//            for plantIndex in plantsInRoom {
//                if hasActiveWater {
//                    sharedDevices[plantIndex].moisture = min(1.0, sharedDevices[plantIndex].moisture + 0.1)
//                } else {
//                    sharedDevices[plantIndex].moisture = max(0.0, sharedDevices[plantIndex].moisture - 0.01)
//                }
//            }
//            
//            if let valveIndex = sharedDevices.firstIndex(where: {
//                $0.type == .waterValve && $0.room == room
//            }) {
//                let allPlantsFull = plantsInRoom.allSatisfy { sharedDevices[$0].moisture >= 1.0 }
//                let anyPlantDry = plantsInRoom.contains { sharedDevices[$0].moisture <= 0.35 }
//                
//                if allPlantsFull {
//                    sharedDevices[valveIndex].waterFlow = false
//                } else if anyPlantDry {
//                    sharedDevices[valveIndex].waterFlow = true
//                }
//            }
//        }
//        
//        stats.powerUsage = Double(newPowerUsage)
//        stats.waterUsage = waterUsage
//        
//        var heatingUsage = 0.0
//        for device in sharedDevices where device.type == .thermostat && device.isOn {
//            let delta = max(0, 22.0 - device.temperature)
//            heatingUsage += (delta > 0 ? 0.5 + delta * 0.1 : 0.05)
//        }
//        stats.heatingUsage = heatingUsage
//    }

import SwiftUI
import Combine

// MARK: - SmartHomeView
/// Hauptansicht für die Smart-Home-Steuerung.
/// Verantwortlich für:
/// - Anzeige des aktuellen Energie- und Wasserverbrauchs.
/// - Verwaltung und Darstellung aller Smart-Geräte.
/// - Raumverwaltung, Geräteerstellung, Layout-Umschaltung (Liste/Raster).
/// - Automatische Verbrauchsaktualisierung über Timer.
/// - Integration mit `StatisticManager` für Echtzeitdaten.
struct SmartHomeView: View {
    
    // MARK: - Environment & Bindings
    /// Zugriff auf globale Statistiken (Energie, Wasser, Heizung)
    @EnvironmentObject var stats: StatisticManager
    
    /// Gemeinsame Geräte-Liste (zwischen Views geteilt)
    @Binding var sharedDevices: [SmartDevice]
    
    // MARK: - UI-States
    @State private var inputText = ""
    @State private var selectedType: DeviceType = .light
    @State private var selectedRoom = "Wohnzimmer"
    @State private var showGrid = true
    @State private var showRooms = false
    
    @State private var powerUsage: Int = 0
    @State private var waterUsage: Double = 0.0
    
    // MARK: - Raumübersicht
    let rooms = ["Wohnzimmer", "Schlafzimmer", "Küche", "Kinderzimmer", "Bad", "Flur", "HWR", "Garten"]
    
    // MARK: - Timer
    /// Aktualisiert die Verbrauchswerte alle 2 Sekunden
    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Hintergrund mit leichtem Farbverlauf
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
                    VStack(spacing: AppSpacing.xl) {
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
            
            // MARK: - Lifecycle / Events
            .onAppear {
                if sharedDevices.isEmpty {
                    initializeDevices()
                }
            }
            .onReceive(timer) { _ in
                updateValues()
            }
            .onChange(of: sharedDevices.map { "\($0.id)-\($0.isOn)-\($0.waterFlow)" }.joined()) {
                updateImmediately()
            }
            .onChange(of: sharedDevices.first(where: { $0.name == "Haustür" })?.isLocked) { isLocked in
                if isLocked == false {
                    heizungenAufKomforttemperatur()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Verbrauchsübersicht
    /// Zeigt Solarerzeugung, Speicherstand und Wasserverbrauch an.
    private var consumptionHeader: some View {
        let verbrauch = Double(powerUsage)
        let solarVerfuegbar = stats.solarPower
        let speicherVerfuegbar = stats.currentAutarkieLevel * 1000
        
        let ausSolar = min(solarVerfuegbar, verbrauch)
        let nachSolar = max(0, verbrauch - ausSolar)
        let ausSpeicher = min(speicherVerfuegbar, nachSolar)
        let gekauft = max(0, verbrauch - ausSolar - ausSpeicher)
        
        return VStack(spacing: AppSpacing.md) {
            // Solar & Autarkie
            HStack(spacing: AppSpacing.md) {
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
            
            // Speicher & Wasser
            HStack(spacing: AppSpacing.md) {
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
    
    // MARK: - Energie-Mini-Karte
    /// Zeigt einen kleinen Wert (Solar, Wasser, etc.) mit Icon und Verlauf.
    private func energyMiniCard(icon: String, title: String, value: String, gradient: LinearGradient) -> some View {
        VStack(spacing: AppSpacing.sm) {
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
                    .symbolEffect(.pulse, options: .repeating)
            }
            
            Text(title)
                .font(AppTypography.caption2)
                .foregroundStyle(Color.secondary)
            
            Text(value)
                .font(AppTypography.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(gradient)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.md)
        .appCard(gradient: gradient)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
    
    // MARK: - Raumwahl
    /// Horizontale Auswahlleiste für Räume.
    private var roomSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.md) {
                ForEach(rooms, id: \.self) { room in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedRoom = room
                        }
                    } label: {
                        Text(room)
                            .font(AppTypography.subheadline)
                            .fontWeight(selectedRoom == room ? .semibold : .regular)
                            .padding(.vertical, AppSpacing.sm)
                            .padding(.horizontal, AppSpacing.lg)
                            .background(
                                Capsule()
                                    .fill(selectedRoom == room ? LinearGradient.primaryGradient :
                                          LinearGradient(colors: [Color(.secondarySystemBackground)],
                                                         startPoint: .leading, endPoint: .trailing))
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
    
    // MARK: - Gerät hinzufügen
    /// Eingabebereich zur Erstellung neuer Geräte.
    private var addSection: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                // Symbol für aktuellen Gerätetyp
                ZStack {
                    Circle()
                        .fill(LinearGradient.primaryGradient)
                        .frame(width: 40, height: 40)
                        .shadow(color: Color.appTeal.opacity(0.3), radius: 8)
                    
                    Image(systemName: selectedType.iconName)
                        .foregroundStyle(.white)
                        .font(.system(size: 20))
                }
                
                // Eingabefeld
                TextField("Neues Gerät", text: $inputText)
                    .textFieldStyle(.plain)
                    .padding(AppSpacing.md)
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
                    .accessibilityLabel("Gerätename eingeben")
                
                // Hinzufügen-Button
                Button(action: addDevice) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(LinearGradient.primaryGradient.opacity(inputText.isEmpty ? 0.3 : 1.0))
                        .symbolRenderingMode(.hierarchical)
                }
                .disabled(inputText.isEmpty)
                .accessibilityLabel("Gerät hinzufügen")
                .accessibilityHint(inputText.isEmpty ? "Geben Sie zuerst einen Namen ein" :
                                   "Fügt \(inputText) als \(selectedType.rawValue) im \(selectedRoom) hinzu")
            }
            
            // Auswahlmenü für Gerätetyp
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
        .appCard(gradient: LinearGradient.primaryGradient)
        .padding(.horizontal)
    }
    
    /// Fügt ein neues Gerät hinzu (mit Animation)
    private func addDevice() {
        let newDevice = SmartDevice(name: inputText, type: selectedType, room: selectedRoom)
        withAnimation(.easeInOut(duration: 0.3)) {
            sharedDevices.append(newDevice)
            inputText = ""
        }
    }
    
    // MARK: - Layoutumschaltung
    /// Schalter zwischen Listen- und Rasteransicht.
    private var layoutSwitch: some View {
        HStack {
            HStack(spacing: AppSpacing.md) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showGrid = false }
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.title3)
                        .foregroundColor(showGrid ? .secondary : .teal)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(showGrid ? Color.clear : Color.appTeal.opacity(0.15)))
                }
                .accessibilityLabel("Listenansicht")
                .accessibilityAddTraits(showGrid ? [] : [.isSelected])
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showGrid = true }
                } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.title3)
                        .foregroundColor(showGrid ? .teal : .secondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(showGrid ? Color.appTeal.opacity(0.15) : Color.clear))
                }
                .accessibilityLabel("Rasteransicht")
                .accessibilityAddTraits(showGrid ? [.isSelected] : [])
            }
            
            Spacer()
            Text(showGrid ? "Raster" : "Liste")
                .font(AppTypography.subheadline)
                .foregroundStyle(Color.secondary)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Geräteliste
    /// Zeigt alle Geräte im aktuell gewählten Raum.
    @ViewBuilder
    private var deviceList: some View {
        let filteredDevices = sharedDevices.filter { $0.room == selectedRoom }
        
        if filteredDevices.isEmpty {
            VStack(spacing: AppSpacing.md) {
                Image(systemName: "antenna.radiowaves.left.and.right.slash")
                    .font(.system(size: 48))
                    .foregroundStyle(LinearGradient.primaryGradient.opacity(0.5))
                Text("Keine Geräte")
                    .font(AppTypography.headline)
                Text("Fügen Sie ein Gerät für \(selectedRoom) hinzu")
                    .font(AppTypography.subheadline)
                    .foregroundStyle(Color.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
        } else if showGrid {
            // Rasteransicht
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.lg) {
                ForEach(filteredDevices) { device in
                    if let idx = sharedDevices.firstIndex(where: { $0.id == device.id }) {
                        SmartDeviceView(device: $sharedDevices[idx])
                            .contextMenu {
                                Button(role: .destructive) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        sharedDevices.removeAll { $0.id == device.id }
                                    }
                                } label: { Label("Löschen", systemImage: "trash") }
                            }
                    }
                }
            }
            .padding(.horizontal)
        } else {
            // Listenansicht
            VStack(spacing: AppSpacing.md) {
                ForEach(filteredDevices) { device in
                    if let idx = sharedDevices.firstIndex(where: { $0.id == device.id }) {
                        SmartDeviceView(device: $sharedDevices[idx])
                            .contextMenu {
                                Button(role: .destructive) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        sharedDevices.removeAll { $0.id == device.id }
                                    }
                                } label: { Label("Löschen", systemImage: "trash") }
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        sharedDevices.removeAll { $0.id == device.id }
                                    }
                                } label: { Label("Löschen", systemImage: "trash") }
                            }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Hausübersicht
    /// Umschaltbare Kartenansicht aller Räume mit Geräten.
    private var roomToggle: some View {
        VStack(spacing: AppSpacing.md) {
            Toggle("Hausübersicht anzeigen", isOn: $showRooms)
                .padding()
                .appCard(gradient: LinearGradient.primaryGradient)
                .tint(Color.appTeal)
                .padding(.horizontal)
            
            if showRooms {
                RoomView(isShowing: $showRooms, selectedRoom: $selectedRoom, devices: sharedDevices)
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    // MARK: - Verbrauchslogik
    /// Aktualisiert Energie-, Wasser- und Heizungswerte regelmäßig.
    private func updateValues() {
        var newPowerUsage = 0
        
        // Berechne Stromverbrauch pro Gerät
        for i in sharedDevices.indices {
            switch sharedDevices[i].type {
            case .light, .camera, .speaker, .gameConsole, .thermostat:
                if sharedDevices[i].isOn { newPowerUsage += sharedDevices[i].powerUsage }
                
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
                }
                
            case .waterValve:
                if sharedDevices[i].waterFlow { newPowerUsage += 30 }
                
            default: break
            }
        }
        
        powerUsage = newPowerUsage
        waterUsage = sharedDevices.contains(where: { $0.type == .waterValve && $0.waterFlow }) ? 100 : 0
        
        // Pflanzenbewässerungslogik
        let roomsWithPlants = Set(sharedDevices.filter { $0.type == .plantSensor }.map { $0.room })
        
        for room in roomsWithPlants {
            let plants = sharedDevices.indices.filter { sharedDevices[$0].type == .plantSensor && sharedDevices[$0].room == room }
            let hasActiveWater = sharedDevices.contains(where: { $0.type == .waterValve && $0.waterFlow && $0.room == room })
            
            for i in plants {
                sharedDevices[i].moisture += hasActiveWater ? 0.1 : -0.01
                sharedDevices[i].moisture = min(max(sharedDevices[i].moisture, 0.0), 1.0)
            }
            
            if let valveIndex = sharedDevices.firstIndex(where: { $0.type == .waterValve && $0.room == room }) {
                let allWet = plants.allSatisfy { sharedDevices[$0].moisture >= 1.0 }
                let anyDry = plants.contains { sharedDevices[$0].moisture <= 0.35 }
                sharedDevices[valveIndex].waterFlow = anyDry && !allWet
            }
        }
        
        // Update Statistikdaten
        stats.powerUsage = Double(newPowerUsage)
        stats.waterUsage = waterUsage
        
        var heatingUsage = 0.0
        for device in sharedDevices where device.type == .thermostat && device.isOn {
            let delta = max(0, 22.0 - device.temperature)
            heatingUsage += delta > 0 ? 0.5 + delta * 0.1 : 0.05
        }
        stats.heatingUsage = heatingUsage
    }
    
        /// Sofortige Verbrauchsaktualisierung bei Geräteänderung.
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
        
        // MARK: - Geräteinitialisierung
        /// Erstellt beim Start ein vollständiges Beispiel-Smart-Home mit Geräten in allen Räumen.
        private func initializeDevices() {
            sharedDevices = [
                SmartDevice(name: "Deckenlampe", type: .light, room: "Wohnzimmer", isOn: true, powerUsage: 60),
                SmartDevice(name: "Leselampe", type: .light, room: "Wohnzimmer", isOn: false, powerUsage: 15),
                SmartDevice(name: "Smart TV", type: .entertainment, room: "Wohnzimmer", isOn: false, powerUsage: 120),
                SmartDevice(name: "Soundbar", type: .speaker, room: "Wohnzimmer", isOn: false, powerUsage: 40),
                SmartDevice(name: "Heizung", type: .thermostat, room: "Wohnzimmer", isOn: false, temperature: 22, powerUsage: 120),
                SmartDevice(name: "Terrassentür", type: .lock, room: "Wohnzimmer"),
                
                SmartDevice(name: "Deckenlampe", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 40),
                SmartDevice(name: "Nachttischlampe L", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
                SmartDevice(name: "Nachttischlampe R", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
                SmartDevice(name: "Heizung", type: .thermostat, room: "Schlafzimmer", isOn: false, temperature: 20, powerUsage: 100),
                SmartDevice(name: "RoboVac", type: .householdAppliances, room: "Schlafzimmer", battery: 0.85, powerUsage: 60),
                
                SmartDevice(name: "Küchenlampe", type: .light, room: "Küche", isOn: false, powerUsage: 45),
                SmartDevice(name: "Arbeitsplatte LED", type: .light, room: "Küche", isOn: false, powerUsage: 25),
                SmartDevice(name: "Kühlschrank", type: .householdAppliances, room: "Küche", isOn: true, powerUsage: 150),
                SmartDevice(name: "Kaffeemaschine", type: .householdAppliances, room: "Küche", isOn: false, powerUsage: 1000),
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
                SmartDevice(name: "Waschmaschine", type: .householdAppliances, room: "HWR", isOn: false, powerUsage: 2000),
                SmartDevice(name: "Trockner", type: .householdAppliances, room: "HWR", isOn: false, powerUsage: 2500),
                SmartDevice(name: "Gefrierschrank", type: .householdAppliances, room: "HWR", isOn: true, powerUsage: 100),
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
        
        // MARK: - Komfortfunktion Heizung
        /// Aktiviert automatisch alle Heizungen bei geöffneter Haustür.
        /// Jede Raumgruppe erhält dabei ihre Komfort-Temperatur.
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


//    private func updateImmediately() {
//        var newPowerUsage = 0
//
//        for device in sharedDevices {
//            switch device.type {
//            case .light, .camera, .speaker, .gameConsole, .thermostat:
//                if device.isOn {
//                    newPowerUsage += device.powerUsage
//                }
//            case .waterValve:
//                if device.waterFlow {
//                    newPowerUsage += 30
//                }
//            case .roboVacuum:
//                if !device.isOn && device.battery < 1.0 {
//                    newPowerUsage += device.chargingPowerUsage
//                }
//            default:
//                break
//            }
//        }
//
//        powerUsage = newPowerUsage
//        stats.powerUsage = Double(newPowerUsage)
//    }
//
//    private func initializeDevices() {
//        sharedDevices = [
//            SmartDevice(name: "Deckenlampe", type: .light, room: "Wohnzimmer", isOn: true, powerUsage: 60),
//            SmartDevice(name: "Leselampe", type: .light, room: "Wohnzimmer", isOn: false, powerUsage: 15),
//            SmartDevice(name: "Smart TV", type: .entertainment, room: "Wohnzimmer", isOn: false, powerUsage: 120),
//            SmartDevice(name: "Soundbar", type: .speaker, room: "Wohnzimmer", isOn: false, powerUsage: 40),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "Wohnzimmer", isOn: false, temperature: 22, powerUsage: 120),
//            SmartDevice(name: "Terrassentür", type: .lock, room: "Wohnzimmer"),
//            SmartDevice(name: "Deckenlampe", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 40),
//            SmartDevice(name: "Nachttischlampe L", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
//            SmartDevice(name: "Nachttischlampe R", type: .light, room: "Schlafzimmer", isOn: false, powerUsage: 12),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "Schlafzimmer", isOn: false, temperature: 20, powerUsage: 100),
//            SmartDevice(name: "RoboVac", type: .householdAppliances, room: "Schlafzimmer", battery: 0.85, powerUsage: 60),
//            SmartDevice(name: "Küchenlampe", type: .light, room: "Küche", isOn: false, powerUsage: 45),
//            SmartDevice(name: "Arbeitsplatte LED", type: .light, room: "Küche", isOn: false, powerUsage: 25),
//            SmartDevice(name: "Kühlschrank", type: .householdAppliances, room: "Küche", isOn: true, powerUsage: 150),
//            SmartDevice(name: "Kaffeemaschine", type: .householdAppliances, room: "Küche", isOn: false, powerUsage: 1000),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "Küche", isOn: false, temperature: 21, powerUsage: 80),
//            SmartDevice(name: "Deckenlampe", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 35),
//            SmartDevice(name: "Schreibtischlampe", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 18),
//            SmartDevice(name: "Nachtlicht", type: .light, room: "Kinderzimmer", isOn: false, powerUsage: 5),
//            SmartDevice(name: "PlayBox", type: .gameConsole, room: "Kinderzimmer", isOn: false, powerUsage: 150),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "Kinderzimmer", isOn: false, temperature: 21, powerUsage: 90),
//            SmartDevice(name: "Spiegellampe", type: .light, room: "Bad", isOn: false, powerUsage: 30),
//            SmartDevice(name: "Deckenlampe", type: .light, room: "Bad", isOn: false, powerUsage: 25),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "Bad", isOn: false, temperature: 23, powerUsage: 110),
//            SmartDevice(name: "Lüftung", type: .speaker, room: "Bad", isOn: false, powerUsage: 35),
//            SmartDevice(name: "Deckenlampe", type: .light, room: "Flur", isOn: false, powerUsage: 40),
//            SmartDevice(name: "Garderobe LED", type: .light, room: "Flur", isOn: false, powerUsage: 15),
//            SmartDevice(name: "Haustür", type: .lock, room: "Flur"),
//            SmartDevice(name: "Türkamera", type: .camera, room: "Flur", isOn: true, powerUsage: 8),
//            SmartDevice(name: "Deckenlampe", type: .light, room: "HWR", isOn: false, powerUsage: 20),
//            SmartDevice(name: "Waschmaschine", type: .householdAppliances, room: "HWR", isOn: false, powerUsage: 2000),
//            SmartDevice(name: "Trockner", type: .householdAppliances, room: "HWR", isOn: false, powerUsage: 2500),
//            SmartDevice(name: "Gefrierschrank", type: .householdAppliances, room: "HWR", isOn: true, powerUsage: 100),
//            SmartDevice(name: "Heizung", type: .thermostat, room: "HWR", isOn: false, temperature: 18, powerUsage: 70),
//            SmartDevice(name: "Gartentür", type: .lock, room: "HWR"),
//            SmartDevice(name: "Außenlampe", type: .light, room: "Garten", isOn: false, powerUsage: 15),
//            SmartDevice(name: "Wegleuchte", type: .light, room: "Garten", isOn: false, powerUsage: 20),
//            SmartDevice(name: "Bonsai", type: .plantSensor, room: "Garten", moisture: 0.7, lightLevel: 0.8),
//            SmartDevice(name: "Tomaten", type: .plantSensor, room: "Garten", moisture: 0.6, lightLevel: 0.75),
//            SmartDevice(name: "Gartenventil", type: .waterValve, room: "Garten"),
//            SmartDevice(name: "Gartenkamera", type: .camera, room: "Garten", isOn: true, powerUsage: 12)
//        ]
//    }
//
//    private func heizungenAufKomforttemperatur() {
//        withAnimation {
//            for i in sharedDevices.indices where sharedDevices[i].type == .thermostat {
//                switch sharedDevices[i].room {
//                case "Wohnzimmer", "Küche", "Kinderzimmer":
//                    sharedDevices[i].temperature = 21
//                case "Schlafzimmer":
//                    sharedDevices[i].temperature = 19
//                case "Bad":
//                    sharedDevices[i].temperature = 23
//                case "HWR", "Flur":
//                    sharedDevices[i].temperature = 18
//                default:
//                    sharedDevices[i].temperature = 20
//                }
//                sharedDevices[i].isOn = true
//            }
//        }
//    }
//}

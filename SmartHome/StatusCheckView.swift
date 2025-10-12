import SwiftUI

// MARK: - StatusCheckView
/// Übersicht aller Geräte- und Raumzustände im Smart Home.
/// Verantwortlich für:
/// - Anzeige aktiver Geräte, offener Türen, eingeschalteter Lichter und Heizungen.
/// - Schnellaktionen („Haus verlassen“, „Türen zu“, „Lichter aus“).
/// - Übersichtliche, adaptive UI mit Gradient-Hintergrund.
/// - Direkte Gerätesteuerung über Buttons.
struct StatusCheckView: View {
    
    /// Gemeinsame Geräte-Liste, die via @Binding mit der App synchronisiert ist.
    /// Änderungen hier wirken sich sofort auf alle anderen Views aus.
    @Binding var devices: [SmartDevice]
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            ZStack {
                // Hintergrund im Stil der Kostenbilanz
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
                        quickActionsCard
                        activeDevicesSection
                        openDoorsSection
                        lightsOnSection
                        heatingOnSection
                    }
                    .padding(.bottom)
                }
            }
            .navigationTitle("Status-Check")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Schnellaktionen
    /// Karte mit drei Hauptaktionen für den Alltag:
    /// - Haus verlassen → alles ausschalten
    /// - Türen schließen
    /// - Lichter ausschalten
    private var quickActionsCard: some View {
        VStack(spacing: 16) {
            Label("Schnellaktionen", systemImage: "bolt.circle.fill")
                .font(.headline)
                .foregroundStyle(LinearGradient.primaryGradient)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                quickButton(
                    title: "Verlassen",
                    icon: "figure.walk.departure",
                    gradient: LinearGradient.coralGradient,
                    action: allesAusschalten,
                    accessibility: "Haus verlassen - Alles ausschalten, Heizungen auf 15 Grad"
                )
                
                quickButton(
                    title: "Türen zu",
                    icon: "lock.fill",
                    gradient: LinearGradient.heatingGradient,
                    action: alleTuerenZu
                )
                
                quickButton(
                    title: "Lichter aus",
                    icon: "lightbulb.slash.fill",
                    gradient: LinearGradient.stromGradient,
                    action: alleLichterAus
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LinearGradient.primaryGradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient.primaryGradient.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    // MARK: - Quick Button
    /// Erstellt einen kleinen Aktionsbutton mit Icon, Gradient und optionaler VoiceOver-Beschreibung.
    private func quickButton(title: String, icon: String, gradient: LinearGradient, action: @escaping () -> Void, accessibility: String? = nil) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(gradient)
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(gradient)
            }
            .frame(maxWidth: .infinity)
            .padding()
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
        .accessibilityLabel(accessibility ?? title)
    }
    
    // MARK: - Aktive Geräte
    /// Zeigt alle Geräte an, die aktuell aktiv sind (z. B. eingeschaltet oder im Ladevorgang).
    private var activeDevicesSection: some View {
        let activeDevices = devices.filter { device in
            device.isOn || (device.type == .roboVacuum && device.battery < 1.0)
        }
        
        return sectionCard(
            title: "Aktive Geräte",
            icon: "bolt.fill",
            count: activeDevices.count,
            gradient: LinearGradient.stromGradient,
            emptyText: "Alle Geräte aus",
            emptyGradient: LinearGradient.autarkieGradient
        ) {
            ForEach(activeDevices) { device in
                deviceRow(device: device, icon: "bolt.fill", gradient: LinearGradient.stromGradient)
            }
        }
    }
    
    // MARK: - Offene Türen
    /// Zeigt alle nicht verriegelten Türen an, mit Option zum Schließen.
    private var openDoorsSection: some View {
        let openDoors = devices.filter { $0.type == .lock && !$0.isLocked }
        
        return sectionCard(
            title: "Türen",
            icon: "door.left.hand.open",
            count: openDoors.count,
            gradient: LinearGradient.heatingGradient,
            emptyText: "Alle Türen verschlossen",
            emptyGradient: LinearGradient.autarkieGradient
        ) {
            ForEach(openDoors) { device in
                doorRow(device: device)
            }
        }
    }
    
    // MARK: - Lichter an
    /// Listet alle eingeschalteten Lichter im Haus auf.
    private var lightsOnSection: some View {
        let lightsOn = devices.filter { $0.type == .light && $0.isOn }
        
        return sectionCard(
            title: "Lichter",
            icon: "lightbulb.fill",
            count: lightsOn.count,
            gradient: LinearGradient.stromGradient,
            emptyText: "Alle Lichter aus",
            emptyGradient: LinearGradient.autarkieGradient
        ) {
            ForEach(lightsOn) { device in
                deviceRow(device: device, icon: "lightbulb.fill", gradient: LinearGradient.stromGradient)
            }
        }
    }
    
    // MARK: - Heizungen an
    /// Zeigt alle aktiven Heizungen inklusive Temperatur an.
    private var heatingOnSection: some View {
        let heatingOn = devices.filter { $0.type == .thermostat && $0.isOn }
        
        return sectionCard(
            title: "Heizungen",
            icon: "flame.fill",
            count: heatingOn.count,
            gradient: LinearGradient.heatingGradient,
            emptyText: "Alle Heizungen aus",
            emptyGradient: LinearGradient.autarkieGradient
        ) {
            ForEach(heatingOn) { device in
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(LinearGradient.heatingGradient)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(device.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(device.room)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(Int(device.temperature))°C")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .monospacedDigit()
                        .foregroundStyle(LinearGradient.heatingGradient)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(LinearGradient.heatingGradient.opacity(0.1))
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(LinearGradient.heatingGradient.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - Template für Sektionen
    /// Generische Card-Struktur für alle Statusabschnitte (Titel, Zähler, Inhalt oder Platzhalter).
    private func sectionCard<Content: View>(
        title: String,
        icon: String,
        count: Int,
        gradient: LinearGradient,
        emptyText: String,
        emptyGradient: LinearGradient,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.headline)
                    .foregroundStyle(gradient)
                Spacer()
                Text("\(count)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(count == 0 ? LinearGradient.autarkieGradient : gradient)
            }
            
            if count == 0 {
                // Wenn keine Geräte aktiv sind → Info-Zeile
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(emptyGradient)
                    Text(emptyText)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(emptyGradient.opacity(0.08))
                        )
                )
            } else {
                // Wenn Geräte vorhanden sind → Liste anzeigen
                content()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(gradient.opacity(0.08))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(gradient.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    // MARK: - Gerätelisten / Helper Views
    /// Zeile für ein Standardgerät (z. B. Licht, Saugroboter, etc.)
    private func deviceRow(device: SmartDevice, icon: String, gradient: LinearGradient) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(gradient)
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(device.room)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if device.type == .roboVacuum {
                if device.isOn {
                    Text("Saugt")
                        .font(.caption)
                        .foregroundStyle(LinearGradient.heatingGradient)
                } else if device.battery < 1.0 {
                    Text("Lädt")
                        .font(.caption)
                        .foregroundStyle(LinearGradient.waterGradient)
                }
            } else {
                Text("\(device.powerUsage) W")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(gradient)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(gradient.opacity(0.1))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(gradient.opacity(0.3), lineWidth: 1)
        )
    }
    
    /// Zeile für offene Türen mit Schließen-Button.
    private func doorRow(device: SmartDevice) -> some View {
        HStack {
            Image(systemName: "lock.open.fill")
                .foregroundStyle(LinearGradient.heatingGradient)
            VStack(alignment: .leading, spacing: 2) {
                Text(device.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(device.room)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                if let index = devices.firstIndex(where: { $0.id == device.id }) {
                    withAnimation {
                        devices[index].isLocked = true
                    }
                }
            } label: {
                Image(systemName: "lock.fill")
                    .foregroundStyle(LinearGradient.autarkieGradient)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay(
                                Circle().fill(LinearGradient.autarkieGradient.opacity(0.15))
                            )
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(LinearGradient.heatingGradient.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Aktionen
    /// Schaltet alle Geräte aus, schließt Türen und senkt Heizungen.
    private func allesAusschalten() {
        withAnimation {
            for i in devices.indices {
                if devices[i].name != "Kühlschrank" && devices[i].name != "Gefrierschrank" && devices[i].name != "Gartenkamera" && devices[i].name != "Türkamera" {
                    devices[i].isOn = false
                }
                if devices[i].type == .lock {
                    devices[i].isLocked = true
                }
                if devices[i].type == .thermostat {
                    devices[i].temperature = 15
                    devices[i].isOn = true
                }
            }
        }
    }
    
    /// Verriegelt alle Türen im Haus.
    private func alleTuerenZu() {
        withAnimation {
            for i in devices.indices where devices[i].type == .lock {
                devices[i].isLocked = true
            }
        }
    }
    
    /// Schaltet alle Lichter im Haus aus.
    private func alleLichterAus() {
        withAnimation {
            for i in devices.indices where devices[i].type == .light {
                devices[i].isOn = false
            }
        }
    }
}

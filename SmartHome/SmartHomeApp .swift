import SwiftUI

// MARK: - App Entry Point
/// Haupteinstiegspunkt der Smart Home App
/// Verantwortlich für:
/// - TabView-Navigation zwischen 4 Hauptansichten
/// - Erstellung des zentralen StatisticManager (@StateObject)
/// - Verwaltung des shared devices Array
/// - Dependency Injection via @EnvironmentObject
@main
struct SmartesErwachen: App {
    
    // MARK: - State
    
    /// Zentrale Datenquelle für Energie-Statistiken
    /// @StateObject = wird nur 1x erstellt und überlebt View-Updates
    /// Wird an alle Child-Views via .environmentObject() injiziert
    @StateObject private var stats = StatisticManager()
    
    /// Zentrale Liste aller Smart Home Geräte
    /// Wird via @Binding an SmartHomeView und StatusCheckView weitergegeben
    /// Änderungen hier propagieren automatisch zu allen Views
    @State private var devices: [SmartDevice] = []

    // MARK: - Body
    
    var body: some Scene {
        WindowGroup {
            // TabView = iOS Standard-Navigation mit 4 Tabs am unteren Rand
            TabView {
                // Tab 1: Gerätesteuerung
                /// SmartHomeView erhält devices via @Binding → kann lesen & schreiben
                /// Erhält stats via .environmentObject() → kann lesen & schreiben
                SmartHomeView(sharedDevices: $devices)
                    .environmentObject(stats)
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                
                // Tab 2: Status-Übersicht
                /// StatusCheckView kann Geräte filtern und Quick Actions ausführen
                StatusCheckView(devices: $devices)
                    .tabItem {
                        Label("Status", systemImage: "checklist")
                    }

                // Tab 3: Energie-Statistiken
                /// Nur lesender Zugriff auf stats nötig
                /// Zeigt Charts und simulierte Zeit
                StatistikView()
                    .environmentObject(stats)
                    .tabItem {
                        Label("Statistik", systemImage: "chart.bar.fill")
                    }

                // Tab 4: Kosten-Bilanz
                /// Berechnet Kosten und Einnahmen basierend auf stats
                KostenBilanzView()
                    .environmentObject(stats)
                    .tabItem {
                        Label("Kosten", systemImage: "eurosign.circle.fill")
                    }
            }
            .tint(.teal) // Accent-Farbe für die gesamte App
        }
    }
}

import SwiftUI

@main
struct SmartesErwachen: App {
    @StateObject private var stats = StatisticManager()
    @State private var devices: [SmartDevice] = []

    var body: some Scene {
        WindowGroup {
            TabView {
                SmartHomeView(sharedDevices: $devices)
                    .environmentObject(stats)
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                
                StatusCheckView(devices: $devices)
                    .tabItem {
                        Label("Status", systemImage: "checklist")
                    }

                StatistikView()
                    .environmentObject(stats)
                    .tabItem {
                        Label("Statistik", systemImage: "chart.bar.fill")
                    }

                KostenBilanzView()
                    .environmentObject(stats)
                    .tabItem {
                        Label("Kosten", systemImage: "eurosign.circle.fill")
                    }
            }
            .tint(.teal)
        }
    }
}

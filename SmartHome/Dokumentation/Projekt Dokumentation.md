#  🏠 Projekt Dokumentation


📋 Inhaltsverzeichnis

Projektübersicht
Architektur
Datei-Struktur
Querverweise
Datenfluss
Aufgabenstellungen


🎯 Projektübersicht
Zweck
Eine Smart Home Management App mit:

Gerätesteuerung nach Räumen
Energieverbrauch-Tracking
Kosten- und Einnahmenberechnung
Autarkie-Management (Solar + Speicher)
Zeitbeschleunigte Simulation

Technologie-Stack

Framework: SwiftUI (iOS 18.5+)
Pattern: MVVM (Model-View-ViewModel)
State Management: @EnvironmentObject, @Binding
Persistenz: In-Memory (derzeit)


🏗️ Architektur
┌─────────────────────────────────────────────────────────┐
│                    SmartHomeApp.swift                    │
│              (App Entry Point - @main)                   │
└───────────────────────┬─────────────────────────────────┘
                        │
        ┌───────────────┼───────────────┐
        │               │               │
        ▼               ▼               ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│ SmartHomeView│ │ StatistikView│ │ KostenBilanz │
│              │ │              │ │     View     │
└──────┬───────┘ └──────┬───────┘ └──────┬───────┘
       │                │                │
       │         ┌──────┴────────┐       │
       │         │               │       │
       ▼         ▼               ▼       ▼
┌──────────────────┐      ┌──────────────────┐
│ StatisticManager │      │ SmartDevice      │
│  (ViewModel)     │      │  (Model)         │
└──────────────────┘      └──────────────────┘

📁 Datei-Struktur
1️⃣ Core / Entry Point
SmartHomeApp.swift
Aufgabe: App-Einstiegspunkt und Navigation Setup
┌─────────────────────────────────────────┐
│ Funktion:                                │
│ • Definiert TabView mit 4 Tabs          │
│ • Erstellt StatisticManager (@StateObject)│
│ • Verwaltet shared devices Array        │
│                                          │
│ Benutzt:                                 │
│ → StatisticManager (ViewModel)          │
│ → SmartHomeView (Tab 1)                 │
│ → StatusCheckView (Tab 2)               │
│ → StatistikView (Tab 3)                 │
│ → KostenBilanzView (Tab 4)              │
└─────────────────────────────────────────┘

2️⃣ Design System
DesignSystem.swift
Aufgabe: Zentrale Design-Tokens und wiederverwendbare Komponenten
┌─────────────────────────────────────────┐
│ Komponenten:                             │
│ • Color Extensions (appTeal, appPurple) │
│ • LinearGradient Extensions             │
│ • AppTypography (Font-Größen)           │
│ • AppSpacing (Abstände)                 │
│ • AppRadius (Eckenradien)               │
│ • AppCard (Wiederverwendbare Card)      │
│                                          │
│ Wird verwendet von:                      │
│ → ALLE View-Dateien                     │
│                                          │
│ WICHTIG:                                 │
│ • Zentrale Stelle für Design-Änderungen │
│ • Konsistenz im gesamten Projekt        │
└─────────────────────────────────────────┘
Querverweise:

Genutzt in: SmartHomeView, SmartDeviceView, KostenBilanzView, StatistikView, StatusCheckView
Gradient-Definitionen für Energie-Visualisierung


3️⃣ Models
SmartDeviceModel.swift
Aufgabe: Datenmodell für alle Smart Home Geräte
┌─────────────────────────────────────────┐
│ Enthält:                                 │
│ • DeviceType Enum (11 Gerätetypen)      │
│ • SmartDevice Struct                    │
│                                          │
│ Eigenschaften:                           │
│ • Basis: name, type, room, isOn         │
│ • Energie: powerUsage, battery          │
│ • Sensoren: moisture, lightLevel        │
│ • Spezial: waterFlow, isLocked          │
│                                          │
│ Methoden:                                │
│ • updateStatus() - Verbrauch berechnen  │
│ • statusDescription - Accessibility     │
│                                          │
│ Wird verwendet von:                      │
│ → SmartHomeView (Device-Array)          │
│ → SmartDeviceView (Darstellung)         │
│ → StatusCheckView (Quick Actions)       │
│ → RoomView (3D Visualisierung)          │
└─────────────────────────────────────────┘
Querverweise:

Erstellt in: SmartHomeView.initializeDevices()
Aktualisiert in: SmartHomeView.updateValues()
Visualisiert in: SmartDeviceView, RoomView


4️⃣ ViewModels
StatisticManager.swift
Aufgabe: Zentrale Verwaltung von Energiedaten und Simulation
┌─────────────────────────────────────────┐
│ @Published Variablen:                    │
│ • solarPower, powerUsage                │
│ • currentAutarkieLevel                  │
│ • tagesKosten, tagesEinnahmen           │
│ • simulatedHour, acceleratedMode        │
│                                          │
│ Methoden:                                │
│ • startSimulation() - Timer starten     │
│ • updateSimulation() - Hauptloop        │
│ • simulateSolarPower() - Tagesverlauf   │
│ • updateAutarkieSpeicher() - Bilanz     │
│ • updateCosts() - Kostenberechnung      │
│                                          │
│ Timer:                                   │
│ • Haupt-Timer: alle 2 Sekunden          │
│ • Kostenbilanz-Timer: alle 60 Sekunden  │
│                                          │
│ Wird verwendet von:                      │
│ → SmartHomeView (@EnvironmentObject)    │
│ → StatistikView (@EnvironmentObject)    │
│ → KostenBilanzView (@EnvironmentObject) │
└─────────────────────────────────────────┘
Querverweise:

Erstellt in: SmartHomeApp (@StateObject)
Injiziert in: Alle Haupt-Views via .environmentObject()
Aktualisiert durch: SmartHomeView (powerUsage, waterUsage, heatingUsage)


5️⃣ Main Views
SmartHomeView.swift
Aufgabe: Hauptansicht zur Gerätesteuerung
┌─────────────────────────────────────────┐
│ Komponenten:                             │
│ • consumptionHeader - Energie-Overview  │
│ • roomSelector - Raumauswahl            │
│ • addSection - Gerät hinzufügen         │
│ • deviceList - Grid/List View           │
│ • roomToggle - 3D Hausansicht           │
│                                          │
│ State:                                   │
│ • @Binding sharedDevices - Device-Array │
│ • @EnvironmentObject stats              │
│ • selectedRoom, showGrid, showRooms     │
│                                          │
│ Timer-Updates:                           │
│ • updateValues() - Alle 2 Sekunden      │
│ • Bewässerungslogik                     │
│ • Akku-Management (RoboVac)             │
│                                          │
│ Nutzt:                                   │
│ → SmartDeviceView (Einzelgeräte)        │
│ → RoomView (3D Visualisierung)          │
│ → StatisticManager (Verbrauchswerte)    │
│ → DesignSystem (Cards, Spacing)         │
└─────────────────────────────────────────┘
Querverweise:

Aktualisiert: stats.powerUsage, stats.waterUsage, stats.heatingUsage
Nutzt: SmartDevice.updateStatus()
Visualisiert durch: SmartDeviceView, RoomView


SmartDeviceView.swift
Aufgabe: Einzelgerät-Karte mit Steuerung
┌─────────────────────────────────────────┐
│ Komponenten:                             │
│ • iconHeader - Geräte-Icon mit Glow     │
│ • deviceInfo - Name + Raum              │
│ • control - Typ-spezifische Steuerung   │
│                                          │
│ Steuerungen nach Typ:                    │
│ • Light/Camera/Speaker: Toggle + Watt   │
│ • Thermostat: Toggle + Temp-Slider      │
│ • Lock: Verriegeln/Öffnen Button        │
│ • PlantSensor: Feuchte + Licht-Anzeige  │
│ • WaterValve: Wasser starten/stoppen    │
│ • RoboVacuum: Start/Pause + Akku        │
│ • HouseholdAppliances: Toggle + Watt    │
│                                          │
│ Nutzt:                                   │
│ → @Binding device - Gerätedaten         │
│ → DesignSystem.appCard()                │
│ → Gradient je nach Gerätestatus         │
└─────────────────────────────────────────┘
Querverweise:

Gebunden an: SmartDevice aus SmartHomeView
Styling von: DesignSystem (gradients, spacing)


StatistikView.swift
Aufgabe: Energie-Statistiken und Simulation
┌─────────────────────────────────────────┐
│ Komponenten:                             │
│ • simulationTimeCard - Zeit + Play/Pause│
│ • energieÜbersicht - 4 Mini-Cards       │
│ • autarkieSpeicher - Speicher-Slider    │
│ • energieCharts - 4 Live-Diagramme      │
│                                          │
│ Charts:                                  │
│ • Solar Erzeugung (0-35000W)            │
│ • Strom Verbrauch (0-800W)              │
│ • Heizung (0-150kW)                     │
│ • Wasser (0-60L)                        │
│                                          │
│ Simulation:                              │
│ • 144x Beschleunigung umschaltbar       │
│ • 10 Min = 1 Tag (accelerated)          │
│ • Tagesverlauf Solar (6-19 Uhr)         │
│                                          │
│ Nutzt:                                   │
│ → @EnvironmentObject stats              │
│ → DesignSystem.appCard()                │
│ → Charts Framework                      │
└─────────────────────────────────────────┘
Querverweise:

Liest von: StatisticManager (alle @Published Werte)
Steuert: stats.toggleAcceleratedMode()
Chart-Daten: stats.solarData, stats.powerData, etc.


KostenBilanzView.swift
Aufgabe: Kosten, Einnahmen und Bilanzierung
┌─────────────────────────────────────────┐
│ 3 Tabs:                                  │
│                                          │
│ 1. TAG-ANSICHT:                          │
│    • 4 Mini-Cards (Kosten/Einnahmen)    │
│    • Aktueller Verbrauch                │
│    • Kostenverteilung (Pie-Chart)       │
│    • Gesamter Tagesverbrauch            │
│    • Energiepreise                      │
│                                          │
│ 2. AUTARKIE-ANSICHT:                     │
│    • Speicher-Status + Slider           │
│    • Kostenverteilung oder "100% Autark"│
│    • Historischer Verbrauch             │
│                                          │
│ 3. EINNAHMEN-ANSICHT:                    │
│    • Zeitraum-Picker (Tag/Woche/...)    │
│    • 4 Einnahmen-Cards                  │
│    • Verlaufs-Chart                     │
│    • Detaillierte Aufschlüsselung       │
│                                          │
│ Berechnungen:                            │
│ • calculateKosten() - Solar/Speicher    │
│ • Strom nur kaufen wenn nötig           │
│ • Einspeisung wenn Speicher voll        │
│                                          │
│ Nutzt:                                   │
│ → @EnvironmentObject stats              │
│ → DesignSystem.appCard()                │
│ → Charts (SectorMark, LineMark)         │
└─────────────────────────────────────────┘
Querverweise:

Liest von: StatisticManager (tagesKosten, monatsEinnahmen, etc.)
Timer: stats.startKostenbilanzTimer() / stopKostenbilanzTimer()
Preise: stats.stromPreis, stats.pelletPreis, etc.


StatusCheckView.swift
Aufgabe: Schnellübersicht und Actions
┌─────────────────────────────────────────┐
│ Quick Actions:                           │
│ • "Verlassen" - Alles aus + Heizung 15° │
│ • "Türen zu" - Alle Schlösser           │
│ • "Lichter aus" - Alle Lights           │
│                                          │
│ Status-Sektionen:                        │
│ • Aktive Geräte (isOn)                  │
│ • Offene Türen (!isLocked)              │
│ • Eingeschaltete Lichter                │
│ • Laufende Heizungen (mit Temp)         │
│                                          │
│ Features:                                │
│ • Schnelles Verriegeln einzelner Türen  │
│ • Live-Count der aktiven Geräte         │
│ • Swipe-to-Delete (Listenansicht)       │
│                                          │
│ Nutzt:                                   │
│ → @Binding devices - Device-Array       │
│ → DesignSystem (Cards, Gradients)       │
└─────────────────────────────────────────┘
Querverweise:

Modifiziert: sharedDevices Array
Filtert nach: device.type, device.isOn, device.isLocked


RoomView.swift
Aufgabe: 3D Hausübersicht
┌─────────────────────────────────────────┐
│ Komponenten:                             │
│ • header - Titel + Close Button         │
│ • roomTemperatureGauge - Temp-Anzeige   │
│ • housePlan - 8 Raum-Buttons            │
│                                          │
│ 3D-Modelle (Path-based):                 │
│ • Wohnzimmer: Sofa, Teppich             │
│ • Schlafzimmer: Bett, Kissen            │
│ • Küche: Küchenzeile, Kühlschrank       │
│ • Kinderzimmer: Teppich, Schreibtisch   │
│ • Bad: Badewanne, Waschbecken           │
│ • Flur: Haustür, Garderobe              │
│ • HWR: Waschmaschine, Trockner          │
│ • Garten: Zaun, Pflanzen                │
│                                          │
│ Features:                                │
│ • Aktiv-Count Badge pro Raum            │
│ • Device Icons mit Glow-Effekt          │
│ • Raum-Temperatur Gauge                 │
│                                          │
│ Nutzt:                                   │
│ → @Binding devices (read-only)          │
│ → @Binding selectedRoom (schreibend)    │
│ → deviceIcon() Helper                   │
└─────────────────────────────────────────┘
Querverweise:

Angezeigt von: SmartHomeView (bei showRooms = true)
Filtert: devices.filter { $0.room == selectedRoom }
Icons: device.type.iconName


6️⃣ Preview Helper
DesignSystemPreview.swift
Aufgabe: Design-System Showcase
┌─────────────────────────────────────────┐
│ Zeigt:                                   │
│ • Alle Farben (Teal, Purple, Coral...)  │
│ • Alle Gradienten (7 Stück)             │
│ • Typography-Größen                     │
│                                          │
│ Zweck:                                   │
│ • Design-Dokumentation                  │
│ • Visuelle Referenz                     │
│ • Schnelle Design-Checks                │
└─────────────────────────────────────────┘

🔄 Querverweise & Datenfluss
Device Management Flow
SmartHomeApp (creates devices array)
    │
    ├─► SmartHomeView (@Binding sharedDevices)
    │       │
    │       ├─► SmartDeviceView (einzelnes device)
    │       │       └─► Nutzer ändert device.isOn
    │       │
    │       └─► updateValues() 
    │               └─► stats.powerUsage = ... (schreibt)
    │
    ├─► StatusCheckView (@Binding devices)
    │       └─► Schnellaktionen (modifiziert devices)
    │
    └─► RoomView (devices: read-only)
            └─► Visualisierung only
Statistics Flow
SmartHomeApp (creates StatisticManager)
    │
    ├─► .environmentObject(stats) ◄─── Injection
    │
    ├─► SmartHomeView
    │       └─► schreibt: stats.powerUsage
    │                     stats.waterUsage
    │                     stats.heatingUsage
    │
    ├─► StatistikView
    │       └─► liest: stats.solarPower
    │                  stats.currentAutarkieLevel
    │                  stats.solarData (Chart)
    │       └─► steuert: stats.toggleAcceleratedMode()
    │
    └─► KostenBilanzView
            └─► liest: stats.tagesKosten
                       stats.tagesEinnahmen
                       stats.stromPreis
            └─► steuert: stats.startKostenbilanzTimer()
Design System Flow
DesignSystem.swift
    │
    ├─► Color Extensions
    │       └─► genutzt in allen Views
    │
    ├─► LinearGradient Extensions
    │       └─► stromGradient, solarGradient, etc.
    │
    ├─► AppTypography
    │       └─► konsistente Font-Größen
    │
    ├─► AppSpacing
    │       └─► konsistente Abstände
    │
    └─► AppCard Komponente
            └─► .appCard() Modifier in allen Views

📊 Datenfluss-Diagramm
┌─────────────────────────────────────────────────────────┐
│                    USER INTERACTION                      │
└───────────┬─────────────────────────────────────────────┘
            │
            ▼
┌────────────────────────────────────────────────────────┐
│ SmartHomeView: User schaltet Gerät ein                │
│   device.isOn = true                                   │
└───────────┬────────────────────────────────────────────┘
            │
            ▼
┌────────────────────────────────────────────────────────┐
│ SmartHomeView.updateValues() (Timer: alle 2 Sek)      │
│   → Berechnet: powerUsage = Σ device.powerUsage       │
│   → Schreibt: stats.powerUsage = ...                  │
│               stats.waterUsage = ...                   │
│               stats.heatingUsage = ...                 │
└───────────┬────────────────────────────────────────────┘
            │
            ▼
┌────────────────────────────────────────────────────────┐
│ StatisticManager.updateSimulation() (alle 2 Sek)      │
│   → simulateSolarPower() - Tagesverlauf               │
│   → updateAutarkieSpeicher() - Solar vs Verbrauch     │
│   → updateCosts() - Kosten berechnen                  │
│   → appendChartData() - Charts aktualisieren          │
└───────────┬────────────────────────────────────────────┘
            │
            ├──────────────────┬──────────────────┐
            ▼                  ▼                  ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│ StatistikView    │  │ KostenBilanzView │  │ SmartHomeView    │
│ (Charts update)  │  │ (Kosten update)  │  │ (Cards update)   │
└──────────────────┘  └──────────────────┘  └──────────────────┘

✅ Aufgabenstellungen pro Datei
🎯 SmartHomeApp.swift
Hauptaufgabe: App-Struktur und Dependency Injection

 TabView mit 4 Tabs initialisieren
 StatisticManager als @StateObject erstellen
 devices Array an alle Views via @Binding weitergeben
 .environmentObject(stats) an alle Tabs injizieren


🎨 DesignSystem.swift
Hauptaufgabe: Zentrale Design-Definitionen

 4 Hauptfarben definieren (Teal, Purple, Coral, Mint)
 7 Gradienten für verschiedene Energietypen
 Typography-System mit 11 Größen
 Spacing-System (xs bis xxxl)
 Wiederverwendbare AppCard-Komponente

Wichtig: Jede Design-Änderung hier wirkt sich auf die gesamte App aus!

📦 SmartDeviceModel.swift
Hauptaufgabe: Geräte-Datenstruktur

 11 DeviceTypes definieren mit Icons
 SmartDevice Struct mit allen Properties
 updateStatus() für Verbrauchs-Berechnung
 Accessibility-Labels für alle Typen

Gerätetypen:

Light - Beleuchtung
Thermostat - Heizungssteuerung
Lock - Türschlösser
Camera - Überwachung
Speaker - Audio/Lüftung
PlantSensor - Pflanzensensor
WaterValve - Bewässerung
GameConsole - Gaming
RoboVacuum - Saugroboter
HouseholdAppliances - Waschmaschine, Kühlschrank
Entertainment - TV, Beamer


📊 StatisticManager.swift
Hauptaufgabe: Energiedaten-Verwaltung und Simulation

 Timer-basierte Simulation (alle 2 Sek)
 Solare Tagesverlauf simulieren (6-19 Uhr)
 Autarkie-Speicher berechnen (Solar → Speicher → Netz)
 Kosten berechnen (nur wenn nötig kaufen)
 Einspeisung berechnen (wenn Speicher voll)
 Chart-Daten sammeln (max 50 Punkte)
 144x Beschleunigung optional

Formeln:
Speicher-Logik:
1. Wenn Solar ≥ Verbrauch → Überschuss in Speicher oder Einspeisung
2. Wenn Solar < Verbrauch → Erst Speicher nutzen, dann kaufen
3. Speicher-Laderate: 40% des Überschusses
4. Einspeisung: 0.50 €/kWh
5. Stromeinkauf: 0.35 €/kWh

🏠 SmartHomeView.swift
Hauptaufgabe: Geräte-Verwaltung und Steuerung

 Device-Array verwalten (@Binding)
 Raum-Filter implementieren
 Grid/List Ansicht umschaltbar
 Neue Geräte hinzufügen
 Timer: Verbrauch alle 2 Sek aktualisieren
 Bewässerungsautomatik (Pflanzen < 35% → Wasser an)
 RoboVac Akku-Management
 3D Hausübersicht anzeigen
 "Haustür öffnet" → Heizungen auf Komforttemperatur

Besondere Logik:
swift// Bewässerung pro Raum
- Pflanze < 35% → WaterValve on
- Pflanze ≥ 100% → WaterValve off

// RoboVac
- isOn → battery -= 0.05 pro Tick
- battery < 5% → isOn = false, aufladen
- !isOn && battery < 100% → laden

🎛️ SmartDeviceView.swift
Hauptaufgabe: Einzelgerät-Darstellung

 Icon mit Glow-Effekt (aktiv = hell)
 Typ-spezifische Steuerung
 Gradient je nach Status
 Accessibility für alle Controls
 Verbrauch live anzeigen

Pro Gerätetyp:
Light/Camera/Speaker:    Toggle + Watt
Thermostat:              Toggle + Temp-Slider + Watt
Lock:                    Verriegeln/Öffnen Button
PlantSensor:             Moisture + Light ProgressViews
WaterValve:              Start/Stop Button
RoboVacuum:              Start/Pause + Battery Bar
HouseholdAppliances:     Toggle + Watt

📈 StatistikView.swift
Hauptaufgabe: Energie-Visualisierung

 Simulierte Zeit anzeigen (Uhr + Tag)
 Play/Pause für Beschleunigung
 4 Info-Cards (Solar, Strom, Heizung, Wasser)
 Speicher-Status mit Slider
 4 Live-Charts mit unterschiedlichen Y-Achsen

Chart-Bereiche:
Solar:   0 - 35.000 W
Strom:   0 - 800 W
Heizung: 0 - 150 kW
Wasser:  0 - 60 L

💰 KostenBilanzView.swift
Hauptaufgabe: Wirtschaftlichkeit anzeigen

 3 Tab-Ansichten (Tag, Autarkie, Einnahmen)
 Kostenverteilung Pie-Chart
 "100% Autark" wenn keine Kosten
 Einnahmen durch Einspeisung berechnen
 Detaillierte Aufschlüsselung
 Zeitraum-Picker (Tag/Woche/Monat/Jahr)
 Simulierte Zeit anzeigen + Play/Pause

Berechnungen:
Strom-Kosten:
  Wenn Solar + Speicher ≥ Bedarf → 0 €
  Sonst: (Bedarf - Solar - Speicher) × 0.35 €/kWh

Einnahmen:
  Wenn Speicher voll → Überschuss × 0.50 €/kWh

✅ StatusCheckView.swift
Hauptaufgabe: Schnellübersicht und Batch-Actions

 3 Quick-Action Buttons
 Aktive Geräte filtern
 Offene Türen anzeigen
 Laufende Lichter/Heizungen
 Live-Count pro Kategorie

Quick Actions:
Verlassen:
  - Alle Geräte aus (außer Kühlschrank, Kameras)
  - Alle Türen zu
  - Heizungen auf 15°C

Türen zu:
  - Alle locks → isLocked = true

Lichter aus:
  - Alle lights → isOn = false

🏘️ RoomView.swift
Hauptaufgabe: 3D Haus-Visualisierung

 8 Räume als Path-basierte 3D-Modelle
 Device-Icons positionieren
 Aktiv-Count Badge pro Raum
 Raum-Temperatur Gauge
 Tap → Raum wechseln in SmartHomeView

3D-Elemente:
Jedes Zimmer hat:
- Boden (Trapez-Path)
- Wände (Trapez-Paths)
- Möbel (Rechtecke/Kreise)
- Device-Icons an festen Positionen

🔧 Wichtige Code-Patterns
1. Design System Verwendung
swift// ✅ Richtig
VStack(spacing: AppSpacing.lg) {
    Text("Titel")
        .font(AppTypography.headline)
}
.appCard(gradient: LinearGradient.primaryGradient)

// ❌ Falsch
VStack(spacing: 16) {  // Hardcoded
    Text("Titel")
        .font(.headline)  // Nicht vom System
}
2. EnvironmentObject korrekt nutzen
swift// In SmartHomeApp
@StateObject private var stats = StatisticManager()
...
.environmentObject(stats)

// In View
@EnvironmentObject var stats: StatisticManager
3. Binding sicher verwenden
swift// Array-Zugriff absichern
if let index = devices.firstIndex(where: { $0.id == device.id }) {
    SmartDeviceView(device: $devices[index])
}
4. onChange iOS 18 Syntax
swift// ✅ iOS 18
.onChange(of: value) { newValue in
    // Nutze newValue
}

// ❌ Alt (iOS 16)
.onChange(of: value) { oldValue, newValue in }

🎓 Lernziele
Nach dem Studium dieser Dokumentation solltest du verstehen:

✅ MVVM Pattern: Model (SmartDevice) - View (alle Views) - ViewModel (StatisticManager)
✅ State Management: @State, @Binding, @StateObject, @EnvironmentObject
✅ Timer-basierte Updates: Combine Publisher für regelmäßige Updates
✅ Design System: Zentrale Token für konsistentes UI
✅ SwiftUI Charts: LineMark, SectorMark für Visualisierung
✅ Accessibility: Labels, Traits, kombinierte Elemente
✅ Custom Components: Wiederverwendbare View-Komponenten


📝 Checkliste für neue Features
Wenn du ein neues Feature hinzufügen willst:

 Braucht es ein neues Model? → SmartDeviceModel.swift
 Braucht es neue Berechnungen? → StatisticManager.swift
 Braucht es neue UI? → Neue View oder bestehende erweitern
 Nutzt es Design-Tokens? → DesignSystem.swift prüfen
 Braucht es neue Farben/Gradienten? → DesignSystem erweitern
 Ist es Accessibility-freundlich? → Labels hinzufügen
 Funktioniert es mit Binding/EnvironmentObject? → Datenfluss prüfen


🐛 Häufige Fehler vermeiden

Index out of bounds: Immer .firstIndex(where:) nutzen
Type Mismatch: Nicht Color und LinearGradient mischen
onChange deprecated: iOS 18 Syntax nutzen
Hardcoded Werte: Immer DesignSystem nutzen
Fehlende Accessibility: Alle interaktiven Elemente labeln


Version: 1.0
Zuletzt aktualisiert: 2025
iOS Version: 18.5+
Swift Version: 5.9+

import SwiftUI

@main struct MolarMassBenchApp: App {
    @State private var store = Store()
    @State private var tab = UserDefaults.standard.integer(forKey: "tab")   // "-tab 2" at launch opens a tab
    var body: some Scene {
        WindowGroup {
            TabView(selection: $tab) {
                FormulaView().tabItem { Label("Formula", systemImage: "scalemass") }.tag(0)
                ElectrolyteView().tabItem { Label("Electrolyte", systemImage: "battery.100") }.tag(1)
                ReagentsView().tabItem { Label("Reagents", systemImage: "list.bullet.rectangle") }.tag(2)
                CompoundsView().tabItem { Label("Compounds", systemImage: "books.vertical") }.tag(3)
            }
            .environment(store)
        }
    }
}

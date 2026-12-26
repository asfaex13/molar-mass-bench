import SwiftUI

struct FormulaView: View {
    @Environment(Store.self) private var store
    var body: some View {
        @Bindable var store = store
        let result = store.resolve(store.s.formula)
        let c = try? result.get()
        NavigationStack {
            Form {
                Section { FormulaField(title: "Formula or name", text: $store.s.formula).font(.title2) }
                Section {
                    switch result {
                    case .success(let c): header(c)
                    case .failure(let e): ErrorRow(text: e.localizedDescription)
                    }
                }
                if let c {
                    Section("Composition") {
                        ForEach(c.composition, id: \.symbol) { e in
                            LabeledContent { Text(String(format: "%.2f wt%%", e.percent)).monospacedDigit() } label: {
                                Text(e.symbol).bold() + Text("  × " + String(format: "%g", e.count)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section {
                    NumberRow(title: "Mass weighed (g)", text: Binding(get: { store.s.mass }, set: { if $0 != store.s.mass { store.s.byMass = true; store.s.mass = $0; store.link() } }))
                    NumberRow(title: "Amount (mmol)", text: Binding(get: { store.s.mmol }, set: { if $0 != store.s.mmol { store.s.byMass = false; store.s.mmol = $0; store.link() } }))
                    NumberRow(title: "Purity (wt%)", text: $store.s.purity)
                } header: { Text("Mass and moles") } footer: { Text("Edit mass or amount; the other follows. For a polymer, moles are moles of repeat unit.") }
                Section("Solution") {
                    NumberRow(title: "Concentration (mol/L)", text: $store.s.conc)
                    NumberRow(title: "Final volume (mL)", text: $store.s.volume)
                    ResultRow(title: "Weigh", value: solution(c).map { Chem.format($0) + " g" } ?? "–")
                }
                Section("Theoretical capacity") {
                    NumberRow(title: "Electrons per formula unit", text: $store.s.electrons)
                    ResultRow(title: "Capacity", value: capacity(c).map { String(format: "%.1f mAh/g", $0) } ?? "–")
                }
            }
            .navigationTitle("Molar mass").doneButton()
            .onChange(of: store.s.formula) { store.link() }
            .onChange(of: store.s.purity) { store.link() }
        }
    }

    private func header(_ c: Compound) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(formulaText(c.formula)).font(.title3)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.3f", c.mass)).font(.system(size: 52, weight: .bold)).monospacedDigit().minimumScaleFactor(0.5).lineLimit(1)
                Text("g/mol").font(.title3)
            }
            ShareBar(shares: c.composition.map { ($0.symbol, $0.percent) }, color: .white, text: .band).frame(height: 72)
            if !c.note.isEmpty { Text(c.note).font(.footnote) }
        }
        .foregroundStyle(.white).padding(.vertical, 8).listRowBackground(Color.band)
    }
    private func solution(_ c: Compound?) -> Double? {
        guard let c, let m = Chem.positive(store.s.conc), let v = Chem.positive(store.s.volume), let p = Chem.fraction(store.s.purity) else { return nil }
        return m * v / 1000 * c.mass / p
    }
    private func capacity(_ c: Compound?) -> Double? {
        guard let c, let n = Chem.positive(store.s.electrons) else { return nil }
        return Chem.capacity(electrons: n, mass: c.mass)
    }
}

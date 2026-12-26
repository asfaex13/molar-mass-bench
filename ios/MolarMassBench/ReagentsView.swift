import SwiftUI

struct ReagentsView: View {
    @Environment(Store.self) private var store
    var body: some View {
        @Bindable var store = store
        let amounts = ReagentAmount.table(store.s.reagents, scale: store.s.scale, saved: store.s.saved)
        let byID = Dictionary(uniqueKeysWithValues: zip(store.s.reagents.map(\.id), amounts))
        let theory = yield(amounts.first)
        NavigationStack {
            Form {
                Section {
                    NumberRow(title: "First reagent, weighed (g)", text: $store.s.scale)
                } footer: { Text("The first reagent sets the scale. The amounts already loaded are placeholders, not a procedure.") }
                Section {
                    ForEach($store.s.reagents) { $r in
                        NavigationLink { ReagentEditor(reagent: $r) } label: { row(r, byID[r.id]) }
                    }
                    .onDelete { store.s.reagents.remove(atOffsets: $0) }
                    .onMove { store.s.reagents.move(fromOffsets: $0, toOffset: $1) }
                    Button("Add a reagent", systemImage: "plus") { store.s.reagents.append(Reagent()) }
                } header: { Text("Reagents") } footer: { Text("Tap a reagent to edit it. Use Edit to reorder or delete.") }
                Section {
                    FormulaField(title: "Product", text: $store.s.product)
                    NumberRow(title: "Mol per mol reagent 1", text: $store.s.productRatio)
                    NumberRow(title: "Mass obtained (g)", text: $store.s.obtained)
                    ResultRow(title: "Theoretical yield", value: theory.map { Chem.format($0) + " g" } ?? "–")
                    if let theory, let got = Chem.number(store.s.obtained) { ResultRow(title: "Yield", value: String(format: "%.1f%%", got / theory * 100)) }
                } header: { Text("Product yield") } footer: { Text("Takes the first reagent as limiting. For a doped polymer, include the counter-ion in the formula.") }
            }
            .navigationTitle("Reagent table").doneButton()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) { ShareLink(item: text(amounts)) }
            }
        }
    }

    private func row(_ r: Reagent, _ a: ReagentAmount?) -> some View {
        LabeledContent {
            VStack(alignment: .trailing) {
                Text(a?.grams.map { Chem.format($0) + " g" } ?? "–").font(.title3.bold()).foregroundStyle(.tint)
                if let v = a?.mL { Text(Chem.format(v) + " mL").font(.subheadline) }
            }.monospacedDigit()
        } label: {
            Text(r.name.isEmpty ? "New reagent" : r.name)
            Text(a?.molarMass == nil ? "Unknown formula" : "\(r.equiv) equiv, \(Chem.format(a?.mmol)) mmol")
        }
    }
    private func yield(_ first: ReagentAmount?) -> Double? {
        guard let q = first?.mmol, let k = Chem.positive(store.s.productRatio), let p = try? store.resolve(store.s.product).get() else { return nil }
        return q / 1000 * k * p.mass
    }
    private func text(_ a: [ReagentAmount]) -> String {
        (["Reagent\tEquiv.\tPurity (wt%)\tg/mol\tmmol\tWeigh (g)\tVolume (mL)"] + zip(store.s.reagents, a).map { r, x in
            [r.name, r.equiv, r.purity, Chem.format(x.molarMass, 6), Chem.format(x.mmol), Chem.format(x.grams), Chem.format(x.mL)].joined(separator: "\t")
        }).joined(separator: "\n")
    }
}

struct ReagentEditor: View {
    @Environment(Store.self) private var store
    @Binding var reagent: Reagent
    var body: some View {
        Form {
            Section {
                FormulaField(title: "Name or formula", text: $reagent.name)
                switch store.resolve(reagent.name) {
                case .success(let c): LabeledContent("Molar mass", value: String(format: "%.3f g/mol", c.mass))
                case .failure(let e): ErrorRow(text: e.localizedDescription)
                }
            }
            Section {
                NumberRow(title: "Equivalents", text: $reagent.equiv)
                NumberRow(title: "Purity (wt%)", text: $reagent.purity)
                NumberRow(title: "Density (g/mL), optional", text: $reagent.density)
            } footer: { Text("For an aqueous reagent, enter its wt% as purity and the density of the solution.") }
        }
        .navigationTitle(reagent.name.isEmpty ? "New reagent" : reagent.name).navigationBarTitleDisplayMode(.inline).doneButton()
    }
}

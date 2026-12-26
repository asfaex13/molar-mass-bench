import SwiftUI

struct ElectrolyteView: View {
    @Environment(Store.self) private var store
    var body: some View {
        @Bindable var store = store
        let batch = Result { try Batch(byFilm: store.s.byFilm, basis: store.s.basis, ratio: store.s.ratio, salt: store.s.salt,
                                       purity: store.s.saltPurity, fillers: store.s.fillers, saved: store.s.saved) }
        NavigationStack {
            Form {
                switch batch {
                case .success(let b): results(b)
                case .failure(let e): Section { ErrorRow(text: e.localizedDescription) }
                }
                Section {
                    Picker("Batch set by", selection: $store.s.byFilm) { Text("PEO mass").tag(false); Text("Film mass").tag(true) }.pickerStyle(.segmented)
                    NumberRow(title: store.s.byFilm ? "Total film mass (g)" : "PEO mass (g)", text: $store.s.basis)
                    NumberRow(title: "EO:Li ratio", text: $store.s.ratio)
                    FormulaField(title: "Lithium salt", text: $store.s.salt)
                    NumberRow(title: "Salt purity (wt%)", text: $store.s.saltPurity)
                } header: { Text("PEO and salt") } footer: { Text("EO:Li counts ether oxygens per Li. PEO end groups are ignored.") }
                Section {
                    ForEach($store.s.fillers) { $f in
                        VStack { FormulaField(title: "Name or formula", text: $f.name); NumberRow(title: "wt% of film", text: $f.percent) }
                    }
                    .onDelete { store.s.fillers.remove(atOffsets: $0) }
                    Button("Add a filler", systemImage: "plus") { store.s.fillers.append(Filler()) }
                } header: { Text("Fillers and additives") } footer: { Text("Filler wt% is of the whole dry film. Swipe a filler left to delete it.") }
            }
            .navigationTitle("Electrolyte batch").doneButton()
            .toolbar { if let b = try? batch.get() { ShareLink(item: text(b)) } }
        }
    }

    @ViewBuilder private func results(_ b: Batch) -> some View {
        Section {
            ShareBar(shares: b.parts.map { ($0.name, $0.percent) }, color: .band, text: .white).frame(height: 52).listRowInsets(EdgeInsets())
            ForEach(b.parts) { p in
                LabeledContent {
                    Text(Chem.format(p.weigh) + " g").font(.title3.bold()).monospacedDigit().foregroundStyle(.tint)
                } label: {
                    Text(p.name)
                    Text(String(format: "%.2f wt%%", p.percent) + (p.mmol.map { ", \(Chem.format($0)) mmol \(p.unit)" } ?? "")).monospacedDigit()
                }
            }
        } header: { Text("Weigh out") } footer: {
            Text("Film total \(Chem.format(b.total)) g. Li content \(String(format: "%.3f", b.lithiumPercent)) wt% of film, \(String(format: "%.3f", b.molality)) mol per kg PEO.")
        }
    }
    private func text(_ b: Batch) -> String {
        (["EO:Li\t\(store.s.ratio)", "Component\tWeigh (g)\twt% of film\tmmol"]
            + b.parts.map { "\($0.name)\t\(Chem.format($0.weigh))\t\(String(format: "%.2f", $0.percent))\t\(Chem.format($0.mmol))" }).joined(separator: "\n")
    }
}

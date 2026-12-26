import SwiftUI

struct CompoundsView: View {
    @Environment(Store.self) private var store
    @State private var name = ""
    @State private var formula = ""
    @State private var problem = ""
    @State private var confirmReset = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name).autocorrectionDisabled()
                    TextField("Formula", text: $formula).textInputAutocapitalization(.never).autocorrectionDisabled()
                    if !problem.isEmpty { ErrorRow(text: problem) }
                    Button("Save compound", action: save)
                } header: { Text("Add a compound") } footer: { Text("Saved names work in every formula field and stay on this device.") }
                if !store.s.saved.isEmpty {
                    let names = store.s.saved.keys.sorted()
                    Section("Yours") {
                        ForEach(names, id: \.self) { line($0, store.s.saved[$0] ?? "") }
                            .onDelete { for i in $0 { store.s.saved[names[i]] = nil }; store.link() }
                    }
                }
                Section("Built in") { ForEach(Chem.library, id: \.name) { line($0.name, $0.formula) } }
                Section {
                    Button("Restore example values", role: .destructive) { confirmReset = true }
                        .confirmationDialog("Replace the values on every tab with the examples? Your compounds are kept.", isPresented: $confirmReset, titleVisibility: .visible) {
                            Button("Restore examples", role: .destructive) { store.restoreExamples() }
                        }
                } footer: {
                    Text("Atomic weights: IUPAC 2021 conventional values. Elements without a stable isotope use the mass number of the longest-lived one. Li is 6.94; commercial lithium depleted in lithium-6 can reach 6.997. PPy is the undoped unit. PA is phytic acid.")
                }
            }
            .navigationTitle("Compounds").doneButton()
        }
    }
    private func line(_ n: String, _ f: String) -> some View {
        LabeledContent {
            Text((try? Chem.parse(f)).map { String(format: "%.3f", $0.mass) } ?? "–").monospacedDigit()
        } label: { Text(n); Text(formulaText(f, subscripts: .caption2)) }
    }
    private func save() {
        let n = name.trimmingCharacters(in: .whitespaces)
        do {
            guard !n.isEmpty else { throw ChemError("Enter a name.") }
            guard Chem.weights[n] == nil else { throw ChemError("That name is an element symbol. Choose another.") }
            store.s.saved[n] = try Chem.resolve(formula, saved: store.s.saved).formula
            store.link(); name = ""; formula = ""; problem = ""
        } catch { problem = error.localizedDescription }
    }
}

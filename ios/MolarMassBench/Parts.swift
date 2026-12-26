import SwiftUI

extension Color { static let band = Color(red: 0.72, green: 0.06, blue: 0.18) }

struct NumberRow: View {
    let title: String
    @Binding var text: String
    var body: some View {
        LabeledContent {
            TextField("0", text: $text).keyboardType(.decimalPad).multilineTextAlignment(.trailing).monospacedDigit()
                .frame(minWidth: 60, idealWidth: 90, maxWidth: 110)
                .accessibilityLabel(title)
        } label: { Text(title).fixedSize(horizontal: false, vertical: true) }
    }
}

/// A formula field with a menu of known and saved names.
struct FormulaField: View {
    @Environment(Store.self) private var store
    let title: String
    @Binding var text: String
    var body: some View {
        HStack {
            TextField(title, text: $text).textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.done)
            Menu {
                ForEach(store.s.saved.keys.sorted(), id: \.self) { n in Button(n) { text = n } }
                Divider()
                ForEach(Chem.library, id: \.name) { c in Button(c.name) { text = c.name } }
            } label: { Image(systemName: "chevron.up.chevron.down").frame(width: 44, height: 32) }
            .accessibilityLabel("Choose a compound")
        }
    }
}

struct ResultRow: View {
    let title: String, value: String
    var body: some View {
        LabeledContent(title) { Text(value).font(.title3.bold()).monospacedDigit().foregroundStyle(.tint) }
    }
}

struct ErrorRow: View {
    let text: String
    var body: some View { Label(text, systemImage: "exclamationmark.triangle").foregroundStyle(.red) }
}

/// Mass shares as adjoining blocks.
struct ShareBar: View {
    let shares: [(label: String, percent: Double)]
    let color: Color, text: Color
    var body: some View {
        GeometryReader { g in
            let room = max(0, g.size.width - CGFloat(max(0, shares.count - 1)) * 2)
            HStack(spacing: 2) {
                ForEach(Array(shares.enumerated()), id: \.offset) { i, s in
                    let w = room * s.percent / 100
                    Rectangle().fill(color.opacity(1 - Double(min(i, 5)) * 0.1)).frame(width: w)
                        .overlay(alignment: .topLeading) {
                            if w > CGFloat(s.label.count) * 11 + 10 { Text(s.label).font(.headline).foregroundStyle(text).padding(6).lineLimit(1) }
                        }
                }
            }
        }
        .accessibilityHidden(true)
    }
}

func formulaText(_ f: String, subscripts: Font = .callout) -> AttributedString {
    var out = AttributedString(), prev: Character = "·", sub = false
    for c in f {
        let digit = c == "." || c.isNumber
        sub = digit && (sub || prev.isLetter || ")]}".contains(prev))
        var a = AttributedString(String(c))
        if sub { a.font = subscripts; a.baselineOffset = -4 }
        out += a; prev = c
    }
    return out
}

extension View {
    /// The decimal pad has no return key, so every form gets a Done button.
    func doneButton() -> some View {
        scrollDismissesKeyboard(.interactively).toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            }
        }
    }
}

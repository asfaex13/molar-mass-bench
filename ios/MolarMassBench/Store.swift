import SwiftUI

struct SavedState: Codable {
    var formula = "LiTFSI", mass = "1.000", mmol = "", byMass = true, purity = "100"
    var conc = "1", volume = "10", electrons = "1"
    var byFilm = false, basis = "1.000", ratio = "18", salt = "LiTFSI", saltPurity = "100"
    var fillers = [Filler(name: "PPy", percent: "5"), Filler(name: "β-Cyclodextrin", percent: "5")]
    var scale = "0.500"
    var reagents = [Reagent(name: "Pyrrole", purity: "98", density: "0.967"), Reagent(name: "APS", purity: "98"),
                    Reagent(name: "Phytic acid", equiv: "0.2", purity: "50", density: "1.43")]
    var product = "PPy", productRatio = "1", obtained = ""
    var saved: [String: String] = [:]
}

@Observable final class Store {
    private static let key = "bench-v1"
    var s: SavedState {
        didSet { if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: Self.key) } }
    }
    init() {
        s = UserDefaults.standard.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(SavedState.self, from: $0) } ?? SavedState()
        link()
    }
    func resolve(_ f: String) -> Result<Compound, Error> { Result { try Chem.resolve(f, saved: s.saved) } }

    /// Recomputes whichever of mass and mmol the user did not type last.
    func link() {
        let c = try? resolve(s.formula).get(), p = Chem.fraction(s.purity)
        if s.byMass {
            let v = c.flatMap { c in p.flatMap { p in Chem.number(s.mass).map { $0 * p / c.mass * 1000 } } }
            s.mmol = v.map { Chem.format($0) } ?? ""
        } else {
            let v = c.flatMap { c in p.flatMap { p in Chem.number(s.mmol).map { $0 / 1000 * c.mass / p } } }
            s.mass = v.map { Chem.format($0) } ?? ""
        }
    }
    func restoreExamples() { let keep = s.saved; s = SavedState(); s.saved = keep; link() }
}

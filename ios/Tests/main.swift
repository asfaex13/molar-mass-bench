import Foundation
var failures = 0
func near(_ a: Double?, _ b: Double, _ what: String, tol: Double = 1e-3) {
    if let a, abs(a - b) <= tol * max(1, abs(b)) { return }
    failures += 1; print("FAIL \(what): got \(String(describing: a)), expected \(b)")
}
func fails(_ f: String) { if let c = try? Chem.resolve(f) { failures += 1; print("FAIL \(f) should not parse, got \(c.mass)") } }
func mass(_ f: String) -> Double? { try? Chem.resolve(f).mass }

assert(Chem.weights.count == 119)
for (f, m) in [("LiTFSI", 287.073), ("litfsi", 287.073), ("LiFSI", 187.059), ("THF", 72.107), ("PA", 660.030), ("PEO", 44.053),
               ("β-Cyclodextrin", 1134.987), ("LFP", 157.755), ("LATP", 383.400), ("CuSO4.5H2O", 249.677), ("CaSO4.0.5H2O", 145.142),
               ("LiOH.H2O", 41.962), ("K4[Fe(CN)6]·3H2O", 422.390), ("SO4^2-", 96.056), ("H₂O", 18.015), ("CO", 28.010), ("Co", 58.933),
               ("C4H3Nn", 65.075), ("2H2O", 36.030), ("Li1.5Al0.5Ge1.5P3O12", 417.756)] { near(mass(f), m, f, tol: 1e-5) }
for f in ["", "SO42-", "Ca(OH", "Xx2", "n", "PO4)", "H2O·", "5", "C1.2.3", "()", "H0", "é", String(repeating: "(", count: 999)] { fails(f) }
for (n, f) in Chem.library where (try? Chem.parse(f)) == nil { failures += 1; print("FAIL library \(n)") }
near(Chem.capacity(electrons: 1, mass: mass("LFP")!), 169.9, "LFP capacity")
near(Chem.number("1,5"), 1.5, "decimal comma")
if Chem.number("-1") != nil || Chem.number("abc") != nil || Chem.fraction("101") != nil { failures += 1; print("FAIL number") }
if Chem.format(0.07566832) != "0.07567" || Chem.format(1134.98) != "1135" || Chem.format(nil) != "–" { failures += 1; print("FAIL format") }

let fill = [Filler(name: "PPy", percent: "5"), Filler(name: "β-Cyclodextrin", percent: "5")]
let a = try Batch(byFilm: false, basis: "1.000", ratio: "18", salt: "LiTFSI", purity: "100", fillers: fill, saved: [:])
near(a.total, 1.51337, "film total"); near(a.parts[1].weigh, 0.36203, "LiTFSI"); near(a.parts[2].weigh, 0.0756683, "PPy"); near(a.molality, 1.26111, "molality")
let b = try Batch(byFilm: true, basis: "1", ratio: "18", salt: "LiTFSI", purity: "50", fillers: fill, saved: [:])
near(b.parts[0].weigh, 0.660778, "PEO by film"); near(b.parts[1].weigh, 2 * 0.239222, "impure salt"); near(b.parts.map(\.percent).reduce(0, +), 100, "percent sum")
if (try? Batch(byFilm: false, basis: "1", ratio: "18", salt: "NaCl", purity: "100", fillers: [], saved: [:])) != nil { failures += 1; print("FAIL NaCl salt") }
let r = ReagentAmount.table([Reagent(name: "Pyrrole", purity: "98", density: "0.967"), Reagent(name: "APS", purity: "98"),
                             Reagent(name: "Phytic acid", equiv: "0.2", purity: "50", density: "1.43")], scale: "0.5", saved: [:])
near(r[0].mmol, 7.3035, "pyrrole mmol"); near(r[0].grams, 0.5, "pyrrole g"); near(r[0].mL, 0.51706, "pyrrole mL"); near(r[1].grams, 1.7006, "APS g"); near(r[2].grams, 1.92822, "phytic g")
print(failures == 0 ? "All chemistry checks passed" : "\(failures) failed"); exit(failures == 0 ? 0 : 1)

import Foundation

struct ChemError: LocalizedError {
    let text: String
    init(_ text: String) { self.text = text }
    var errorDescription: String? { text }
}

struct Compound {
    var formula: String
    var counts: [String: Double]
    var mass: Double            // g/mol
    var note = ""
    var isRepeatUnit: Bool { formula.hasSuffix("n") && note == Chem.repeatNote }
    /// Elements by falling mass share, in wt%.
    var composition: [(symbol: String, count: Double, percent: Double)] {
        counts.map { ($0.key, $0.value, $0.value * Chem.weights[$0.key]! / mass * 100) }
            .sorted { $0.2 != $1.2 ? $0.2 > $1.2 : $0.0 < $1.0 }
    }
}

enum Chem {
    static let repeatNote = "Per repeat unit."
    static let faraday = 96485.33212    // C/mol

    /// IUPAC 2021 conventional atomic weights; longest-lived mass number where no stable isotope exists.
    static let weights: [String: Double] = {
        let raw = "H 1.008 He 4.0026 Li 6.94 Be 9.0122 B 10.81 C 12.011 N 14.007 O 15.999 F 18.998 Ne 20.180 Na 22.990 Mg 24.305 Al 26.982 Si 28.085 P 30.974 S 32.06 Cl 35.45 Ar 39.95 K 39.098 Ca 40.078 Sc 44.956 Ti 47.867 V 50.942 Cr 51.996 Mn 54.938 Fe 55.845 Co 58.933 Ni 58.693 Cu 63.546 Zn 65.38 Ga 69.723 Ge 72.630 As 74.922 Se 78.971 Br 79.904 Kr 83.798 Rb 85.468 Sr 87.62 Y 88.906 Zr 91.224 Nb 92.906 Mo 95.95 Tc 97 Ru 101.07 Rh 102.91 Pd 106.42 Ag 107.87 Cd 112.41 In 114.82 Sn 118.71 Sb 121.76 Te 127.60 I 126.90 Xe 131.29 Cs 132.91 Ba 137.33 La 138.91 Ce 140.12 Pr 140.91 Nd 144.24 Pm 145 Sm 150.36 Eu 151.96 Gd 157.25 Tb 158.93 Dy 162.50 Ho 164.93 Er 167.26 Tm 168.93 Yb 173.05 Lu 174.97 Hf 178.49 Ta 180.95 W 183.84 Re 186.21 Os 190.23 Ir 192.22 Pt 195.08 Au 196.97 Hg 200.59 Tl 204.38 Pb 207.2 Bi 208.98 Po 209 At 210 Rn 222 Fr 223 Ra 226 Ac 227 Th 232.04 Pa 231.04 U 238.03 Np 237 Pu 244 Am 243 Cm 247 Bk 247 Cf 251 Es 252 Fm 257 Md 258 No 259 Lr 262 Rf 267 Db 268 Sg 269 Bh 270 Hs 269 Mt 277 Ds 281 Rg 282 Cn 285 Nh 286 Fl 290 Mc 290 Lv 293 Ts 294 Og 294 D 2.0141"
        let p = raw.split(separator: " ")
        return Dictionary(uniqueKeysWithValues: stride(from: 0, to: p.count, by: 2).map { (String(p[$0]), Double(p[$0 + 1])!) })
    }()

    static let library: [(name: String, formula: String)] = [
        ("LiTFSI", "LiN(SO2CF3)2"), ("LiFSI", "LiN(SO2F)2"), ("LiBOB", "LiB(C2O4)2"), ("LiDFOB", "LiBF2(C2O4)"),
        ("PEO", "(C2H4O)n"), ("PPy", "(C4H3N)n"), ("PVDF", "(C2H2F2)n"), ("Pyrrole", "C4H5N"),
        ("PA", "C6H18O24P6"), ("Phytic acid", "C6H18O24P6"),
        ("α-Cyclodextrin", "C36H60O30"), ("β-Cyclodextrin", "C42H70O35"), ("γ-Cyclodextrin", "C48H80O40"),
        ("LFP", "LiFePO4"), ("NMC811", "LiNi0.8Mn0.1Co0.1O2"), ("LLZO", "Li7La3Zr2O12"), ("LATP", "Li1.3Al0.3Ti1.7(PO4)3"),
        ("APS", "(NH4)2S2O8"), ("ACN", "CH3CN"), ("Acetonitrile", "CH3CN"), ("NMP", "C5H9NO"), ("DMF", "C3H7NO"),
        ("DMSO", "C2H6OS"), ("THF", "C4H8O"), ("Water", "H2O"), ("Methanol", "CH3OH"), ("Ethanol", "C2H5OH"),
    ]

    /// Names win over symbols, because LiFSI, THF and ACN also parse as elements.
    static func resolve(_ text: String, saved: [String: String] = [:]) throws -> Compound {
        let key = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let f = saved[key] ?? library.first(where: { $0.name == key })?.formula { return try parse(f) }
        do { return try parse(key) } catch {
            let low = key.lowercased()
            if let f = saved.first(where: { $0.key.lowercased() == low })?.value
                ?? library.first(where: { $0.name.lowercased() == low })?.formula { return try parse(f) }
            throw error
        }
    }

    /// Nested brackets, decimal counts, hydrates, ^charge and a trailing repeat index n.
    static func parse(_ source: String) throws -> Compound {
        var s = source.trimmingCharacters(in: .whitespacesAndNewlines)
        for (i, c) in "₀₁₂₃₄₅₆₇₈₉".enumerated() { s = s.replacingOccurrences(of: String(c), with: String(i)) }
        guard !s.isEmpty else { throw ChemError("Enter a formula.") }
        var note = ""
        if let r = s.range(of: #"\^[0-9]*[+\-−–]$"#, options: .regularExpression) {
            s.removeSubrange(r); note = "Electron mass is ignored for ions."
        } else if let c = s.last, "+-−–".contains(c) {
            throw ChemError("Write a charge with ^, such as NH4^+ or SO4^2-.")
        }
        s = s.components(separatedBy: .whitespacesAndNewlines).joined()
        // "CuSO4.5H2O" is a hydrate, not 4.5 oxygens.
        if let r = s.range(of: #"\.[0-9]*\.?[0-9]*H2O$"#, options: .regularExpression), r.lowerBound > s.startIndex,
           s[..<r.lowerBound].range(of: #"[A-Za-z)\]][0-9]*$"#, options: .regularExpression) != nil {
            let n = String(s[r].dropFirst().dropLast(3))
            s = String(s[..<r.lowerBound]) + "·" + n + "H2O"
            note = "Read as a hydrate: \(n.isEmpty ? "1" : n) H2O per formula unit."
        }
        for c in ["•", "*", "⋅", "∙"] { s = s.replacingOccurrences(of: c, with: "·") }

        var total: [String: Double] = [:]
        for part in s.split(separator: "·", omittingEmptySubsequences: false) {
            guard !part.isEmpty else { throw ChemError("Something is missing next to the hydrate dot.") }
            var p = Parser(Array(part))
            let lead = try p.number() ?? 1
            guard !p.atEnd else { throw ChemError("A number needs a formula after it.") }
            for (e, n) in try p.group(until: nil) { total[e, default: 0] += n * lead }
            if p.sawRepeat { note = repeatNote }
        }
        total = total.filter { $0.value > 0 }
        let mass = total.reduce(0) { $0 + $1.value * weights[$1.key]! }
        guard mass > 0, mass.isFinite else { throw ChemError("The formula has no atoms.") }
        return Compound(formula: s, counts: total, mass: mass, note: note)
    }

    private struct Parser {
        let c: [Character]; var i = 0; var sawRepeat = false; var depth = 0
        init(_ c: [Character]) { self.c = c }
        var atEnd: Bool { i >= c.count }

        mutating func number() throws -> Double? {
            let start = i
            while i < c.count, c[i] == "." || ("0"..."9").contains(c[i]) { i += 1 }
            guard i > start else { return nil }
            guard let v = Double(String(c[start..<i])) else { throw ChemError("“\(String(c[start..<i]))” is not a number.") }
            return v
        }
        mutating func count() throws -> Double {
            if let n = try number() { return n }
            if !atEnd, c[i] == "n", i == c.count - 1 { i += 1; sawRepeat = true }
            return 1
        }
        mutating func group(until close: Character?) throws -> [String: Double] {
            let pairs: [Character: Character] = ["(": ")", "[": "]", "{": "}"]
            depth += 1; defer { depth -= 1 }
            guard depth < 50 else { throw ChemError("Too many nested brackets.") }
            var out: [String: Double] = [:]
            while !atEnd {
                let ch = c[i]
                if let end = pairs[ch] {
                    let at = i + 1
                    i += 1
                    let inner = try group(until: end)
                    guard !atEnd, c[i] == end else { throw ChemError("Bracket \(ch) at position \(at) is not closed.") }
                    i += 1
                    let k = try count()
                    for (e, n) in inner { out[e, default: 0] += n * k }
                    continue
                }
                if ")]}".contains(ch) {
                    if ch == close { return out }
                    throw ChemError("Unexpected \(ch).")
                }
                var sym = String(ch)
                if ("A"..."Z").contains(ch), i + 1 < c.count, ("a"..."z").contains(c[i + 1]) { sym.append(c[i + 1]) }
                if Chem.weights[sym] == nil, sym.count == 2, sym.last == "n", i + 2 == c.count { sym = String(ch) }
                guard Chem.weights[sym] != nil else {
                    throw ChemError("“\(sym)” is not an element symbol. Capitals matter: Co is cobalt, CO is carbon monoxide.")
                }
                i += sym.count
                let k = try count()
                out[sym, default: 0] += k
            }
            return out
        }
    }

    /// Accepts a decimal point or a decimal comma. Returns nil for anything that is not a non-negative number.
    static func number(_ text: String) -> Double? {
        let t = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard t.range(of: #"^([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$"#, options: .regularExpression) != nil,
              let v = Double(t), v.isFinite else { return nil }
        return v
    }

    static func positive(_ text: String) -> Double? { number(text).flatMap { $0 > 0 ? $0 : nil } }
    static func fraction(_ percent: String) -> Double? { positive(percent).flatMap { $0 <= 100 ? $0 / 100 : nil } }

    /// Significant figures, plain notation over the range a balance covers.
    static func format(_ x: Double?, _ digits: Int = 4) -> String {
        guard let x, x.isFinite else { return "–" }
        if x == 0 { return "0" }
        if abs(x) >= 1e7 || abs(x) < 1e-4 { return String(format: "%.\(digits - 1)e", x) }
        return String(format: "%.\(max(0, digits - 1 - Int(floor(log10(abs(x))))))f", x)
    }

    static func capacity(electrons n: Double, mass: Double) -> Double { n * faraday / 3.6 / mass }
}

struct Filler: Codable, Identifiable, Equatable {
    var id = UUID(); var name = ""; var percent = "0"
}

struct Reagent: Codable, Identifiable, Equatable {
    var id = UUID(); var name = ""; var equiv = "1"; var purity = "100"; var density = ""
}

struct Batch {
    struct Part: Identifiable { var id: Int; var name: String; var weigh: Double; var percent: Double; var mmol: Double?; var unit = "" }
    var parts: [Part]; var total: Double; var lithiumPercent: Double; var molality: Double

    /// `basis` is the PEO mass, or the whole film mass when `byFilm` is true. Filler wt% is of the whole dry film.
    init(byFilm: Bool, basis: String, ratio: String, salt: String, purity: String, fillers: [Filler], saved: [String: String]) throws {
        guard let b = Chem.positive(basis), let r = Chem.positive(ratio) else { throw ChemError("Mass and EO:Li ratio must be above zero.") }
        guard let p = Chem.fraction(purity) else { throw ChemError("Salt purity must be above 0 and at most 100 wt%.") }
        let s: Compound
        do { s = try Chem.resolve(salt, saved: saved) } catch { throw ChemError("Salt: \(error.localizedDescription)") }
        guard let li = s.counts["Li"] else { throw ChemError("The salt formula has no lithium.") }
        var w = 0.0
        for f in fillers {
            guard let x = Chem.number(f.percent) else { throw ChemError("Enter a wt% for \(f.name.isEmpty ? "each filler" : f.name).") }
            w += x / 100
        }
        guard w < 1 else { throw ChemError("Fillers must total less than 100 wt%.") }
        let eo = try Chem.parse("(C2H4O)n").mass
        let k = s.mass / li / (r * eo)      // g pure salt per g PEO
        let peo = byFilm ? b * (1 - w) / (1 + k) : b
        let all = peo * (1 + k) / (1 - w)
        total = all
        molality = 1000 / (r * eo)
        lithiumPercent = peo / eo / r * Chem.weights["Li"]! / all * 100
        parts = [Part(id: 0, name: "PEO", weigh: peo, percent: peo / all * 100, mmol: peo / eo * 1000, unit: "EO units"),
                 Part(id: 1, name: salt, weigh: peo * k / p, percent: peo * k / all * 100, mmol: peo * k / s.mass * 1000)]
        for (i, f) in fillers.enumerated() {
            let pc = Chem.number(f.percent)!, m = all * pc / 100, g = try? Chem.resolve(f.name, saved: saved)
            parts.append(Part(id: i + 2, name: f.name.isEmpty ? "Filler" : f.name, weigh: m, percent: pc,
                              mmol: g.map { m / $0.mass * 1000 }, unit: g?.isRepeatUnit == true ? "repeat units" : ""))
        }
    }
}

struct ReagentAmount {
    var molarMass: Double?; var mmol: Double?; var grams: Double?; var mL: Double?

    /// The first reagent, at `scale` grams as weighed, fixes the amount of every other row.
    static func table(_ rows: [Reagent], scale: String, saved: [String: String]) -> [ReagentAmount] {
        var perEquiv: Double?
        return rows.enumerated().map { i, r in
            let m = (try? Chem.resolve(r.name, saved: saved))?.mass
            guard let m, let p = Chem.fraction(r.purity), let e = Chem.positive(r.equiv) else { return ReagentAmount(molarMass: m) }
            if i == 0 { perEquiv = Chem.positive(scale).map { $0 * p / m * 1000 / e } }
            guard let q = perEquiv else { return ReagentAmount(molarMass: m) }
            let g = q * e / 1000 * m / p
            return ReagentAmount(molarMass: m, mmol: q * e, grams: g, mL: Chem.positive(r.density).map { g / $0 })
        }
    }
}

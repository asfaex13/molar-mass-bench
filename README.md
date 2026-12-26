# Molar Mass Bench

A molar mass calculator that carries on to the weighing: solutions, PEO electrolyte batches and reagent tables. Runs in any browser, and as an iPhone app.

**[Open the web app](https://asfaex13.github.io/molar-mass-bench/)**

![The web app showing the molar mass and composition of LiTFSI](docs/screenshot.png)

## What it does

- **Molar mass and wt% composition** from a formula or an abbreviation such as LiTFSI, PEO, PPy, LFP or β-cyclodextrin
- **Mass, moles and purity**, solution make-up, and theoretical capacity in mAh/g
- **Electrolyte batches** from the EO:Li ratio, with any lithium salt and fillers by wt% of the dry film
- **Reagent tables** by equivalents, purity and density, with theoretical and percent yield
- **Your own compounds**, saved by name on your device

## Writing formulas

| Type | Example |
|---|---|
| Nested brackets | `K4[Fe(CN)6]` |
| Fractional stoichiometry | `Li1.3Al0.3Ti1.7(PO4)3` |
| Hydrate | `CuSO4·5H2O` or `CuSO4.5H2O` |
| Ion | `SO4^2-` |
| Polymer repeat unit | `(C2H4O)n` |

Capitals matter: `Co` is cobalt, `CO` is carbon monoxide. The formula in use is always shown, so check it after typing an abbreviation.

## Use it

- **Browser:** open the link above, or download `index.html` and open it. It works offline.
- **iPhone (iOS 17 or later):** not on the App Store yet. To build it, open `ios/MolarMassBench.xcodeproj` in Xcode 26, choose your team under Signing & Capabilities, and run.

Neither version has accounts, ads or tracking. What you type stays on your device.

## How it calculates

Atomic weights are IUPAC 2021 conventional values. Elements without a stable isotope use the mass number of the longest-lived one.

- **Salt per gram of PEO** = M(salt) / (Li per formula × EO:Li × 44.053)
- **Capacity** = nF / (3.6 M)

Limits to know about:

- Li is taken as 6.94. Commercial lithium depleted in lithium-6 can reach 6.997.
- PEO end groups are ignored.
- PPy is the undoped unit, C4H3N. Enter a doped formula for realistic yields.
- `PA` means phytic acid.
- The electron mass is ignored for ions.
- The amounts loaded at first start are examples, not a procedure.

Check a result by hand before you rely on it. If one looks wrong, [open an issue](https://github.com/asfaex13/molar-mass-bench/issues) with the formula and the value you expected.

## Development

The web app is the single file `index.html`, with no build step. The iPhone app's chemistry is in `ios/MolarMassBench/Chem.swift`; test it with:

```
cd ios
swiftc MolarMassBench/Chem.swift Tests/main.swift -o /tmp/checks && /tmp/checks
```

The two versions hold separate copies of the calculations, so change both together.

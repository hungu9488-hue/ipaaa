import SwiftUI
import UIKit

// MARK: - Periodic table

struct PeriodicModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var selected: Element?

    private var categoryKeys: [String] {
        ["ct_c0", "ct_c1", "ct_c2", "ct_c3", "ct_c4", "ct_c5", "ct_c6", "ct_c7", "ct_c8", "ct_c9"]
    }

    private func cellColor(_ e: Element) -> Color {
        let palette: [Color] = [Theme.green, Theme.violet, Theme.pink, Theme.amber,
                                Theme.blue, Theme.accent, Theme.green, Theme.blue,
                                Theme.violet, Theme.pink]
        return palette[min(max(0, e.category), palette.count - 1)]
    }

    private var grid: [[Element?]] {
        var rows: [[Element?]] = []
        for period in 1...7 {
            var row = [Element?](repeating: nil, count: 18)
            for e in Elements.all where e.period == period && e.group > 0 {
                let g = e.group - 1
                if g >= 0 && g < 18 { row[g] = e }
            }
            rows.append(row)
        }
        return rows
    }

    private var fBlock: [Element] {
        Elements.all.filter { $0.category == 8 || $0.category == 9 }
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_periodic"), tint: module.color) {
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 3) {
                    ForEach(grid.indices, id: \.self) { r in
                        HStack(spacing: 3) {
                            ForEach(grid[r].indices, id: \.self) { c in
                                if let e = grid[r][c] {
                                    cell(e, size: 30)
                                } else {
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(Color.clear)
                                        .frame(width: 30, height: 34)
                                }
                            }
                        }
                    }

                    HStack(spacing: 3) {
                        Spacer().frame(width: 6)
                        ForEach(fBlock) { e in
                            cell(e, size: 30)
                        }
                    }
                    .padding(.top, 6)
                }
                .padding(.vertical, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Hint(text: i18n.t("ct_hint"))

            if let e = selected {
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(e.symbol)
                                .font(.system(size: 32, weight: .heavy))
                                .foregroundColor(cellColor(e))
                            VStack(alignment: .leading) {
                                Text(e.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Theme.text)
                                Text(i18n.t(categoryKeys[min(9, max(0, e.category))]))
                                    .font(.system(size: 11))
                                    .foregroundColor(Theme.dim)
                            }
                            Spacer()
                            Text("Z = \(e.z)")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(Theme.dim)
                        }
                        HStack(spacing: 10) {
                            Readout(label: i18n.t("ct_mass"), value: Fmt.num(e.mass, 3), tint: Theme.text)
                            Readout(label: i18n.t("ct_group"), value: e.group > 0 ? "\(e.group)" : "—", tint: Theme.blue)
                            Readout(label: i18n.t("ct_period"), value: "\(e.period)", tint: Theme.amber)
                        }
                    }
                }
            }
        }
    }

    private func cell(_ e: Element, size: CGFloat) -> some View {
        Button {
            selected = e
        } label: {
            VStack(spacing: 1) {
                Text(e.symbol)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Theme.text)
                Text("\(e.z)")
                    .font(.system(size: 7))
                    .foregroundColor(Theme.text.opacity(0.7))
            }
            .frame(width: size, height: 34)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(cellColor(e).opacity(selected?.z == e.z ? 0.55 : 0.22))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(cellColor(e).opacity(0.6), lineWidth: 0.8)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Equation balancer

struct BalanceModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var input = "Fe + O2 -> Fe2O3"
    @State private var result: Balancer.Result?
    @State private var failed = false

    private var equationText: String {
        guard let r = result else { return "" }
        let left = zip(r.left, r.coefficients.prefix(r.left.count))
            .map { $0.1 == 1 ? $0.0 : "\($0.1)\($0.0)" }
            .joined(separator: " + ")
        let rightCoefs = r.coefficients.dropFirst(r.left.count)
        let right = zip(r.right, rightCoefs)
            .map { $0.1 == 1 ? $0.0 : "\($0.1)\($0.0)" }
            .joined(separator: " + ")
        return "\(left) → \(right)"
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_balance"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(i18n.t("bl_input"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    TextField("Fe + O2 -> Fe2O3", text: $input)
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                        .foregroundColor(Theme.text)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.bg))
                    Hint(text: i18n.t("bl_hint"))
                }
            }

            PillButton(title: i18n.t("bl_run"), tint: module.color) { run() }

            if failed {
                EmptyNote(text: i18n.t("bl_nosol"))
            }

            if result != nil {
                Panel {
                    Text(equationText)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(module.color)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let r = result, r.masses.count == r.coefficients.count {
                    Panel {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(i18n.t("bl_molar"))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Theme.dim)
                            ForEach(r.masses.indices, id: \.self) { i in
                                HStack {
                                    Text(i < r.left.count ? r.left[i] : r.right[i - r.left.count])
                                        .font(.system(size: 13, design: .monospaced))
                                        .foregroundColor(Theme.text)
                                    Spacer()
                                    Text("\(Fmt.num(r.masses[i], 2)) g/mol")
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundColor(Theme.dim)
                                }
                            }
                        }
                    }
                }
            }
        }
        .onAppear { run() }
    }

    private func run() {
        if let r = Balancer.balance(input) {
            result = r
            failed = false
        } else {
            result = nil
            failed = true
        }
    }
}

// MARK: - Chemistry calculator

struct ChemCalcModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var formula = "H2O"
    @State private var mass = "18"
    @State private var volume = "1"
    @State private var mode = 0
    @State private var phValue = "7"

    private let modes = ["cc_molar", "cc_moles", "cc_dilution", "cc_gas", "cc_ph", "cc_comp"]

    private var molarMass: Double? { FormulaParser.molarMass(formula) }

    private var moles: Double? {
        guard let m = molarMass, let grams = Double(mass.replacingOccurrences(of: ",", with: ".")) else { return nil }
        return m > 0 ? grams / m : nil
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_chemcalc"), tint: module.color) {
            Panel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(i18n.t("cc_formula"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.dim)
                    TextField("H2O", text: $formula)
                        .font(.system(size: 16, weight: .medium, design: .monospaced))
                        .foregroundColor(Theme.text)
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.bg))
                }
            }

            HStack(spacing: 10) {
                Readout(label: i18n.t("cc_mass"), value: molarMass.map { Fmt.num($0, 3) } ?? "—",
                        unit: "g/mol", tint: module.color)
                Readout(label: i18n.t("cc_moles"), value: moles.map { Fmt.num($0, 4) } ?? "—",
                        unit: "mol", tint: Theme.blue)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(modes.indices, id: \.self) { i in
                        Button {
                            mode = i
                        } label: {
                            Text(i18n.t(modes[i]))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(mode == i ? Color(hex: 0x061019) : Theme.dim)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(mode == i ? module.color : Theme.card2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            switch mode {
            case 1:
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        Hint(text: "n = m / M")
                        numberField(i18n.t("cc_mass") + " (g)", text: $mass)
                        HStack {
                            Text(i18n.t("cc_moles"))
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(moles.map { "\(Fmt.num($0, 4)) mol" } ?? "—")
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(module.color)
                        }
                        HStack {
                            Text(i18n.t("cc_particles"))
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(moles.map { String(format: "%.3e", $0 * 6.02214076e23) } ?? "—")
                                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                .foregroundColor(Theme.text)
                        }
                    }
                }
            case 2:
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        Hint(text: "C₁V₁ = C₂V₂")
                        HStack(spacing: 10) {
                            numberField(i18n.t("cc_c1"), text: $mass)
                            numberField(i18n.t("cc_v1"), text: $volume)
                        }
                        numberField(i18n.t("cc_v2"), text: $phValue)
                        HStack {
                            Text(i18n.t("cc_c2"))
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(dilutionResult())
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(module.color)
                        }
                    }
                }
            case 3:
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        Hint(text: "P·V = n·R·T")
                        HStack(spacing: 10) {
                            numberField("n (mol)", text: $mass)
                            numberField("T (K)", text: $volume)
                        }
                        HStack {
                            Text("V (L)")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(gasResult())
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(module.color)
                        }
                    }
                }
            case 4:
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        numberField(i18n.t("cc_h"), text: $phValue)
                        HStack {
                            Text(i18n.t("cc_phval"))
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(phResult())
                                .font(.system(size: 18, weight: .bold, design: .monospaced))
                                .foregroundColor(module.color)
                        }
                    }
                }
            case 5:
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        if let counts = FormulaParser.counts(formula) {
                            ForEach(counts.keys.sorted(), id: \.self) { symbol in
                                let n = counts[symbol] ?? 0
                                let total = molarMass ?? 1
                                let part = (Elements.bySymbol[symbol]?.mass ?? 0) * Double(n)
                                HStack {
                                    Text(symbol)
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(Theme.text)
                                    Text("× \(n)")
                                        .font(.system(size: 11))
                                        .foregroundColor(Theme.dim)
                                    Spacer()
                                    Text(String(format: "%.1f %%", total > 0 ? part / total * 100 : 0))
                                        .font(.system(size: 13, design: .monospaced))
                                        .foregroundColor(module.color)
                                }
                            }
                        } else {
                            EmptyNote(text: i18n.t("cc_bad"))
                        }
                    }
                }
            default:
                Panel {
                    VStack(alignment: .leading, spacing: 8) {
                        Hint(text: "M = Σ Aᵣ")
                        HStack {
                            Text(i18n.t("cc_mass"))
                                .font(.system(size: 13))
                                .foregroundColor(Theme.dim)
                            Spacer()
                            Text(molarMass.map { "\(Fmt.num($0, 3)) g/mol" } ?? "—")
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(module.color)
                        }
                    }
                }
            }
        }
    }

    private func numberField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.dim)
            TextField("0", text: text)
                .keyboardType(.numbersAndPunctuation)
                .font(.system(size: 15, design: .monospaced))
                .foregroundColor(Theme.text)
                .padding(9)
                .background(RoundedRectangle(cornerRadius: 9).fill(Theme.bg))
        }
    }

    private func dilutionResult() -> String {
        let c1 = Double(mass.replacingOccurrences(of: ",", with: ".")) ?? 0
        let v1 = Double(volume.replacingOccurrences(of: ",", with: ".")) ?? 0
        let v2 = Double(phValue.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard v2 > 0 else { return "—" }
        return String(format: "%.4g mol/L", c1 * v1 / v2)
    }

    private func gasResult() -> String {
        let n = Double(mass.replacingOccurrences(of: ",", with: ".")) ?? 0
        let t = Double(volume.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard t > 0 else { return "—" }
        return String(format: "%.4g L", n * 0.082057 * t)
    }

    private func phResult() -> String {
        let h = Double(phValue.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard h > 0 else { return "—" }
        let ph = -log10(h)
        let kind = ph < 6.5 ? i18n.t("cc_acid") : (ph > 7.5 ? i18n.t("cc_base") : i18n.t("cc_neutral"))
        return String(format: "%.2f · %@", ph, kind)
    }
}

// MARK: - Formulas

struct FormulaModule: View {
    let module: LabModule
    @EnvironmentObject private var i18n: I18n
    @State private var copied: String?
    @State private var query = ""

    private var sections: [FormulaSection] {
        guard !query.isEmpty else { return Formulas.sections }
        let q = query.lowercased()
        return Formulas.sections.compactMap { section in
            let items = section.items.filter {
                $0.name.lowercased().contains(q) || $0.expr.lowercased().contains(q)
            }
            return items.isEmpty ? nil : FormulaSection(key: section.key, items: items)
        }
    }

    var body: some View {
        ToolScreen(title: i18n.t("m_formula"), tint: module.color) {
            TextField(i18n.t("m_formula"), text: $query)
                .font(.system(size: 14))
                .foregroundColor(Theme.text)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.card))

            ForEach(sections, id: \.key) { section in
                SectionLabel(text: i18n.t(section.key))
                Panel {
                    VStack(spacing: 0) {
                        ForEach(section.items) { item in
                            Button {
                                UIPasteboard.general.string = "\(item.name): \(item.expr)"
                                copied = item.expr
                            } label: {
                                HStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                            .font(.system(size: 12))
                                            .foregroundColor(Theme.dim)
                                        Text(item.expr)
                                            .font(.system(size: 15, weight: .medium, design: .rounded))
                                            .foregroundColor(copied == item.expr ? Theme.accent : Theme.text)
                                    }
                                    Spacer()
                                    Image(systemName: copied == item.expr ? "checkmark" : "doc.on.doc")
                                        .font(.system(size: 12))
                                        .foregroundColor(copied == item.expr ? Theme.accent : Theme.dim)
                                }
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            Hint(text: i18n.t("f_note"))
        }
    }
}

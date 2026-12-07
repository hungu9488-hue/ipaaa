import Foundation

enum Balancer {
    struct Result {
        let left: [String]
        let right: [String]
        let coefficients: [Int]
        let masses: [Double]
    }

    static func split(_ input: String) -> ([String], [String])? {
        var text = input.replacingOccurrences(of: "→", with: "->")
        text = text.replacingOccurrences(of: "=>", with: "->")
        let parts: [String]
        if text.contains("->") {
            parts = text.components(separatedBy: "->")
        } else if text.contains("=") {
            parts = text.components(separatedBy: "=")
        } else {
            return nil
        }
        guard parts.count == 2 else { return nil }

        let left = parts[0].components(separatedBy: "+").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let right = parts[1].components(separatedBy: "+").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !left.isEmpty, !right.isEmpty else { return nil }
        return (left, right)
    }

    static func balance(_ input: String) -> Result? {
        guard let (left, right) = split(input) else { return nil }
        let compounds = left + right

        var perCompound: [[String: Int]] = []
        for c in compounds {
            guard let counts = FormulaParser.counts(c) else { return nil }
            perCompound.append(counts)
        }

        var elements: [String] = []
        for c in perCompound {
            for k in c.keys where !elements.contains(k) { elements.append(k) }
        }
        elements.sort()
        guard !elements.isEmpty else { return nil }

        let rows = elements.count
        let cols = compounds.count
        guard cols > rows else { return nil }

        var matrix = [[Fraction]](repeating: [Fraction](repeating: Fraction(0), count: cols), count: rows)
        for (r, el) in elements.enumerated() {
            for (c, counts) in perCompound.enumerated() {
                let v = counts[el] ?? 0
                matrix[r][c] = Fraction(c < left.count ? v : -v)
            }
        }

        guard let null = nullVector(matrix, rows: rows, cols: cols) else { return nil }

        // scale to smallest positive integers
        var lcmValue = 1
        for f in null { lcmValue = Fraction.lcm(lcmValue, f.d) }
        var ints = null.map { $0.n * (lcmValue / $0.d) }
        var g = 0
        for v in ints { g = Fraction.gcd(g, abs(v)) }
        if g > 1 { ints = ints.map { $0 / g } }
        if ints.allSatisfy({ $0 < 0 }) { ints = ints.map { -$0 } }
        guard ints.allSatisfy({ $0 > 0 }) else { return nil }

        // verify
        for (r, el) in elements.enumerated() {
            var sum = 0
            for (c, counts) in perCompound.enumerated() {
                sum += ints[c] * (counts[el] ?? 0) * (c < left.count ? 1 : -1)
            }
            if sum != 0 { return nil }
        }

        let masses = compounds.compactMap { FormulaParser.molarMass($0) }
        return Result(left: left, right: right, coefficients: ints, masses: masses)
    }

    private static func nullVector(_ input: [[Fraction]], rows: Int, cols: Int) -> [Fraction]? {
        var m = input
        var pivotCols: [Int] = []
        var r = 0

        for c in 0..<cols {
            var pivot = -1
            for rr in r..<rows where !m[rr][c].isZero {
                pivot = rr
                break
            }
            if pivot < 0 { continue }
            m.swapAt(r, pivot)

            let pv = m[r][c]
            for j in 0..<cols { m[r][j] = m[r][j] / pv }
            for rr in 0..<rows where rr != r {
                let f = m[rr][c]
                if !f.isZero {
                    for j in 0..<cols { m[rr][j] = m[rr][j] - f * m[r][j] }
                }
            }
            pivotCols.append(c)
            r += 1
            if r == rows { break }
        }

        let freeCols = (0..<cols).filter { !pivotCols.contains($0) }
        guard !freeCols.isEmpty, let free = freeCols.last else { return nil }

        var x = [Fraction](repeating: Fraction(0), count: cols)
        x[free] = Fraction(1)
        for (i, pc) in pivotCols.enumerated() where i < rows {
            x[pc] = Fraction(0) - m[i][free]
        }

        if x.allSatisfy({ $0.isZero }) { return nil }
        return x
    }
}

import Foundation

/// Small recursive-descent evaluator.
/// Supports + - * / ^ % ( ), implicit multiplication (2x, 3(x+1)), the variable x,
/// constants pi / e and sin cos tan asin acos atan sinh cosh tanh sqrt cbrt ln log
/// log2 abs exp floor ceil round.
struct Expr {
    private var s: [Character]
    private var i = 0
    private var x: Double

    private init(_ text: String, x: Double) {
        let cleaned = text
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "π", with: "pi")
            .replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .replacingOccurrences(of: "−", with: "-")
            .replacingOccurrences(of: ",", with: ".")
            .lowercased()
        s = Array(cleaned)
        self.x = x
    }

    static func eval(_ text: String, x: Double = 0) -> Double? {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        var p = Expr(text, x: x)
        guard let v = p.parseExpr() else { return nil }
        guard p.i >= p.s.count else { return nil }
        guard v.isFinite else { return nil }
        return v
    }

    private var peek: Character? { i < s.count ? s[i] : nil }

    private mutating func parseExpr() -> Double? {
        guard var v = parseTerm() else { return nil }
        while let c = peek, c == "+" || c == "-" {
            i += 1
            guard let r = parseTerm() else { return nil }
            v = (c == "+") ? (v + r) : (v - r)
        }
        return v
    }

    private mutating func parseTerm() -> Double? {
        guard var v = parseUnary() else { return nil }
        while let c = peek {
            if c == "*" || c == "/" || c == "%" {
                i += 1
                guard let r = parseUnary() else { return nil }
                if c == "*" {
                    v *= r
                } else if c == "/" {
                    guard r != 0 else { return nil }
                    v /= r
                } else {
                    guard r != 0 else { return nil }
                    v = v.truncatingRemainder(dividingBy: r)
                }
            } else if c == "(" || c.isNumber || c.isLetter {
                guard let r = parseUnary() else { return nil }
                v *= r
            } else {
                break
            }
        }
        return v
    }

    private mutating func parseUnary() -> Double? {
        if let c = peek, c == "-" {
            i += 1
            guard let v = parseUnary() else { return nil }
            return -v
        }
        if let c = peek, c == "+" {
            i += 1
            return parseUnary()
        }
        return parsePower()
    }

    private mutating func parsePower() -> Double? {
        guard let base = parsePrimary() else { return nil }
        if let c = peek, c == "^" {
            i += 1
            guard let e = parseUnary() else { return nil }
            let r = pow(base, e)
            return r.isFinite ? r : nil
        }
        return base
    }

    private mutating func parsePrimary() -> Double? {
        guard let c = peek else { return nil }

        if c == "(" {
            i += 1
            guard let v = parseExpr() else { return nil }
            guard peek == ")" else { return nil }
            i += 1
            return v
        }

        if c.isNumber || c == "." {
            var txt = ""
            while let ch = peek, ch.isNumber || ch == "." {
                txt.append(ch)
                i += 1
            }
            return Double(txt)
        }

        if c.isLetter {
            var name = ""
            while let ch = peek, ch.isLetter {
                name.append(ch)
                i += 1
            }
            if name == "x" { return x }
            if name == "pi" { return Double.pi }
            if name == "e" { return M_E }

            if peek == "(" {
                i += 1
                guard let v = parseExpr() else { return nil }
                guard peek == ")" else { return nil }
                i += 1
                return Self.apply(name, v)
            }
            return Self.apply(name, 0)
        }

        return nil
    }

    private static func apply(_ name: String, _ v: Double) -> Double? {
        switch name {
        case "sin": return sin(v)
        case "cos": return cos(v)
        case "tan": return tan(v)
        case "asin": return asin(v)
        case "acos": return acos(v)
        case "atan": return atan(v)
        case "sinh": return sinh(v)
        case "cosh": return cosh(v)
        case "tanh": return tanh(v)
        case "sqrt": return v < 0 ? nil : sqrt(v)
        case "cbrt": return cbrt(v)
        case "ln": return v <= 0 ? nil : log(v)
        case "log": return v <= 0 ? nil : log10(v)
        case "log2": return v <= 0 ? nil : log2(v)
        case "abs": return abs(v)
        case "exp": return exp(v)
        case "floor": return floor(v)
        case "ceil": return ceil(v)
        case "round": return v.rounded()
        default: return nil
        }
    }
}

extension Expr {
    /// Numeric derivative, used by the graph tool for a slope read-out.
    static func slope(_ text: String, x: Double) -> Double? {
        let h = 1e-5
        guard let a = eval(text, x: x - h), let b = eval(text, x: x + h) else { return nil }
        return (b - a) / (2 * h)
    }
}

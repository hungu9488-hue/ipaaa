import Foundation

struct Element: Identifiable {
    let z: Int
    let symbol: String
    let name: String
    let mass: Double
    let category: Int

    var id: Int { z }

    var group: Int {
        // f-block elements are shown with group 0 (lanthanide / actinide rows)
        let g = Self.groupTable
        return z >= 1 && z <= g.count ? g[z - 1] : 0
    }

    var period: Int {
        switch z {
        case 1...2: return 1
        case 3...10: return 2
        case 11...18: return 3
        case 19...36: return 4
        case 37...54: return 5
        case 55...86: return 6
        default: return 7
        }
    }

    private static let groupTable: [Int] = [
        1, 18,
        1, 2, 13, 14, 15, 16, 17, 18,
        1, 2, 13, 14, 15, 16, 17, 18,
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18
    ]
}

enum Elements {
    private static let raw = """
1|H|Hydrogen|1.008|0
2|He|Helium|4.003|1
3|Li|Lithium|6.94|2
4|Be|Beryllium|9.012|3
5|B|Boron|10.81|4
6|C|Carbon|12.011|0
7|N|Nitrogen|14.007|0
8|O|Oxygen|15.999|0
9|F|Fluorine|18.998|5
10|Ne|Neon|20.180|1
11|Na|Sodium|22.990|2
12|Mg|Magnesium|24.305|3
13|Al|Aluminium|26.982|6
14|Si|Silicon|28.085|4
15|P|Phosphorus|30.974|0
16|S|Sulfur|32.06|0
17|Cl|Chlorine|35.45|5
18|Ar|Argon|39.948|1
19|K|Potassium|39.098|2
20|Ca|Calcium|40.078|3
21|Sc|Scandium|44.956|7
22|Ti|Titanium|47.867|7
23|V|Vanadium|50.942|7
24|Cr|Chromium|51.996|7
25|Mn|Manganese|54.938|7
26|Fe|Iron|55.845|7
27|Co|Cobalt|58.933|7
28|Ni|Nickel|58.693|7
29|Cu|Copper|63.546|7
30|Zn|Zinc|65.38|7
31|Ga|Gallium|69.723|6
32|Ge|Germanium|72.630|4
33|As|Arsenic|74.922|4
34|Se|Selenium|78.971|0
35|Br|Bromine|79.904|5
36|Kr|Krypton|83.798|1
37|Rb|Rubidium|85.468|2
38|Sr|Strontium|87.62|3
39|Y|Yttrium|88.906|7
40|Zr|Zirconium|91.224|7
41|Nb|Niobium|92.906|7
42|Mo|Molybdenum|95.95|7
43|Tc|Technetium|98|7
44|Ru|Ruthenium|101.07|7
45|Rh|Rhodium|102.91|7
46|Pd|Palladium|106.42|7
47|Ag|Silver|107.87|7
48|Cd|Cadmium|112.41|7
49|In|Indium|114.82|6
50|Sn|Tin|118.71|6
51|Sb|Antimony|121.76|4
52|Te|Tellurium|127.60|4
53|I|Iodine|126.90|5
54|Xe|Xenon|131.29|1
55|Cs|Caesium|132.91|2
56|Ba|Barium|137.33|3
57|La|Lanthanum|138.91|8
58|Ce|Cerium|140.12|8
59|Pr|Praseodymium|140.91|8
60|Nd|Neodymium|144.24|8
61|Pm|Promethium|145|8
62|Sm|Samarium|150.36|8
63|Eu|Europium|151.96|8
64|Gd|Gadolinium|157.25|8
65|Tb|Terbium|158.93|8
66|Dy|Dysprosium|162.50|8
67|Ho|Holmium|164.93|8
68|Er|Erbium|167.26|8
69|Tm|Thulium|168.93|8
70|Yb|Ytterbium|173.05|8
71|Lu|Lutetium|174.97|8
72|Hf|Hafnium|178.49|7
73|Ta|Tantalum|180.95|7
74|W|Tungsten|183.84|7
75|Re|Rhenium|186.21|7
76|Os|Osmium|190.23|7
77|Ir|Iridium|192.22|7
78|Pt|Platinum|195.08|7
79|Au|Gold|196.97|7
80|Hg|Mercury|200.59|7
81|Tl|Thallium|204.38|6
82|Pb|Lead|207.2|6
83|Bi|Bismuth|208.98|6
84|Po|Polonium|209|6
85|At|Astatine|210|5
86|Rn|Radon|222|1
87|Fr|Francium|223|2
88|Ra|Radium|226|3
89|Ac|Actinium|227|9
90|Th|Thorium|232.04|9
91|Pa|Protactinium|231.04|9
92|U|Uranium|238.03|9
93|Np|Neptunium|237|9
94|Pu|Plutonium|244|9
95|Am|Americium|243|9
96|Cm|Curium|247|9
97|Bk|Berkelium|247|9
98|Cf|Californium|251|9
99|Es|Einsteinium|252|9
100|Fm|Fermium|257|9
101|Md|Mendelevium|258|9
102|No|Nobelium|259|9
103|Lr|Lawrencium|266|9
104|Rf|Rutherfordium|267|7
105|Db|Dubnium|268|7
106|Sg|Seaborgium|269|7
107|Bh|Bohrium|270|7
108|Hs|Hassium|277|7
109|Mt|Meitnerium|278|7
110|Ds|Darmstadtium|281|7
111|Rg|Roentgenium|282|7
112|Cn|Copernicium|285|7
113|Nh|Nihonium|286|6
114|Fl|Flerovium|289|6
115|Mc|Moscovium|290|6
116|Lv|Livermorium|293|6
117|Ts|Tennessine|294|5
118|Og|Oganesson|294|1
"""

    static let all: [Element] = {
        raw.split(separator: "\n").compactMap { line in
            let p = line.split(separator: "|")
            guard p.count == 5,
                  let z = Int(p[0]),
                  let mass = Double(p[3]),
                  let cat = Int(p[4]) else { return nil }
            return Element(z: z, symbol: String(p[1]), name: String(p[2]), mass: mass, category: cat)
        }
    }()

    static let bySymbol: [String: Element] = {
        var map: [String: Element] = [:]
        for e in all { map[e.symbol] = e }
        return map
    }()

    static func find(_ symbol: String) -> Element? { bySymbol[symbol] }

    static var maxPeriod: Int { 7 }
}

/// Parses a chemical formula into element counts. Handles brackets and hydrates (·).
enum FormulaParser {
    static func counts(_ input: String) -> [String: Int]? {
        var text = input.replacingOccurrences(of: " ", with: "")
        text = text.replacingOccurrences(of: "·", with: "")
        text = text.replacingOccurrences(of: "*", with: "")
        guard !text.isEmpty else { return nil }

        var stack: [[String: Int]] = [[:]]
        var i = text.startIndex

        while i < text.endIndex {
            let c = text[i]

            if c == "(" || c == "[" {
                stack.append([:])
                i = text.index(after: i)
                continue
            }

            if c == ")" || c == "]" {
                guard stack.count > 1 else { return nil }
                let inner = stack.removeLast()
                i = text.index(after: i)
                let (mult, next) = readNumber(text, i)
                i = next
                for (k, v) in inner {
                    stack[stack.count - 1][k, default: 0] += v * max(1, mult)
                }
                continue
            }

            if c.isUppercase {
                var symbol = String(c)
                var j = text.index(after: i)
                while j < text.endIndex, text[j].isLowercase {
                    symbol.append(text[j])
                    j = text.index(after: j)
                }
                guard Elements.bySymbol[symbol] != nil else { return nil }
                let (mult, next) = readNumber(text, j)
                stack[stack.count - 1][symbol, default: 0] += max(1, mult)
                i = next
                continue
            }

            if c.isNumber {
                // leading coefficient inside a compound is ignored
                let (_, next) = readNumber(text, i)
                i = next
                continue
            }

            return nil
        }

        guard stack.count == 1 else { return nil }
        return stack[0].isEmpty ? nil : stack[0]
    }

    private static func readNumber(_ text: String, _ start: String.Index) -> (Int, String.Index) {
        var j = start
        var digits = ""
        while j < text.endIndex, text[j].isNumber {
            digits.append(text[j])
            j = text.index(after: j)
        }
        return (Int(digits) ?? 0, j)
    }

    static func molarMass(_ formula: String) -> Double? {
        guard let c = counts(formula) else { return nil }
        var total = 0.0
        for (symbol, n) in c {
            guard let e = Elements.bySymbol[symbol] else { return nil }
            total += e.mass * Double(n)
        }
        return total > 0 ? total : nil
    }
}

/// Exact rational number, used by the equation balancer.
struct Fraction {
    var n: Int
    var d: Int

    init(_ n: Int, _ d: Int = 1) {
        var num = n
        var den = d
        if den < 0 { num = -num; den = -den }
        let g = Fraction.gcd(abs(num), abs(den))
        self.n = g == 0 ? num : num / g
        self.d = g == 0 ? den : den / g
    }

    static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = a
        var y = b
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return x
    }

    static func lcm(_ a: Int, _ b: Int) -> Int {
        guard a != 0, b != 0 else { return 0 }
        return abs(a / gcd(a, b) * b)
    }

    var isZero: Bool { n == 0 }
    var double: Double { Double(n) / Double(d) }

    static func + (a: Fraction, b: Fraction) -> Fraction { Fraction(a.n * b.d + b.n * a.d, a.d * b.d) }
    static func - (a: Fraction, b: Fraction) -> Fraction { Fraction(a.n * b.d - b.n * a.d, a.d * b.d) }
    static func * (a: Fraction, b: Fraction) -> Fraction { Fraction(a.n * b.n, a.d * b.d) }
    static func / (a: Fraction, b: Fraction) -> Fraction { Fraction(a.n * b.d, a.d * b.n) }
}

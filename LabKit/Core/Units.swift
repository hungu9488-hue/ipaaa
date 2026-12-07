import Foundation

struct UnitDef: Identifiable {
    let name: String
    let factor: Double
    var id: String { name }
}

struct UnitCategory: Identifiable {
    let key: String
    let units: [UnitDef]
    var id: String { key }
}

enum Units {
    static let all: [UnitCategory] = [
        UnitCategory(key: "un_length", units: [
            UnitDef(name: "m", factor: 1),
            UnitDef(name: "km", factor: 1000),
            UnitDef(name: "cm", factor: 0.01),
            UnitDef(name: "mm", factor: 0.001),
            UnitDef(name: "µm", factor: 1e-6),
            UnitDef(name: "nm", factor: 1e-9),
            UnitDef(name: "in", factor: 0.0254),
            UnitDef(name: "ft", factor: 0.3048),
            UnitDef(name: "yd", factor: 0.9144),
            UnitDef(name: "mi", factor: 1609.344),
            UnitDef(name: "nmi", factor: 1852)
        ]),
        UnitCategory(key: "un_mass", units: [
            UnitDef(name: "kg", factor: 1),
            UnitDef(name: "g", factor: 0.001),
            UnitDef(name: "mg", factor: 1e-6),
            UnitDef(name: "µg", factor: 1e-9),
            UnitDef(name: "t", factor: 1000),
            UnitDef(name: "lb", factor: 0.45359237),
            UnitDef(name: "oz", factor: 0.028349523125),
            UnitDef(name: "ct", factor: 0.0002)
        ]),
        UnitCategory(key: "un_area", units: [
            UnitDef(name: "m²", factor: 1),
            UnitDef(name: "km²", factor: 1e6),
            UnitDef(name: "cm²", factor: 1e-4),
            UnitDef(name: "mm²", factor: 1e-6),
            UnitDef(name: "ha", factor: 10000),
            UnitDef(name: "acre", factor: 4046.8564224),
            UnitDef(name: "ft²", factor: 0.09290304)
        ]),
        UnitCategory(key: "un_volume", units: [
            UnitDef(name: "L", factor: 1),
            UnitDef(name: "mL", factor: 0.001),
            UnitDef(name: "cm³", factor: 0.001),
            UnitDef(name: "m³", factor: 1000),
            UnitDef(name: "gal (US)", factor: 3.785411784),
            UnitDef(name: "qt (US)", factor: 0.946352946),
            UnitDef(name: "fl oz (US)", factor: 0.0295735295625),
            UnitDef(name: "cup", factor: 0.2365882365)
        ]),
        UnitCategory(key: "un_time", units: [
            UnitDef(name: "s", factor: 1),
            UnitDef(name: "ms", factor: 0.001),
            UnitDef(name: "µs", factor: 1e-6),
            UnitDef(name: "min", factor: 60),
            UnitDef(name: "h", factor: 3600),
            UnitDef(name: "day", factor: 86400),
            UnitDef(name: "week", factor: 604800),
            UnitDef(name: "year", factor: 31557600)
        ]),
        UnitCategory(key: "un_speed", units: [
            UnitDef(name: "m/s", factor: 1),
            UnitDef(name: "km/h", factor: 1 / 3.6),
            UnitDef(name: "mph", factor: 0.44704),
            UnitDef(name: "kn", factor: 0.514444444),
            UnitDef(name: "ft/s", factor: 0.3048),
            UnitDef(name: "Mach", factor: 343)
        ]),
        UnitCategory(key: "un_temp", units: [
            UnitDef(name: "°C", factor: 1),
            UnitDef(name: "°F", factor: 1),
            UnitDef(name: "K", factor: 1)
        ]),
        UnitCategory(key: "un_pressure", units: [
            UnitDef(name: "Pa", factor: 1),
            UnitDef(name: "kPa", factor: 1000),
            UnitDef(name: "MPa", factor: 1e6),
            UnitDef(name: "bar", factor: 100000),
            UnitDef(name: "atm", factor: 101325),
            UnitDef(name: "mmHg", factor: 133.322387415),
            UnitDef(name: "psi", factor: 6894.757293168),
            UnitDef(name: "hPa", factor: 100)
        ]),
        UnitCategory(key: "un_energy", units: [
            UnitDef(name: "J", factor: 1),
            UnitDef(name: "kJ", factor: 1000),
            UnitDef(name: "cal", factor: 4.184),
            UnitDef(name: "kcal", factor: 4184),
            UnitDef(name: "Wh", factor: 3600),
            UnitDef(name: "kWh", factor: 3.6e6),
            UnitDef(name: "eV", factor: 1.602176634e-19),
            UnitDef(name: "BTU", factor: 1055.05585262)
        ]),
        UnitCategory(key: "un_power", units: [
            UnitDef(name: "W", factor: 1),
            UnitDef(name: "kW", factor: 1000),
            UnitDef(name: "MW", factor: 1e6),
            UnitDef(name: "hp", factor: 745.6998715823),
            UnitDef(name: "cal/s", factor: 4.184),
            UnitDef(name: "BTU/h", factor: 0.2930710702)
        ]),
        UnitCategory(key: "un_data", units: [
            UnitDef(name: "B", factor: 1),
            UnitDef(name: "KB", factor: 1024),
            UnitDef(name: "MB", factor: 1024 * 1024),
            UnitDef(name: "GB", factor: 1024 * 1024 * 1024),
            UnitDef(name: "TB", factor: 1099511627776),
            UnitDef(name: "bit", factor: 0.125),
            UnitDef(name: "Kbit", factor: 128),
            UnitDef(name: "Mbit", factor: 131072)
        ]),
        UnitCategory(key: "un_angle", units: [
            UnitDef(name: "°", factor: 1),
            UnitDef(name: "rad", factor: 57.29577951308232),
            UnitDef(name: "grad", factor: 0.9),
            UnitDef(name: "turn", factor: 360),
            UnitDef(name: "′", factor: 1.0 / 60.0),
            UnitDef(name: "″", factor: 1.0 / 3600.0)
        ])
    ]

    /// Convert through the category base unit. Temperature is affine, handled separately.
    static func convert(_ value: Double, from: UnitDef, to: UnitDef, category: String) -> Double {
        if category == "un_temp" {
            let celsius: Double
            switch from.name {
            case "°F": celsius = (value - 32) * 5 / 9
            case "K": celsius = value - 273.15
            default: celsius = value
            }
            switch to.name {
            case "°F": return celsius * 9 / 5 + 32
            case "K": return celsius + 273.15
            default: return celsius
            }
        }
        return value * from.factor / to.factor
    }
}

struct FormulaItem: Identifiable {
    let name: String
    let expr: String
    var id: String { name + expr }
}

struct FormulaSection: Identifiable {
    let key: String
    let items: [FormulaItem]
    var id: String { key }
}

enum Formulas {
    static let sections: [FormulaSection] = [
        FormulaSection(key: "f_mech", items: [
            FormulaItem(name: "Velocity", expr: "v = v₀ + a·t"),
            FormulaItem(name: "Displacement", expr: "s = v₀·t + ½·a·t²"),
            FormulaItem(name: "v² relation", expr: "v² = v₀² + 2·a·s"),
            FormulaItem(name: "Newton II", expr: "F = m·a"),
            FormulaItem(name: "Weight", expr: "W = m·g"),
            FormulaItem(name: "Momentum", expr: "p = m·v"),
            FormulaItem(name: "Work", expr: "W = F·s·cos θ"),
            FormulaItem(name: "Kinetic energy", expr: "Eₖ = ½·m·v²"),
            FormulaItem(name: "Potential energy", expr: "Eₚ = m·g·h"),
            FormulaItem(name: "Power", expr: "P = W / t"),
            FormulaItem(name: "Pendulum period", expr: "T = 2π·√(L / g)"),
            FormulaItem(name: "Spring period", expr: "T = 2π·√(m / k)"),
            FormulaItem(name: "Friction", expr: "F = µ·N"),
            FormulaItem(name: "Centripetal", expr: "F = m·v² / r"),
            FormulaItem(name: "Gravitation", expr: "F = G·m₁·m₂ / r²")
        ]),
        FormulaSection(key: "f_thermo", items: [
            FormulaItem(name: "Heat", expr: "Q = m·c·ΔT"),
            FormulaItem(name: "Latent heat", expr: "Q = m·L"),
            FormulaItem(name: "Ideal gas", expr: "P·V = n·R·T"),
            FormulaItem(name: "Combined gas law", expr: "P₁V₁/T₁ = P₂V₂/T₂"),
            FormulaItem(name: "Efficiency", expr: "η = W / Q₁"),
            FormulaItem(name: "Kelvin", expr: "T(K) = t(°C) + 273.15"),
            FormulaItem(name: "Thermal expansion", expr: "ΔL = α·L₀·ΔT")
        ]),
        FormulaSection(key: "f_wave", items: [
            FormulaItem(name: "Wave speed", expr: "v = f·λ"),
            FormulaItem(name: "Period", expr: "T = 1 / f"),
            FormulaItem(name: "Simple harmonic", expr: "x = A·cos(ω·t + φ)"),
            FormulaItem(name: "Angular frequency", expr: "ω = 2π·f"),
            FormulaItem(name: "Sound level", expr: "L = 20·log₁₀(p / p₀)"),
            FormulaItem(name: "Doppler", expr: "f′ = f·(v ± v₀) / (v ∓ vₛ)")
        ]),
        FormulaSection(key: "f_opt", items: [
            FormulaItem(name: "Snell", expr: "n₁·sin θ₁ = n₂·sin θ₂"),
            FormulaItem(name: "Thin lens", expr: "1/f = 1/dₒ + 1/dᵢ"),
            FormulaItem(name: "Magnification", expr: "m = −dᵢ / dₒ"),
            FormulaItem(name: "Critical angle", expr: "sin θc = n₂ / n₁"),
            FormulaItem(name: "Lens power", expr: "P = 1 / f")
        ]),
        FormulaSection(key: "f_elec", items: [
            FormulaItem(name: "Ohm", expr: "U = I·R"),
            FormulaItem(name: "Power", expr: "P = U·I = I²·R"),
            FormulaItem(name: "Series resistance", expr: "R = R₁ + R₂ + …"),
            FormulaItem(name: "Parallel resistance", expr: "1/R = 1/R₁ + 1/R₂ + …"),
            FormulaItem(name: "Coulomb", expr: "F = k·q₁·q₂ / r²"),
            FormulaItem(name: "Capacitance", expr: "C = Q / U"),
            FormulaItem(name: "Capacitor energy", expr: "E = ½·C·U²"),
            FormulaItem(name: "Faraday", expr: "m = (M·I·t) / (n·F)")
        ])
    ]

    static let totalCount: Int = sections.reduce(0) { $0 + $1.items.count }
}

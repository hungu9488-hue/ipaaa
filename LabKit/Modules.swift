import SwiftUI

enum ModGroup: Int, CaseIterable {
    case experiments = 0
    case tools = 1
    case chemistry = 2
    case reference = 3

    var titleKey: String {
        switch self {
        case .experiments: return "g_exp"
        case .tools: return "g_tools"
        case .chemistry: return "g_chem"
        case .reference: return "g_ref"
        }
    }
}

struct LabModule: Identifiable, Hashable {
    let id: String
    let titleKey: String
    let descKey: String
    let emoji: String
    let colorHex: UInt32
    let group: ModGroup

    var color: Color { Color(hex: colorHex) }
}

/// Same order, colours and emoji as the Android build (v2.0, build 3).
enum Catalog {
    static let all: [LabModule] = [
        // Experiments (group 0)
        m("sensors",  "m_sensors",  "d_sensors",  0x2FE3C4, "📡", .experiments),
        m("scope",    "m_scope",    "d_scope",    0x7B6CFE, "📈", .experiments),
        m("spectrum", "m_spectrum", "d_spectrum", 0x4FA8FE, "🎵", .experiments),
        m("acoustic", "m_acoustic", "d_acoustic", 0xFFC856, "⏱", .experiments),
        m("pendulum", "m_pendulum", "d_pendulum", 0x6BE079, "🤸", .experiments),
        m("magnetic", "m_magnetic", "d_magnetic", 0xFF7AC7, "🧲", .experiments),
        m("baro",     "m_baro",     "d_baro",     0x2FE3C4, "⛰", .experiments),
        m("gps",      "m_gps",      "d_gps",      0x4FA8FE, "🛰", .experiments),
        m("motion",   "m_motion",   "d_motion",   0x7B6CFE, "🎯", .experiments),
        // Tools (group 1)
        m("graph",    "m_graph",    "d_graph",    0x2FE3C4, "📐", .tools),
        m("calc",     "m_calc",     "d_calc",     0xFFC856, "🧮", .tools),
        m("timer",    "m_timer",    "d_timer",    0x4FA8FE, "⏲", .tools),
        m("compass",  "m_compass",  "d_compass",  0x6BE079, "🧭", .tools),
        m("tone",     "m_tone",     "d_tone",     0xFF7AC7, "🔊", .tools),
        m("sound",    "m_sound",    "d_sound",    0xFFC856, "🎤", .tools),
        m("data",     "m_data",     "d_data",     0x7B6CFE, "📋", .tools),
        m("units",    "m_units",    "d_units",    0x2FE3C4, "🔄", .tools),
        // Chemistry (group 2)
        m("periodic", "m_periodic", "d_periodic", 0x6BE079, "⚗", .chemistry),
        m("balance",  "m_balance",  "d_balance",  0x4FA8FE, "⚖", .chemistry),
        m("chemcalc", "m_chemcalc", "d_chemcalc", 0xFF7AC7, "🧪", .chemistry),
        // Reference (group 3)
        m("formula",  "m_formula",  "d_formula",  0xFFC856, "📚", .reference)
    ]

    private static func m(_ id: String, _ t: String, _ d: String, _ c: UInt32, _ e: String, _ g: ModGroup) -> LabModule {
        LabModule(id: id, titleKey: t, descKey: d, emoji: e, colorHex: c, group: g)
    }

    static func of(_ g: ModGroup) -> [LabModule] {
        all.filter { $0.group == g }
    }

    static func find(_ id: String) -> LabModule {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}

/// Routes a module id to its screen.
struct ModuleRouter: View {
    let module: LabModule

    var body: some View {
        switch module.id {
        case "sensors":  SensorsModule(module: module)
        case "scope":    ScopeModule(module: module)
        case "spectrum": SpectrumModule(module: module)
        case "acoustic": AcousticModule(module: module)
        case "pendulum": PendulumModule(module: module)
        case "magnetic": MagneticModule(module: module)
        case "baro":     BarometerModule(module: module)
        case "gps":      GpsModule(module: module)
        case "motion":   MotionModule(module: module)
        case "graph":    GraphModule(module: module)
        case "calc":     CalcModule(module: module)
        case "timer":    TimerModule(module: module)
        case "compass":  CompassModule(module: module)
        case "tone":     ToneModule(module: module)
        case "sound":    SoundModule(module: module)
        case "data":     DataModule(module: module)
        case "units":    UnitsModule(module: module)
        case "periodic": PeriodicModule(module: module)
        case "balance":  BalanceModule(module: module)
        case "chemcalc": ChemCalcModule(module: module)
        case "formula":  FormulaModule(module: module)
        default:         EmptyNote(text: module.id)
        }
    }
}

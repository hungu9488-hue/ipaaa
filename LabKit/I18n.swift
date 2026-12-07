import Foundation
import SwiftUI

/// Reads the six-language table extracted from the original Android build.
final class I18n: ObservableObject {
    static let shared = I18n()

    struct Lang: Identifiable {
        let id: String
        let name: String
    }

    static let all: [Lang] = [
        Lang(id: "en", name: "English"),
        Lang(id: "vi", name: "Tiếng Việt"),
        Lang(id: "es", name: "Español"),
        Lang(id: "fr", name: "Français"),
        Lang(id: "ja", name: "日本語"),
        Lang(id: "zh", name: "中文")
    ]

    @Published var lang: String

    private var table: [String: [String: String]] = [:]

    private init() {
        if let url = Bundle.main.url(forResource: "strings", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: [String: String]] {
            table = parsed
        }

        let saved = UserDefaults.standard.string(forKey: "labkit.lang")
        let system = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        let fallback = I18n.all.contains(where: { $0.id == system }) ? system : "en"
        lang = saved ?? fallback
    }

    func select(_ id: String) {
        lang = id
        UserDefaults.standard.set(id, forKey: "labkit.lang")
    }

    /// Plain lookup.
    func t(_ key: String) -> String {
        if let s = table[lang]?[key], !s.isEmpty { return s }
        if let s = table["en"]?[key], !s.isEmpty { return s }
        return key
    }

    /// Lookup with positional placeholders (%1$d / %1$s / %1$@).
    func t(_ key: String, _ args: [String]) -> String {
        var s = t(key)
        for (i, a) in args.enumerated() {
            let n = i + 1
            s = s.replacingOccurrences(of: "%\(n)$d", with: a)
            s = s.replacingOccurrences(of: "%\(n)$s", with: a)
            s = s.replacingOccurrences(of: "%\(n)$@", with: a)
            s = s.replacingOccurrences(of: "%\(n)$.1f", with: a)
        }
        return s
    }

    var langName: String {
        I18n.all.first(where: { $0.id == lang })?.name ?? "English"
    }
}

enum Fmt {
    static func num(_ v: Double, _ digits: Int = 2) -> String {
        if v.isNaN || v.isInfinite { return "—" }
        return String(format: "%.\(digits)f", v)
    }

    static func compact(_ v: Double) -> String {
        let a = abs(v)
        if a >= 1_000_000 { return String(format: "%.2fM", v / 1_000_000) }
        if a >= 10_000 { return String(format: "%.1fk", v / 1_000) }
        return num(v, a >= 100 ? 1 : 2)
    }

    static func duration(_ s: Double) -> String {
        let total = max(0, s)
        let m = Int(total) / 60
        let sec = total - Double(m * 60)
        if m >= 60 {
            let h = m / 60
            return String(format: "%d:%02d:%05.2f", h, m % 60, sec)
        }
        return String(format: "%02d:%05.2f", m, sec)
    }
}

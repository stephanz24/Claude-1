import Foundation

/// Was das Widget von einem Tag zeigt. Die App schreibt es bei jeder Änderung
/// in den gemeinsamen Speicher (App Group), das Widget liest es nur.
struct WidgetDay: Codable, Equatable {
    /// Tag im Format "yyyy-MM-dd"
    var key: String
    /// Erledigte Übungen fürs Tages-Soll
    var done: Int
    /// Tages-Soll
    var total: Int
    /// Booster 0 … 10
    var power: Double
    /// Volle Tage in Folge
    var streak: Int
    /// Die nächsten offenen Kern-Übungen
    var open: [String]

    var isComplete: Bool { done >= total }

    /// Bild des Männchens nach Booster-Stand (wie in der App)
    var figure: String {
        if power >= 10 { return "bf_flex_max" }
        if power >= 8 { return "bf_flex" }
        return power >= 2 ? "bf_winken" : "bf_muede"
    }

    /// Booster mit Komma, z. B. "6,2"
    var powerText: String { String(format: "%.1f", power).replacingOccurrences(of: ".", with: ",") }
}

/// Heute und – falls die App bis Mitternacht nicht geöffnet wird – morgen
struct WidgetData: Codable, Equatable {
    var today: WidgetDay
    var tomorrow: WidgetDay

    static let appGroup = "group.de.stephanzabel.rueckenfit"
    private static let storageKey = "widget-data"

    private static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    static func load() -> WidgetData? {
        guard let data = defaults?.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(WidgetData.self, from: data)
    }

    /// Speichert nur, wenn sich etwas geändert hat. Liefert true bei Änderung.
    @discardableResult
    func save() -> Bool {
        guard self != WidgetData.load(), let data = try? JSONEncoder().encode(self) else { return false }
        WidgetData.defaults?.set(data, forKey: WidgetData.storageKey)
        return true
    }

    /// Der passende Tag zum Schlüssel – nach morgen: ein leerer Tag mit dem letzten Booster-Stand
    func day(for key: String) -> WidgetDay {
        if key == today.key { return today }
        if key == tomorrow.key { return tomorrow }
        var d = tomorrow
        d.key = key
        d.done = 0
        d.streak = 0
        return d
    }

    /// Tages-Schlüssel wie in der App (lokale Zeitzone)
    static func key(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

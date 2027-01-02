import Foundation
import Observation
import WidgetKit

/// Hält alle Tages-Einträge, speichert sie als JSON im App-Speicher
/// und rechnet den Booster aus.
@Observable
final class Store {
    private(set) var entries: [String: DayEntry] = [:]

    /// Wird beim Zurückkehren in die App aufgefrischt, damit Ansichten
    /// nach Mitternacht den neuen Tag zeigen.
    private(set) var todayKey: String = DayKey.today

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("rueckenfit.json")
        load()
        publishWidget()
    }

    func refreshToday() {
        todayKey = DayKey.today
        publishWidget()
    }

    // MARK: - Lesen und Ändern

    func entry(_ key: String) -> DayEntry { entries[key] ?? DayEntry() }

    func update(_ key: String, _ change: (inout DayEntry) -> Void) {
        var e = entry(key)
        change(&e)
        if e.isEmpty { entries.removeValue(forKey: key) } else { entries[key] = e }
        save()
    }

    func toggleExercise(_ id: String, on key: String) {
        update(key) { e in
            if let i = e.done.firstIndex(of: id) { e.done.remove(at: i) } else { e.done.append(id) }
        }
    }

    /// Nach dem Timer: abhaken, falls noch nicht geschehen
    func markDone(_ id: String, on key: String) {
        guard !entry(key).done.contains(id) else { return }
        update(key) { $0.done.append(id) }
    }

    /// Stehzeit setzen; nil löscht den Wert
    func setStandMin(_ value: Int?, on key: String) {
        update(key) { e in e.standMin = value }
    }

    /// Wochenziel: Ø der letzten 7 Tage (bis heute, nur Tage mit Eintrag) + 10 %, aufgerundet
    struct StandWeek {
        let average: Double
        let days: Int
        var goal: Int { Int((average * 1.1 - 1e-9).rounded(.up)) }
    }

    func standWeek() -> StandWeek? {
        let today = DayKey.date(todayKey) ?? Date()
        let values = (0..<7).compactMap { entries[DayKey.key(DayKey.shift(today, days: -$0))]?.standMin }
        guard !values.isEmpty else { return nil }
        return StandWeek(average: Double(values.reduce(0, +)) / Double(values.count), days: values.count)
    }

    func toggleFactor(_ id: String, on key: String) {
        update(key) { e in
            if let i = e.factors.firstIndex(of: id) { e.factors.remove(at: i) } else { e.factors.append(id) }
        }
    }

    /// Nochmaliges Antippen desselben Werts löscht ihn wieder
    func setFeel(_ value: Int, on key: String) {
        update(key) { e in e.feel = (e.feel == value) ? nil : value }
    }

    // MARK: - Speichern

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        copyBeforeRebuild(data)
        entries = (try? JSONDecoder().decode([String: DayEntry].self, from: data)) ?? [:]
        backfillHipMachines()
        backfillYoga()
    }

    /// Einmalig beim Umbau (neue Übungsliste, Stehzeit): unveränderte Kopie der Datei ablegen
    private func copyBeforeRebuild(_ data: Data) {
        let copy = fileURL.deletingLastPathComponent().appendingPathComponent("rueckenfit-kopie-vor-umbau.json")
        guard !FileManager.default.fileExists(atPath: copy.path) else { return }
        try? data.write(to: copy, options: .atomic)
    }

    /// Einmalig: Yoga am 15.–19. Dezember 2026 schon gemacht
    private func backfillYoga() {
        let flag = "nachtrag-yoga"
        guard !UserDefaults.standard.bool(forKey: flag) else { return }
        UserDefaults.standard.set(true, forKey: flag)
        guard !entries.values.contains(where: { $0.done.contains("yoga") }) else { return }
        for key in ["2026-12-15", "2026-12-16", "2026-12-17", "2026-12-18", "2026-12-19"] {
            entries[key, default: DayEntry()].done.append("yoga")
        }
        save()
    }

    /// Einmalig: Adduktoren- und Abduktoren-Maschine wurden schon je 5-mal gemacht –
    /// an den letzten 5 Tagen mit Beinpresse (gleiches Studio) nachtragen
    private func backfillHipMachines() {
        let flag = "nachtrag-adab"
        guard !UserDefaults.standard.bool(forKey: flag) else { return }
        UserDefaults.standard.set(true, forKey: flag)
        let known = entries.values.contains { $0.done.contains("adduktoren") || $0.done.contains("abduktoren") }
        guard !known else { return }
        let days = entries.keys.filter { $0 < "2026-11-20" && entries[$0]?.done.contains("beinpresse") == true }.sorted().suffix(5)
        for key in days { entries[key]?.done.append(contentsOf: ["adduktoren", "abduktoren"]) }
        if !days.isEmpty { save() }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(entries) else { return }
        try? data.write(to: fileURL, options: .atomic)
        publishWidget()
    }

    // MARK: - Widget

    /// Tagesstand für das Homescreen-Widget in den gemeinsamen Speicher schreiben
    private func publishWidget() {
        let todayDate = DayKey.date(todayKey) ?? Date()
        let tomorrowDate = DayKey.shift(todayDate, days: 1)
        let tomorrowKey = DayKey.key(tomorrowDate)
        let b = booster()
        let round1: (Double) -> Double = { ($0 * 10).rounded() / 10 }
        let names = Dictionary(uniqueKeysWithValues: Catalog.exercises.map { ($0.id, $0.name) })
        let e = entry(todayKey)
        // Peloton zählt statt Gehen
        let doneIDs = Set(e.done + (e.done.contains("cycling") ? ["gehen"] : []))

        let today = WidgetDay(
            key: todayKey,
            done: e.requiredDone(for: todayKey),
            total: Catalog.requiredTotal(todayKey),
            power: b.power,
            streak: b.streak,
            open: Catalog.kernIDs.filter { !doneIDs.contains($0) }.prefix(3).compactMap { names[$0] }
        )
        // Morgen ohne Training: Booster nach Ablauf von heute, Serie nur, wenn heute voll war
        let tomorrow = WidgetDay(
            key: tomorrowKey,
            done: 0,
            total: Catalog.requiredTotal(tomorrowKey),
            power: round1(max(powerEnding(todayDate), powerEnding(tomorrowDate))),
            streak: isGoodDay(todayKey) ? b.streak : 0,
            open: Catalog.kernIDs.prefix(3).compactMap { names[$0] }
        )
        if WidgetData(today: today, tomorrow: tomorrow).save() {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: - Booster

    static let powerMax = 10.0
    /// So viele Tage fließen in den Booster ein
    static let boostDays = 14
    /// Indoor Cycling / Gehen geben je 30 % Bonus
    static let extraBonus = 0.3

    /// Was ein Tag zählt (0 … 1): anteilig nach Übungen, Pilates zählt voll,
    /// Extras geben einen Bonus. 8 von 10 Übungen = 80 %.
    func dayCredit(_ key: String) -> Double {
        guard let e = entries[key] else { return 0 }
        if e.done.contains("pilates") { return 1 }
        let extras = Catalog.exercises.filter { Catalog.isExtra($0, on: key) && e.done.contains($0.id) }.count
        let share = Double(e.requiredDone(for: key)) / Double(Catalog.fullDayMin(key))
        return min(1, share + Store.extraBonus * Double(extras))
    }

    func isGoodDay(_ key: String) -> Bool { dayCredit(key) >= 1 }

    /// Gewichteter Schnitt der letzten 14 Tage bis einschließlich `end` –
    /// jüngere Tage zählen stärker, damit der Muskel schnell reagiert.
    func powerEnding(_ end: Date) -> Double {
        var sum = 0.0
        var weights = 0.0
        for i in 0..<Store.boostDays {
            let weight = Double(Store.boostDays - i)
            sum += weight * dayCredit(DayKey.key(DayKey.shift(end, days: -i)))
            weights += weight
        }
        return Store.powerMax * sum / weights
    }

    struct Booster {
        var power: Double
        var streak: Int
        /// Was der heutige Tag gebracht hat
        var todayGain: Double
        /// Was gestern bewirkt hat (wird gezeigt, solange heute noch nichts zählt)
        var yesterdayChange: Double
        var fraction: Double { power / Store.powerMax }

        /// 0 Schlappi … 4 Booster-Modus
        var stage: Int {
            switch power {
            case ..<2: return 0
            case ..<4: return 1
            case ..<6: return 2
            case ..<8: return 3
            default: return 4
            }
        }
        var isMax: Bool { power >= Store.powerMax }
    }

    func booster() -> Booster {
        let today = DayKey.date(todayKey) ?? Date()
        let yesterday = DayKey.shift(today, days: -1)
        let dayBefore = DayKey.shift(today, days: -2)
        let round1: (Double) -> Double = { ($0 * 10).rounded() / 10 }

        let pYesterday = powerEnding(yesterday)
        // Der laufende Tag zählt nur, wenn er nach oben bringt
        let power = round1(max(pYesterday, powerEnding(today)))
        let todayGain = round1(power - pYesterday)
        let yesterdayChange = round1(pYesterday - powerEnding(dayBefore))

        var streak = isGoodDay(todayKey) ? 1 : 0
        var cursor = yesterday
        for _ in 0..<3650 {
            guard isGoodDay(DayKey.key(cursor)) else { break }
            streak += 1
            cursor = DayKey.shift(cursor, days: -1)
        }
        return Booster(power: power, streak: streak, todayGain: todayGain, yesterdayChange: yesterdayChange)
    }

    // MARK: - Serien je Übung

    /// Wie viele Tage am Stück wurde die Übung bis einschließlich `end` gemacht?
    func exerciseStreak(_ id: String, until end: Date) -> Int {
        var count = 0
        var cursor = end
        for _ in 0..<3650 {
            guard entries[DayKey.key(cursor)]?.done.contains(id) == true else { break }
            count += 1
            cursor = DayKey.shift(cursor, days: -1)
        }
        return count
    }

    struct StreakInfo {
        let count: Int
        /// false = Serie bis gestern, die heute noch fortgesetzt werden kann
        let active: Bool
    }

    func streakInfo(_ id: String) -> StreakInfo {
        let today = DayKey.date(todayKey) ?? Date()
        if entry(todayKey).done.contains(id) {
            return StreakInfo(count: exerciseStreak(id, until: today), active: true)
        }
        return StreakInfo(count: exerciseStreak(id, until: DayKey.shift(today, days: -1)), active: false)
    }

    // MARK: - Import / Export (kompatibel zur Web-App)

    func exportJSON() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        guard let data = try? encoder.encode(entries) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }

    enum ImportError: LocalizedError {
        case invalid
        var errorDescription: String? { "Das ist kein gültiger RückenFit-Export. Bitte den kompletten Text aus der Web-App einfügen." }
    }

    /// Übernimmt Tage aus einem Export; vorhandene Tage werden durch die
    /// importierten ersetzt. Gibt die Zahl der übernommenen Tage zurück.
    @discardableResult
    func importJSON(_ text: String) throws -> Int {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let parsed = try? JSONDecoder().decode([String: DayEntry].self, from: data) else {
            throw ImportError.invalid
        }
        var count = 0
        for (key, value) in parsed where !value.isEmpty && DayKey.date(key) != nil {
            entries[key] = value
            count += 1
        }
        save()
        return count
    }

    func eraseAll() {
        entries = [:]
        save()
    }
}

import Foundation

/// Was der Timer bei einer Übung macht – dieselben Vorgaben wie in der Web-App (TIMER_PLANS in index.html).
/// Immer die größere Zahl aus den Hinweisen; lässt sich in der App je Übung einstellen.
struct TimerPlan: Equatable {
    /// hold = halten (secs), reps = Wiederholungen im Takt (pace = Sekunden je Wiederholung), time = Minuten
    enum Mode { case hold, reps, time }
    /// each = erst rechts, dann links; alternating = abwechselnd (reps gilt je Seite)
    enum Side { case each, alternating }
    /// Ansage im Takt: Wort und Anteil an der Wiederholung
    struct Beat: Equatable {
        let word: String
        let share: Double
        init(_ word: String, _ share: Double) { self.word = word; self.share = share }
    }

    var mode: Mode
    var min: Int = 0
    var sets: Int = 1
    /// 5-3-1: so viele Halte-Wiederholungen je Satz
    var series: [Int]? = nil
    var secs: Int = 0
    var reps: Int = 0
    var pace: Int = 0
    /// Pause zwischen Sätzen
    var rest: Int = 0
    /// Kurz lösen zwischen Halte-Wiederholungen
    var gap: Int = 0
    var side: Side? = nil
    var beats: [Beat] = []
    /// Bewegung des Männchens, das im Takt mitmacht
    var figure: String? = nil

    static let ready = 5
    static let sideSwitch = 5

    static let all: [String: TimerPlan] = [
        "gehen": TimerPlan(mode: .time, min: 30),
        "cycling": TimerPlan(mode: .time, min: 30),
        "rudergeraet": TimerPlan(mode: .time, min: 10),
        "transversus": TimerPlan(mode: .hold, sets: 10, secs: 10, rest: 4),
        "becken_kippen": TimerPlan(mode: .reps, sets: 1, reps: 10, pace: 5, rest: 20, beats: [.init("kippen", 0.3), .init("aufrichten", 0.3), .init("bleiben", 0.4)]),
        "bauchatmung": TimerPlan(mode: .reps, sets: 1, reps: 12, pace: 10, rest: 20, beats: [.init("einatmen", 0.4), .init("ausatmen", 0.6)]),
        "hueftbeuger": TimerPlan(mode: .hold, sets: 2, secs: 30, rest: 5, side: .each),
        "curl_up": TimerPlan(mode: .hold, series: [5, 3, 1], secs: 10, rest: 15, gap: 3),
        "seitplanke": TimerPlan(mode: .hold, sets: 3, secs: 30, rest: 10, side: .each),
        "vierfuessler_diagonal": TimerPlan(mode: .hold, series: [5, 3, 1], secs: 10, rest: 10, gap: 3, side: .each),
        "kaefer": TimerPlan(mode: .reps, sets: 3, reps: 8, pace: 6, rest: 20, side: .alternating, beats: [.init("strecken", 0.25), .init("halten", 0.5), .init("zurück", 0.25)]),
        "schulterbruecke": TimerPlan(mode: .reps, sets: 3, reps: 12, pace: 6, rest: 20, beats: [.init("hoch", 0.25), .init("halten", 0.5), .init("ablegen", 0.25)]),
        "kniebeugen": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 4, rest: 30, beats: [.init("runter", 0.5), .init("hoch", 0.5)], figure: "squat"),
        "rudern_band": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 5, rest: 30, beats: [.init("ziehen", 0.25), .init("halten", 0.4), .init("zurück", 0.35)]),
        "fersen_tippen": TimerPlan(mode: .reps, sets: 3, reps: 10, pace: 3, rest: 20, side: .alternating, beats: [.init("senken", 0.5), .init("zurück", 0.5)]),
        "planke": TimerPlan(mode: .hold, series: [5, 3, 1], secs: 10, rest: 15, gap: 3),
        "liegestuetze": TimerPlan(mode: .reps, sets: 3, reps: 12, pace: 4, rest: 30, beats: [.init("runter", 0.5), .init("hoch", 0.5)], figure: "pushup"),
        "beindrehen_seite": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 3, rest: 10, side: .each, beats: [.init("hoch", 0.5), .init("ab", 0.5)]),
        "beinpresse": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 4, rest: 60, beats: [.init("drücken", 0.5), .init("zurück", 0.5)]),
        "adduktoren": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 4, rest: 60, beats: [.init("zusammen", 0.5), .init("zurück", 0.5)]),
        "abduktoren": TimerPlan(mode: .reps, sets: 3, reps: 15, pace: 4, rest: 60, beats: [.init("auseinander", 0.5), .init("zurück", 0.5)]),
        "rudern_seilzug": TimerPlan(mode: .reps, sets: 3, reps: 12, pace: 4, rest: 60, beats: [.init("ziehen", 0.5), .init("zurück", 0.5)]),
        "latzug": TimerPlan(mode: .reps, sets: 3, reps: 12, pace: 4, rest: 60, beats: [.init("ziehen", 0.5), .init("zurück", 0.5)]),
        "stretching": TimerPlan(mode: .time, min: 10),
        "oberschenkel_hinten": TimerPlan(mode: .hold, sets: 2, secs: 45, rest: 5, side: .each),
        "oberschenkel_vorne": TimerPlan(mode: .hold, sets: 2, secs: 45, rest: 5, side: .each),
        "gesaess_dehnung": TimerPlan(mode: .hold, sets: 2, secs: 45, rest: 5, side: .each),
        "wade": TimerPlan(mode: .hold, sets: 2, secs: 45, rest: 5, side: .each),
        "stretching_seite": TimerPlan(mode: .hold, sets: 2, secs: 30, rest: 5, side: .each),
        "pilates": TimerPlan(mode: .time, min: 30),
        "yoga": TimerPlan(mode: .time, min: 30),
    ]

    // MARK: Ablauf

    /// Abschnitte nacheinander: Vorlauf, Arbeit, Pause. Aus der verstrichenen Zeit ergibt sich alles.
    func segments() -> [TimerSegment] {
        var out: [TimerSegment] = []
        var t = 0.0
        func add(_ kind: TimerSegment.Kind, _ duration: Int, side: String? = nil, set: Int = 1, hold: Int = 1, holds: Int = 1) {
            guard duration > 0 else { return }
            out.append(TimerSegment(kind: kind, start: t, duration: Double(duration), side: side, set: set, hold: hold, holds: holds))
            t += Double(duration)
        }
        if mode == .time { add(.work, min * 60); return out }

        add(.ready, TimerPlan.ready)
        let blocks = series ?? Array(repeating: 1, count: sets)
        let sides: [String?] = side == .each ? ["rechts", "links"] : [nil]
        for (i, holds) in blocks.enumerated() {
            for (k, s) in sides.enumerated() {
                if mode == .reps {
                    add(.work, reps * (side == .alternating ? 2 : 1) * pace, side: s, set: i + 1)
                } else {
                    for h in 1...Swift.max(1, holds) {
                        add(.work, secs, side: s, set: i + 1, hold: h, holds: holds)
                        if h < holds { add(.gap, gap) }
                    }
                }
                if k < sides.count - 1 { add(.sideSwitch, TimerPlan.sideSwitch) }
            }
            if i < blocks.count - 1 { add(.rest, side == .each ? Swift.max(rest, TimerPlan.sideSwitch) : rest) }
        }
        return out
    }

    var total: Double { segments().last.map { $0.start + $0.duration } ?? 0 }
    var setCount: Int { series?.count ?? sets }

    // MARK: Texte

    /// "3 × 30 Sek. je Seite"
    var text: String {
        let perSide = side == nil ? "" : " je Seite"
        switch mode {
        case .time: return "\(min) Min."
        case .hold: return (series.map { $0.map { String($0) }.joined(separator: "-") } ?? String(sets)) + " × \(secs) Sek." + perSide
        case .reps: return (sets > 1 ? "\(sets) × \(reps)" : "\(reps) Wdh.") + perSide
        }
    }

    /// Mit Gesamtdauer, für die Liste
    var rowText: String {
        mode == .time ? text : text + " · \(Swift.max(1, Int((total / 60).rounded()))) Min."
    }

    // MARK: Einstellen

    enum Field: String, CaseIterable, Identifiable {
        case sets, reps, secs, min, pace, rest
        var id: String { rawValue }

        var label: String {
            switch self {
            case .sets: return "Sätze"
            case .reps: return "Wdh. je Satz"
            case .secs: return "Halten"
            case .min: return "Dauer"
            case .pace: return "Tempo je Wdh."
            case .rest: return "Pause"
            }
        }
        var unit: String {
            switch self {
            case .sets, .reps: return ""
            case .min: return " Min."
            case .secs, .pace, .rest: return " Sek."
            }
        }
        var range: ClosedRange<Int> {
            switch self {
            case .sets: return 1...12
            case .reps: return 1...50
            case .secs: return 5...300
            case .min: return 1...180
            case .pace: return 2...15
            case .rest: return 0...180
            }
        }
        var step: Int {
            switch self {
            case .sets, .reps, .pace: return 1
            case .secs, .min, .rest: return 5
            }
        }
    }

    var fields: [Field] {
        switch mode {
        case .time: return [.min]
        case .hold: return series == nil ? [.sets, .secs, .rest] : [.secs, .rest]
        case .reps: return [.sets, .reps, .pace, .rest]
        }
    }

    subscript(field: Field) -> Int {
        get {
            switch field {
            case .sets: return sets
            case .reps: return reps
            case .secs: return secs
            case .min: return min
            case .pace: return pace
            case .rest: return rest
            }
        }
        set {
            let v = Swift.min(field.range.upperBound, Swift.max(field.range.lowerBound, newValue))
            switch field {
            case .sets: sets = v
            case .reps: reps = v
            case .secs: secs = v
            case .min: min = v
            case .pace: pace = v
            case .rest: rest = v
            }
        }
    }

    /// Ein Schritt auf das nächste Vielfache
    mutating func change(_ field: Field, up: Bool) {
        let v = self[field], s = field.step
        self[field] = up ? (v / s) * s + s : ((v + s - 1) / s) * s - s
    }
}

struct TimerSegment: Equatable {
    enum Kind { case ready, work, gap, sideSwitch, rest }
    let kind: Kind
    let start: Double
    let duration: Double
    let side: String?
    let set: Int
    let hold: Int
    let holds: Int
}

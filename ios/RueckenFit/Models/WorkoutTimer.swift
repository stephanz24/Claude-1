import AVFoundation
import Observation
import SwiftUI
import UIKit

/// Läuft eine Übung mit: antippen, mitmachen, am Ende ist sie abgehakt.
/// Alles ergibt sich aus der Uhrzeit, dadurch bleibt der Timer auch nach einer Unterbrechung genau.
@Observable
final class WorkoutTimer {
    struct Run {
        let exercise: Exercise
        let plan: TimerPlan
        let segments: [TimerSegment]
        let total: Double
        /// Verstrichene Sekunden bis zum letzten Start
        var base: Double = 0
        /// nil = angehalten
        var startedAt: Date? = Date()
        var openedAt = Date()
    }

    struct Finish {
        let what: String
        let streak: String?
        let done: Int
        let total: Int
        let next: Exercise?
    }

    /// Was gerade zu sehen ist
    struct Frame {
        var isWork = false
        /// Balken 0 … 1: füllt sich bei der Arbeit, läuft in der Pause leer
        var bar = 0.0
        var left = ""
        var number = ""
        var isClock = false
        var side = ""
        var of = ""
        var cue = ""
        /// Fortschritt je Arbeits-Abschnitt
        var pills: [Pill] = []
        /// Kleiner Hüpfer der Zahl bei jeder Wiederholung
        var bump = 0.0
    }
    struct Pill { let fraction: Double; let gapBefore: Bool }

    private(set) var run: Run?
    private(set) var finish: Finish?
    private(set) var soundOn: Bool
    /// Eigene Einstellungen je Übung – getrennt von den Trainingsdaten
    private var overrides: [String: [String: Int]]

    @ObservationIgnored private let store: Store
    @ObservationIgnored private let sounds = TimerSounds()
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var lastSegment = -1
    @ObservationIgnored private var lastSecond = -1
    @ObservationIgnored private var lastBeat = -1
    private var praise = ""

    private static let plansKey = "timer-einstellungen"
    private static let mutedKey = "timer-stumm"
    private static let runKey = "timer-lauf"
    private static let praises = ["Stark!", "Sauber!", "Weiter so!", "Läuft!", "Super gehalten!", "Klasse!"]

    init(store: Store) {
        self.store = store
        overrides = UserDefaults.standard.dictionary(forKey: Self.plansKey) as? [String: [String: Int]] ?? [:]
        soundOn = !UserDefaults.standard.bool(forKey: Self.mutedKey)
    }

    // MARK: Pläne

    func plan(_ id: String) -> TimerPlan? {
        guard var plan = TimerPlan.all[id] else { return nil }
        for field in plan.fields {
            if let value = overrides[id]?[field.rawValue] { plan[field] = value }
        }
        return plan
    }

    func save(_ plan: TimerPlan, for id: String) {
        guard let standard = TimerPlan.all[id] else { return }
        var own: [String: Int] = [:]
        for field in plan.fields where plan[field] != standard[field] { own[field.rawValue] = plan[field] }
        overrides[id] = own.isEmpty ? nil : own
        UserDefaults.standard.set(overrides, forKey: Self.plansKey)
    }

    func toggleSound() {
        soundOn.toggle()
        UserDefaults.standard.set(!soundOn, forKey: Self.mutedKey)
        if soundOn { sounds.play(.rep) }
    }

    // MARK: Bedienen

    func start(_ id: String, at seconds: Double = 0) { begin(id, base: seconds, startedAt: Date()) }

    private func begin(_ id: String, base: Double, startedAt: Date?) {
        guard let exercise = Catalog.exercises.first(where: { $0.id == id }), let plan = plan(id) else { return }
        let segments = plan.segments()
        finish = nil
        lastSegment = -1; lastSecond = -1; lastBeat = -1
        run = Run(exercise: exercise, plan: plan, segments: segments, total: plan.total, base: base, startedAt: startedAt)
        UIApplication.shared.isIdleTimerDisabled = true
        startTicker()
        persist()
        tick()
    }

    func close() {
        ticker?.invalidate()
        ticker = nil
        run = nil
        finish = nil
        persist()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func toggle() {
        // Ein Doppeltipp beim Öffnen soll nicht gleich anhalten
        guard let run, finish == nil, Date().timeIntervalSince(run.openedAt) > 0.5 else { return }
        if run.startedAt == nil { resume() } else { pause() }
    }

    func pause() {
        guard let current = run, finish == nil, current.startedAt != nil else { return }
        run?.base = position(at: Date())
        run?.startedAt = nil
        persist()
    }

    func resume() {
        guard let current = run, finish == nil, current.startedAt == nil else { return }
        run?.startedAt = Date()
        persist()
        tick()
    }

    func skip() {
        guard let run, finish == nil else { return }
        let s = run.segments[segmentIndex(at: position(at: Date()))]
        seek(s.start + s.duration)
    }

    func back() {
        guard let run, finish == nil else { return }
        let pos = position(at: Date())
        var i = segmentIndex(at: pos)
        if run.segments[i].kind != .work || pos - run.segments[i].start < 2 {
            repeat { i -= 1 } while i > 0 && run.segments[i].kind != .work
        }
        seek(run.segments[max(0, i)].start)
    }

    private func seek(_ position: Double) {
        run?.base = position
        if run?.startedAt != nil { run?.startedAt = Date() }
        persist()
        tick()
    }

    func finishNow() { complete(at: Date()) }

    /// App geht in den Hintergrund: Halte- und Takt-Übungen warten, Gehen & Co. laufen weiter
    func enteredBackground() {
        if let run, run.plan.mode != .time { pause() }
    }

    func becameActive() {
        guard run != nil, finish == nil else { return }
        UIApplication.shared.isIdleTimerDisabled = true
        tick()
    }

    // MARK: Gehen & Co. überstehen auch ein Beenden der App

    private func persist() {
        let defaults = UserDefaults.standard
        guard let run, finish == nil, run.plan.mode == .time else { defaults.removeObject(forKey: Self.runKey); return }
        var saved: [String: Any] = ["id": run.exercise.id, "base": run.base]
        if let s = run.startedAt { saved["startedAt"] = s }
        defaults.set(saved, forKey: Self.runKey)
    }

    func restore() {
        guard run == nil, let saved = UserDefaults.standard.dictionary(forKey: Self.runKey),
              let id = saved["id"] as? String, let base = saved["base"] as? Double,
              TimerPlan.all[id]?.mode == .time else { return }
        let startedAt = saved["startedAt"] as? Date
        if let startedAt, Date().timeIntervalSince(startedAt) > 6 * 3600 {
            UserDefaults.standard.removeObject(forKey: Self.runKey)
            return
        }
        begin(id, base: base, startedAt: startedAt)
    }

    // MARK: Ablauf

    private func position(at date: Date) -> Double {
        guard let run else { return 0 }
        return run.base + (run.startedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

    private func segmentIndex(at position: Double) -> Int {
        guard let run else { return 0 }
        return run.segments.lastIndex { $0.start <= position } ?? 0
    }

    private func startTicker() {
        ticker?.invalidate()
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    /// Töne, Vibration und das Ende – das Bild rechnet sich die Ansicht selbst aus
    private func tick() {
        guard let run, finish == nil, let startedAt = run.startedAt else { return }
        let pos = position(at: Date())
        if pos >= run.total {
            complete(at: startedAt.addingTimeInterval(run.total - run.base))
            return
        }
        let i = segmentIndex(at: pos), s = run.segments[i]
        let elapsed = pos - s.start, left = s.duration - elapsed

        if i != lastSegment {
            let first = lastSegment < 0
            lastSegment = i; lastSecond = -1; lastBeat = -1
            switch s.kind {
            case .work: feel(.go, .heavy)
            case .gap: feel(.rep, .light)
            case .ready where first: break
            default:
                praise = Self.praises.randomElement() ?? ""
                feel(.rest, .medium)
            }
        }
        let second = Int((left - 0.001).rounded(.up)), newSecond = second != lastSecond
        lastSecond = second
        if s.kind == .work {
            if run.plan.mode == .reps {
                let r = rep(run.plan, s, elapsed)
                let key = r.index * 10 + r.beat
                if key != lastBeat {
                    if lastBeat >= 0 { if r.beat == 0 { feel(.rep, .light) } else { feel(.beat, nil) } }
                    lastBeat = key
                }
            } else if run.plan.mode == .hold, newSecond, second <= 3, elapsed > 0.5 {
                feel(.tick, nil)
            }
        } else if newSecond, second <= 3, s.kind != .gap {
            feel(.tick, nil)
        }
    }

    private func feel(_ sound: TimerSounds.Sound, _ impact: UIImpactFeedbackGenerator.FeedbackStyle?) {
        if soundOn { sounds.play(sound) }
        if let impact { UIImpactFeedbackGenerator(style: impact).impactOccurred() }
    }

    private func rep(_ p: TimerPlan, _ s: TimerSegment, _ elapsed: Double) -> (index: Int, share: Double, beat: Int) {
        let pace = Double(p.pace)
        let count = Int((s.duration / pace).rounded())
        let index = min(count - 1, Int(elapsed / pace))
        let share = min(1, max(0, elapsed / pace - Double(index)))
        var beat = 0, sum = 0.0
        while beat < p.beats.count - 1, share >= sum + p.beats[beat].share - 1e-9 {
            sum += p.beats[beat].share
            beat += 1
        }
        return (index, share, beat)
    }

    /// Bild zum Zeitpunkt `date`
    func frame(at date: Date) -> Frame {
        var f = Frame()
        guard let run else { return f }
        let p = run.plan
        let pos = min(run.total, position(at: date))
        let i = segmentIndex(at: pos), s = run.segments[i]
        let elapsed = pos - s.start, left = s.duration - elapsed
        let share = min(1, elapsed / s.duration)

        f.isWork = s.kind == .work
        f.bar = f.isWork ? share : 1 - share
        f.left = "noch " + Self.clock(run.total - pos)

        var previous: TimerSegment?
        for (j, q) in run.segments.enumerated() where q.kind == .work {
            let gap = previous.map { q.set != $0.set || (q.holds > 1 && q.side != $0.side) } ?? false
            f.pills.append(Pill(fraction: j < i ? 1 : j == i ? share : 0, gapBefore: gap))
            previous = q
        }
        if f.pills.count < 2 { f.pills = [] }

        switch s.kind {
        case .work:
            f.side = s.side.map { $0 == "rechts" ? "Rechte Seite" : "Linke Seite" } ?? ""
            switch p.mode {
            case .reps:
                let r = rep(p, s, elapsed)
                let alternating = p.side == .alternating
                if alternating { f.side = r.index % 2 == 0 ? "Rechts" : "Links" }
                f.number = String(alternating ? r.index / 2 + 1 : r.index + 1)
                f.of = "von \(p.reps)" + (alternating ? " je Seite" : "")
                f.cue = p.beats.isEmpty ? "" : p.beats[r.beat].word
                f.bump = max(0, 1 - r.share * Double(p.pace) / 0.28)
            case .time:
                let secs = Int(elapsed)
                f.number = "\(secs / 60):" + String(format: "%02d", secs % 60)
                f.isClock = true
                f.of = "von \(p.min) Min."
                f.cue = share >= 0.9 ? "Gleich geschafft!" : share >= 0.5 && share < 0.55 ? "Halbzeit!" : ""
            case .hold:
                f.number = String(max(1, Int(elapsed.rounded(.up))))
                f.of = "von \(p.secs) Sek."
                if left <= 5, s.duration > 10 { f.cue = "Gleich geschafft!" }
                else if s.holds > 1 { f.cue = "\(s.hold). von \(s.holds) Mal" }
                else if share >= 0.5, share < 0.62, s.duration >= 20 { f.cue = "Halbzeit!" }
                else { f.cue = "Halten" }
            }
        default:
            f.number = String(max(1, Int((left - 0.001).rounded(.up))))
            switch s.kind {
            case .ready: f.side = "Mach Dich bereit"
            case .sideSwitch: f.side = "Seite wechseln"
            case .gap: f.side = "Kurz lösen"
            default: f.side = praise + " Pause"
            }
            if s.kind != .gap, i + 1 < run.segments.count {
                let n = run.segments[i + 1]
                var parts: [String] = []
                if let side = n.side { parts.append(side == "rechts" ? "rechte Seite" : "linke Seite") }
                if p.setCount > 1 { parts.append("Satz \(n.set) von \(p.setCount)") }
                if !parts.isEmpty { f.cue = "Gleich: " + parts.joined(separator: "\n") }
            }
        }
        if run.startedAt == nil {
            f.side = "Angehalten"
            f.cue = "Tippen zum Weitermachen"
            f.bump = 0
        }
        return f
    }

    /// Stand des Ablaufs für das Video
    struct Moment {
        let index: Int
        let kind: TimerSegment.Kind
        let elapsed: Double
        let plan: TimerPlan
        /// Seite, die gerade dran ist – in der Pause schon die nächste
        let side: String?
        let paused: Bool
    }

    func moment(at date: Date) -> Moment? {
        guard let run, finish == nil else { return nil }
        let pos = min(run.total, position(at: date))
        let i = segmentIndex(at: pos), s = run.segments[i]
        let next = run.segments[i...].first { $0.kind == .work } ?? s
        return Moment(index: i, kind: s.kind, elapsed: pos - s.start, plan: run.plan, side: next.side, paused: run.startedAt == nil)
    }

    static func clock(_ seconds: Double) -> String {
        let s = max(0, Int((seconds - 0.001).rounded(.up)))
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }

    // MARK: Geschafft

    private func complete(at end: Date) {
        guard let run, finish == nil else { return }
        ticker?.invalidate()
        ticker = nil
        store.refreshToday()
        let id = run.exercise.id
        let before = store.streakInfo(id).count
        store.markDone(id, on: DayKey.key(end))

        let today = store.todayKey
        let s = store.streakInfo(id)
        var streak: String?
        if s.active, s.count >= 2 {
            streak = "🔥 \(s.count) Tage am Stück"
            if s.count > before, Catalog.milestones.contains(s.count) {
                streak! += " – " + (Catalog.milestoneTitles[s.count] ?? "Serien-Held")
            }
        }
        finish = Finish(what: run.exercise.name + " · " + run.plan.text, streak: streak,
                        done: store.entry(today).requiredDone(for: today), total: Catalog.requiredTotal(today),
                        next: nextExercise(after: id))
        persist()
        UIApplication.shared.isIdleTimerDisabled = false
        if soundOn { sounds.play(.win) }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    /// Nächste offene Kern-Übung in der Reihenfolge der Liste
    private func nextExercise(after id: String) -> Exercise? {
        var done = Set(store.entry(store.todayKey).done)
        if done.contains("cycling") { done.insert("gehen") }
        let at = Catalog.exercises.firstIndex { $0.id == id } ?? 0
        let open = Catalog.exercises.enumerated().filter { $0.element.level == .kern && !done.contains($0.element.id) }
        return (open.first { $0.offset > at } ?? open.first)?.element
    }
}

/// Kurze, freundliche Töne – laufende Musik spielt weiter, der Stummschalter gilt
final class TimerSounds {
    enum Sound: CaseIterable { case go, rest, tick, rep, beat, win }
    private struct Note { let frequency: Double; let at: Double; let length: Double; let volume: Double }

    private var players: [Sound: AVAudioPlayer] = [:]
    private var sessionReady = false

    func play(_ sound: Sound) {
        if !sessionReady {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            sessionReady = true
        }
        if players[sound] == nil {
            players[sound] = try? AVAudioPlayer(data: Self.wav(Self.notes(sound)))
        }
        guard let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    private static func notes(_ sound: Sound) -> [Note] {
        switch sound {
        case .go: return [Note(frequency: 660, at: 0, length: 0.12, volume: 0.5), Note(frequency: 990, at: 0.1, length: 0.26, volume: 0.6)]
        case .rest: return [Note(frequency: 660, at: 0, length: 0.14, volume: 0.5), Note(frequency: 440, at: 0.12, length: 0.28, volume: 0.5)]
        case .tick: return [Note(frequency: 520, at: 0, length: 0.08, volume: 0.35)]
        case .rep: return [Note(frequency: 780, at: 0, length: 0.09, volume: 0.4)]
        case .beat: return [Note(frequency: 440, at: 0, length: 0.06, volume: 0.18)]
        case .win:
            let tones: [Double] = [523, 659, 784, 1047]
            return tones.enumerated().map { Note(frequency: $0.element, at: Double($0.offset) * 0.11, length: $0.offset == 3 ? 0.6 : 0.2, volume: 0.5) }
        }
    }

    /// Töne als kleine WAV-Datei im Speicher (Mono, 16 Bit)
    private static func wav(_ notes: [Note]) -> Data {
        let rate = 22_050.0
        let length = notes.map { $0.at + $0.length }.max() ?? 0
        var samples = [Double](repeating: 0, count: Int(length * rate) + 1)
        for note in notes {
            let first = Int(note.at * rate), count = Int(note.length * rate)
            for i in 0..<count where first + i < samples.count {
                let t = Double(i) / rate
                let attack = min(1, t / 0.012)
                let decay = exp(-5 * t / note.length)
                let phase = 2 * Double.pi * note.frequency * t
                let wave = sin(phase) + 0.12 * sin(3 * phase)
                samples[first + i] += wave * attack * decay * note.volume
            }
        }
        var data = Data()
        func append(_ text: String) { data.append(contentsOf: Array(text.utf8)) }
        func append32(_ v: Int) { withUnsafeBytes(of: UInt32(v).littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ v: Int) { withUnsafeBytes(of: UInt16(v).littleEndian) { data.append(contentsOf: $0) } }
        let bytes = samples.count * 2
        append("RIFF"); append32(36 + bytes); append("WAVEfmt ")
        append32(16); append16(1); append16(1); append32(Int(rate)); append32(Int(rate) * 2); append16(2); append16(16)
        append("data"); append32(bytes)
        for s in samples {
            let v = Int16(max(-1, min(1, s)) * 32_000)
            withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) }
        }
        return data
    }
}

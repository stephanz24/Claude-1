import SwiftUI

/// Weiße Karte mit abgerundeten Ecken – das Grundelement aller Ansichten
struct Card<Content: View>: View {
    var title: String? = nil
    var subtitle: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title {
                Text(title).font(.headline)
            }
            if let subtitle {
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

/// Kopfzeile wie in der Web-App: Name links, Datum rechts
struct AppHeader: View {
    let date: Date

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            (Text("Rücken") + Text("Fit").foregroundStyle(Theme.green))
                .font(.title.weight(.bold))
            Spacer()
            Text(DayKey.headerText(date))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
}

/// Kleine Zwischenüberschrift in Großbuchstaben
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .kerning(0.6)
            .foregroundStyle(.secondary)
            .padding(.top, 14)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Gefühls-Skala 1–10 als zwei Reihen mit fünf Feldern
struct FeelScale: View {
    let value: Int?
    let onSelect: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    var body: some View {
        VStack(spacing: 8) {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(1...10, id: \.self) { i in
                    let selected = value == i
                    Button { onSelect(i) } label: {
                        Text("\(i)")
                            .font(.title3.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fit)
                            .background(selected ? Theme.green : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? Theme.green : Theme.line, lineWidth: 1.5))
                            .foregroundStyle(selected ? Color.white : Color.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            HStack {
                Text("schlecht")
                Spacer()
                Text("super")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

/// Eine Übung mit rundem Häkchen-Feld, Symbol und Serien-Flamme
struct ExerciseRow: View {
    let exercise: Exercise
    let done: Bool
    var streak: Store.StreakInfo? = nil
    /// Frühere (stillgelegte) Übung – grau
    var retired: Bool = false
    /// Gesetzt: Antippen der Zeile startet den Timer, nur der Kreis hakt ab
    var timerText: String? = nil
    var onStart: (() -> Void)? = nil
    let action: () -> Void

    private static let chipBackground = Color.adaptive(light: 0xFFF1E6, dark: 0x4A2A17)
    private static let chipText = Color.adaptive(light: 0xA8461A, dark: 0xFFC59E)
    private static let chipBorder = Color.adaptive(light: 0xE0956A, dark: 0xB8683C)

    var body: some View {
        if let onStart {
            HStack(spacing: 0) {
                Button(action: action) {
                    circle
                        .padding(.trailing, 12)
                        .padding(.leading, 4)
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(exercise.name + " abhaken")
                .accessibilityAddTraits(done ? .isSelected : [])
                Button(action: onStart) {
                    details.padding(.vertical, 10).contentShape(Rectangle())
                }
                .accessibilityHint("Startet den Timer")
            }
            .fixedSize(horizontal: false, vertical: true)
            .buttonStyle(.plain)
        } else {
            Button(action: action) {
                HStack(spacing: 12) { circle; details }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var circle: some View {
        ZStack {
            Circle().stroke(done ? (retired ? Color.secondary : Theme.green) : Theme.line, lineWidth: 2)
            if done {
                Circle().fill(retired ? Color.secondary : Theme.green)
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 30, height: 30)
    }

    private var details: some View {
        HStack(spacing: 12) {
            ExerciseIcon(id: exercise.id)
                .grayscale(retired ? 1 : 0)
                .opacity(retired ? 0.45 : (done ? 0.55 : 1))

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(exercise.name)
                        .font(.body.weight(.medium))
                        .strikethrough(done)
                        .foregroundStyle(done ? Color.secondary : Color.primary)
                    if let level = exercise.level {
                        LevelChip(level: level)
                            .opacity(done ? 0.6 : 1)
                    }
                    if let streak, streak.count >= 2 {
                        streakChip(streak)
                    }
                }
                if let hint = exercise.hint {
                    Text(hint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if let timerText {
                    Label(timerText, systemImage: "play.fill")
                        .labelStyle(TimerLabelStyle())
                        .opacity(done ? 0.55 : 1)
                        .padding(.top, 5)
                }
            }
            Spacer(minLength: 0)
        }
    }

    /// 🔥 = Serie läuft, ⏳ = Serie bis gestern, heute abhaken zum Fortsetzen
    private func streakChip(_ streak: Store.StreakInfo) -> some View {
        Text("🔥 \(streak.count)" + (streak.active ? "" : " ⏳"))
            .font(.caption2.weight(.bold))
            .foregroundStyle(Self.chipText)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(streak.active ? Self.chipBackground : Color.clear, in: Capsule())
            .overlay(
                Capsule().strokeBorder(streak.active ? Color.clear : Self.chipBorder,
                                       style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
            )
            .fixedSize()
            .accessibilityLabel(streak.active
                ? "\(streak.count) Tage am Stück"
                : "Serie von \(streak.count) Tagen, heute abhaken zum Fortsetzen")
    }
}

/// Grüne Pille "▶ 3 × 30 Sek. je Seite · 4 Min."
struct TimerLabelStyle: LabelStyle {
    private static let ink = Color.adaptive(light: 0x1C7A5A, dark: 0x7FD6B5)

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.font(.system(size: 9, weight: .bold))
            configuration.title.font(.caption.weight(.bold))
        }
        .foregroundStyle(Self.ink)
        .padding(.horizontal, 11)
        .padding(.vertical, 5)
        .background(Theme.green.opacity(0.13), in: Capsule())
    }
}

/// Die komplette Übungsliste für einen Tag: Aufwärmen, Mobilisieren, Kräftigen, Dehnen, Workouts.
/// Stillgelegte Übungen erscheinen nur, wenn sie an diesem Tag abgehakt sind – zum Korrigieren.
struct ExerciseList: View {
    let key: String
    var showStreaks: Bool = false
    /// Heute: Antippen startet den Timer. Beim Nachtragen wird nur abgehakt.
    var startsTimer: Bool = false
    @Environment(Store.self) private var store
    @Environment(Celebration.self) private var celebration
    @Environment(WorkoutTimer.self) private var workout

    var body: some View {
        let entry = store.entry(key)
        let exercises = Catalog.exercises
        let retiredDone = Catalog.retired.filter { entry.done.contains($0.id) }
        VStack(spacing: 0) {
            ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                let group = Catalog.group(exercise)
                if index == 0 || Catalog.group(exercises[index - 1]) != group {
                    SectionLabel(group.label)
                } else {
                    Divider()
                }
                ExerciseRow(exercise: exercise,
                            done: entry.done.contains(exercise.id),
                            streak: showStreaks ? store.streakInfo(exercise.id) : nil,
                            timerText: startsTimer ? workout.plan(exercise.id)?.rowText : nil,
                            onStart: startsTimer ? { workout.start(exercise.id) } : nil) {
                    let before = store.streakInfo(exercise.id).count
                    store.toggleExercise(exercise.id, on: key)
                    celebration.check(store: store, exerciseID: exercise.id, before: before)
                }
            }
            if !retiredDone.isEmpty {
                SectionLabel("Frühere Übungen")
                ForEach(retiredDone) { exercise in
                    ExerciseRow(exercise: exercise, done: true, retired: true,
                                action: { store.toggleExercise(exercise.id, on: key) })
                }
            }
        }
    }
}

/// Markierung: ★ Kern / optional / 🏋️ Studio
struct LevelChip: View {
    let level: Exercise.Level
    private static let studioBackground = Color(hex: 0x3570C9).opacity(0.14)
    private static let studioText = Color.adaptive(light: 0x2D5FA8, dark: 0x8FB6F0)

    var body: some View {
        switch level {
        case .kern:
            chip("★ Kern").foregroundStyle(.white).background(Theme.green, in: Capsule())
        case .optional:
            chip("optional").foregroundStyle(.secondary).overlay(Capsule().strokeBorder(Theme.line, lineWidth: 1))
        case .studio:
            chip("🏋️ Studio").foregroundStyle(Self.studioText).background(Self.studioBackground, in: Capsule())
        }
    }

    private func chip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .fixedSize()
    }
}

/// Erklärung der Markierungen über der Liste
struct LevelLegend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                LevelChip(level: .kern)
                Text("täglich, Dein Tages-Soll (30 Min. Gehen + ca. 35 Min. Übungen)")
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 14) {
                HStack(spacing: 6) { LevelChip(level: .optional); Text("wenn Zeit ist") }
                HStack(spacing: 6) { LevelChip(level: .studio); Text("nur mit Gerät") }
            }
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eingabe "Stehen am Stück" – leer lassen = kein Wert
struct StandField: View {
    let key: String
    @Environment(Store.self) private var store
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text("🧍 Stehen am Stück").font(.subheadline.weight(.medium))
                Text("Minuten, ohne Nachwehen").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            TextField("–", text: $text)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(.body.weight(.semibold))
                .frame(width: 64)
                .padding(.vertical, 7)
                .padding(.horizontal, 8)
                .background(Theme.background, in: RoundedRectangle(cornerRadius: 10))
                .focused($focused)
                .onChange(of: text) { _, new in
                    let digits = String(new.filter { $0.isASCII && $0.isNumber }.prefix(4))
                    if digits != new { text = digits; return }
                    store.setStandMin(digits.isEmpty ? nil : min(1440, Int(digits) ?? 0), on: key)
                }
            if focused {
                // Ziffernblock hat keine Eingabetaste
                Button("Fertig") { focused = false }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.stand)
            } else {
                Text("Min.").font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(focused ? Theme.stand : Theme.line, lineWidth: 1.5))
        .padding(.top, 10)
        .onAppear { text = stored(key) }
        .onChange(of: key) { _, new in text = stored(new) }
        // Wert wurde woanders geändert (z. B. im Nachtrag für heute)
        .onChange(of: store.entry(key).standMin) { _, _ in
            if !focused { text = stored(key) }
        }
    }

    private func stored(_ key: String) -> String {
        store.entry(key).standMin.map(String.init) ?? ""
    }
}

/// "Wochenziel: 24 Min. · Ø der letzten 7 Tage …"
struct StandGoalText: View {
    @Environment(Store.self) private var store

    var body: some View {
        Group {
            if let w = store.standWeek() {
                let goal = Text("\(w.goal) Min.").foregroundColor(Theme.stand).bold()
                Text("Wochenziel: ") + goal + Text(detail(w))
            } else {
                Text("Trag ein paar Tage ein – dann gibt es hier Dein Wochenziel.")
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }

    private func detail(_ w: Store.StandWeek) -> String {
        let dayWord = w.days == 1 ? "Tag" : "Tage"
        return " · Ø der letzten 7 Tage \(w.average.germanMinutes) Min. (\(w.days) \(dayWord)) + 10 %"
    }
}

/// Ein Notiz-Chip (Schmerzmittel, Voltaren, …)
struct FactorChip: View {
    let factor: Factor
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Circle()
                    .fill(selected ? factor.color : Theme.line)
                    .frame(width: 10, height: 10)
                Text(factor.icon + " " + factor.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(selected ? factor.color.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? factor.color : Theme.line, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Alle Notiz-Chips für einen Tag
struct FactorChips: View {
    let key: String
    @Environment(Store.self) private var store

    var body: some View {
        let entry = store.entry(key)
        VStack(spacing: 8) {
            ForEach(Catalog.factors) { factor in
                FactorChip(factor: factor, selected: entry.factors.contains(factor.id)) {
                    store.toggleFactor(factor.id, on: key)
                }
            }
        }
    }
}

/// Fortschrittsbalken "n von 13 Übungen"
struct ProgressRow: View {
    let done: Int
    let total: Int

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.line)
                    Capsule()
                        .fill(Theme.green)
                        .frame(width: geo.size.width * CGFloat(done) / CGFloat(max(1, total)))
                        .animation(.easeOut(duration: 0.25), value: done)
                }
            }
            .frame(height: 8)
            if done == total {
                Text("🎉 Alle Übungen geschafft – stark!")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.green)
            } else {
                Text("\(done) von \(total) Übungen")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 14)
    }
}

extension Double {
    /// 21.0 → "21", 21.35 → "21,4"
    var germanMinutes: String {
        let r = (self * 10).rounded() / 10
        return r == r.rounded() ? String(Int(r)) : r.germanOneDecimal
    }

    /// 6.4 → "6,4"
    var germanOneDecimal: String {
        String(format: "%.1f", self).replacingOccurrences(of: ".", with: ",")
    }
}

import SwiftUI

/// Vollbild-Timer über allen Ansichten: Der ganze Bildschirm ist der Balken,
/// alle Tasten liegen unten in Reichweite des Daumens.
struct WorkoutTimerOverlay: View {
    @Environment(WorkoutTimer.self) private var workout

    var body: some View {
        ZStack {
            if let run = workout.run {
                Group {
                    if let finish = workout.finish {
                        TimerFinishView(finish: finish)
                    } else {
                        TimerPlayerView(run: run)
                    }
                }
                .foregroundStyle(.white)
                .dynamicTypeSize(...DynamicTypeSize.large)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.22), value: workout.run == nil)
    }
}

private extension Catalog.IconCategory {
    /// Etwas dunkler als die Symbolfarbe, damit weiße Schrift gut lesbar ist; dazu der dunkle Grund
    var timerColors: (fill: Color, ground: Color) {
        switch self {
        case .mobil: return (Color(hex: 0x08788E), Color(hex: 0x0A2D30))
        case .dehnen: return (Color(hex: 0x7A4FBB), Color(hex: 0x26233B))
        case .kraft: return (Color(hex: 0xB94F1E), Color(hex: 0x352315))
        case .workout: return (Color(hex: 0x2F66B8), Color(hex: 0x14283A))
        }
    }
}

// MARK: - Läuft

private struct TimerPlayerView: View {
    let run: WorkoutTimer.Run
    @Environment(WorkoutTimer.self) private var workout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showSettings = false

    private static let pauseColor = Color(hex: 0x35645A)
    private var paused: Bool { run.startedAt == nil }
    private var colors: (fill: Color, ground: Color) { (Catalog.icons[run.exercise.id]?.category ?? .kraft).timerColors }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                TimelineView(.animation(paused: paused)) { timeline in
                    head(workout.frame(at: timeline.date))
                }
                if let film {
                    TimerFilmView(film: film, workout: workout)
                        .aspectRatio(720 / film.height, contentMode: .fit)
                        .padding(.horizontal, -12)
                        .frame(maxWidth: .infinity, maxHeight: 340)
                        .layoutPriority(-1)
                        .padding(.top, 6)
                        .accessibilityHidden(true)
                }
                Spacer(minLength: 0)
                keyFacts
                Spacer(minLength: 0)
                TimelineView(.animation(paused: paused)) { timeline in
                    count(workout.frame(at: timeline.date))
                }
                .padding(.bottom, 10)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { workout.toggle() }
            controls
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background {
            TimelineView(.animation(paused: paused)) { timeline in
                bar(workout.frame(at: timeline.date))
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: $showSettings, onDismiss: { workout.resume() }) {
            TimerSettingsView(exercise: run.exercise, plan: run.plan)
        }
        .accessibilityAction(.escape) { workout.close() }
    }

    private func bar(_ f: WorkoutTimer.Frame) -> some View {
        GeometryReader { geo in
            let width = geo.size.width * f.bar
            ZStack(alignment: .leading) {
                colors.ground
                (f.isWork ? colors.fill : Self.pauseColor)
                    .frame(width: max(0, width))
                    .saturation(paused ? 0.35 : 1)
                Color.white.opacity(f.isWork ? 0.5 : 0.25)
                    .frame(width: 5)
                    .offset(x: width - 5)
            }
        }
        .accessibilityHidden(true)
    }

    private var film: TimerFilm? { TimerFilm.all[run.exercise.id] }

    private func head(_ f: WorkoutTimer.Frame) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                ExerciseIcon(id: run.exercise.id, size: 40)
                Text(run.exercise.name)
                    .font(.headline)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(f.left)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            .frame(minHeight: 44)
            if !f.pills.isEmpty { pills(f.pills) }
        }
        .accessibilityElement(children: .combine)
    }

    /// Das Wichtigste zur Ausführung: Haken = so machen, Kreuz = vermeiden
    private var keyFacts: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(TimerFilm.keys[run.exercise.id] ?? [], id: \.self) { key in
                let avoid = key.hasPrefix("!")
                HStack(alignment: .firstTextBaseline, spacing: 9) {
                    Image(systemName: avoid ? "xmark" : "checkmark")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundStyle(avoid ? Color(hex: 0xFFD166) : .white)
                        .frame(width: 20)
                        .accessibilityLabel(avoid ? "Vermeiden:" : "")
                        .accessibilityHidden(!avoid)
                    Text(avoid ? String(key.dropFirst()) : key)
                        .font(.system(size: 18, weight: .bold))
                        .minimumScaleFactor(0.8)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Zahl links, Ansage rechts daneben – so bleibt Platz für das Video
    private func count(_ f: WorkoutTimer.Frame) -> some View {
        HStack(spacing: 16) {
            Text(f.number)
                .font(.system(size: f.isClock ? 78 : 118, weight: .heavy))
                .monospacedDigit()
                .tracking(f.isClock ? -3 : -5)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: f.isClock ? 172 : 150, height: 112, alignment: .trailing)
                .scaleEffect(reduceMotion ? 1 : 1 + 0.09 * f.bump)
            VStack(alignment: .leading, spacing: 2) {
                if !f.side.isEmpty { Text(f.side).font(.system(size: 19, weight: .heavy)) }
                if !f.of.isEmpty { Text(f.of).font(.system(size: 17, weight: .bold)) }
                if !f.cue.isEmpty {
                    Text(f.cue)
                        .font(.system(size: f.isWork && !paused ? 24 : 18, weight: .heavy))
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(width: 164, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: 112, maxHeight: 112)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }

    private func pills(_ pills: [WorkoutTimer.Pill]) -> some View {
        HStack(spacing: 4) {
            ForEach(Array(pills.enumerated()), id: \.offset) { _, pill in
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.24))
                        Capsule().fill(.white).frame(width: geo.size.width * pill.fraction)
                    }
                }
                .frame(height: 10)
                .padding(.leading, pill.gapBefore ? 9 : 0)
            }
        }
        .accessibilityHidden(true)
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                round("backward.end.fill", "Zurück") { workout.back() }
                Button { workout.toggle() } label: {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Color(hex: 0x10201A))
                        .frame(width: 148, height: 88)
                        .background(.white, in: Capsule())
                }
                .accessibilityLabel(paused ? "Weiter" : "Pause")
                round("forward.end.fill", "Überspringen") { workout.skip() }
            }
            HStack(spacing: 8) {
                small("Abbrechen") { workout.close() }
                small("Einstellen") { workout.pause(); showSettings = true }
                small("Fertig ✓") { workout.finishNow() }
            }
        }
        .buttonStyle(TimerButtonStyle())
    }

    private func round(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 26, weight: .bold))
                .frame(maxWidth: .infinity)
                .frame(height: 72)
                .background(.white.opacity(0.2), in: Capsule())
        }
        .accessibilityLabel(label)
    }

    private func small(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
    }
}

private struct TimerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Ein Bild aus einer Bewegung des Männchens
private struct TimerFigure: View {
    let anim: BFAnim
    let frame: Int

    var body: some View {
        let frames = BFFrames.frames(anim)
        if !frames.isEmpty {
            Image(decorative: frames[min(frames.count - 1, max(0, frame))], scale: 1)
                .resizable()
                .scaledToFit()
        }
    }
}

// MARK: - Geschafft

private struct TimerFinishView: View {
    let finish: WorkoutTimer.Finish
    @Environment(WorkoutTimer.self) private var workout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date()
    @State private var fill = 0.0
    @State private var seed = Int.random(in: 0...1_000_000)

    private func share(_ n: Int) -> Double { finish.total > 0 ? Double(n) / Double(finish.total) : 0 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            TimelineView(.animation(minimumInterval: 1 / 12, paused: reduceMotion)) { timeline in
                let t = max(0, timeline.date.timeIntervalSince(start))
                TimerFigure(anim: .cheer, frame: reduceMotion ? 8 : Int(t * BFAnim.cheer.fps) % BFAnim.cheer.n)
            }
            .frame(maxHeight: 320)
            Text("Geschafft!").font(.system(size: 40, weight: .heavy))
            Text(finish.what)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.top, 4)
            if let streak = finish.streak {
                Text(streak)
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(Color(hex: 0x3A2600))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Color(hex: 0xF5B82E), in: Capsule())
                    .padding(.top, 12)
            }
            Spacer(minLength: 0)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.black.opacity(0.25))
                    Capsule().fill(.white).frame(width: geo.size.width * fill)
                }
            }
            .frame(height: 14)
            Text(finish.done >= finish.total ? "Tages-Soll geschafft! 🎉" : "\(finish.done) von \(finish.total) Übungen heute")
                .font(.subheadline.weight(.semibold))
                .padding(.top, 7)
                .padding(.bottom, 14)

            Button {
                if let next = finish.next { workout.start(next.id) } else { workout.close() }
            } label: {
                VStack(spacing: 2) {
                    Text(finish.next.map { "Weiter: " + $0.name } ?? "Fertig für heute")
                        .font(.title3.weight(.heavy))
                        .minimumScaleFactor(0.8)
                    if let next = finish.next, let plan = workout.plan(next.id) {
                        Text(plan.rowText)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color(hex: 0x41564E))
                    }
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: 0x10201A))
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity, minHeight: 84)
                .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            if finish.next != nil {
                Button { workout.close() } label: {
                    Text("Zur Liste")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .contentShape(Rectangle())
                }
                .padding(.top, 4)
            }
        }
        .buttonStyle(TimerButtonStyle())
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Theme.greenDark.ignoresSafeArea() }
        .overlay {
            if !reduceMotion {
                ConfettiView(seed: seed).ignoresSafeArea().allowsHitTesting(false)
            }
        }
        .onAppear {
            fill = share(max(0, finish.done - 1))
            withAnimation(.easeOut(duration: 0.9).delay(0.25)) { fill = share(finish.done) }
        }
    }
}

// MARK: - Einstellen

private struct TimerSettingsView: View {
    let exercise: Exercise
    let original: TimerPlan
    @State private var plan: TimerPlan
    @Environment(WorkoutTimer.self) private var workout
    @Environment(\.dismiss) private var dismiss

    init(exercise: Exercise, plan: TimerPlan) {
        self.exercise = exercise
        original = plan
        _plan = State(initialValue: plan)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text(exercise.name)
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 6)
                ForEach(plan.fields) { field in
                    HStack(spacing: 10) {
                        Text(field.label).font(.body.weight(.semibold))
                        Spacer(minLength: 0)
                        step("minus", field.label + " weniger") { plan.change(field, up: false) }
                        Text("\(plan[field])" + field.unit)
                            .font(.title3.weight(.heavy))
                            .monospacedDigit()
                            .frame(minWidth: 84)
                        step("plus", field.label + " mehr") { plan.change(field, up: true) }
                    }
                    .padding(.vertical, 9)
                    Divider()
                }
                Toggle("Töne", isOn: Binding(get: { workout.soundOn }, set: { _ in workout.toggleSound() }))
                    .font(.body.weight(.semibold))
                    .tint(Theme.green)
                    .padding(.vertical, 12)
                Text(plan.rowText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 12)
                Button {
                    if plan != original {
                        workout.save(plan, for: exercise.id)
                        workout.start(exercise.id)
                    }
                    dismiss()
                } label: {
                    Text("Übernehmen")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .background(Theme.greenDark, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                Button("Zurück auf Vorschlag") {
                    if let standard = TimerPlan.all[exercise.id] { plan = standard }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(minHeight: 48)
            }
            .padding(20)
        }
        .foregroundStyle(.primary)
        .presentationDetents([.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
    }

    private func step(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 54, height: 50)
                .background(Color(uiColor: .secondarySystemFill), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

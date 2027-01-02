import SwiftUI

@main
struct RueckenFitApp: App {
    @State private var store: Store
    @State private var celebration = Celebration()
    @State private var workout: WorkoutTimer

    init() {
        let store = Store()
        _store = State(initialValue: store)
        _workout = State(initialValue: WorkoutTimer(store: store))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(celebration)
                .environment(workout)
        }
    }
}

struct RootView: View {
    @Environment(Store.self) private var store
    @Environment(WorkoutTimer.self) private var workout
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Heute", systemImage: "checkmark.square") }
            OverviewView()
                .tabItem { Label("Übersicht", systemImage: "calendar") }
            SettingsView()
                .tabItem { Label("Mehr", systemImage: "gearshape") }
        }
        .tint(Theme.green)
        .overlay { CelebrationOverlay() }
        .overlay { WorkoutTimerOverlay() }
        .onChange(of: scenePhase) { _, phase in
            // Nach Mitternacht oder nach längerer Pause den Tag neu setzen
            if phase == .active { store.refreshToday(); workout.becameActive() }
            if phase == .background { workout.enteredBackground() }
        }
        .task {
            workout.restore()
            #if DEBUG
            // Für Bildschirmfotos im Simulator: -timer <Übung> -timerAb <Sekunde>
            if let id = UserDefaults.standard.string(forKey: "timer") {
                workout.start(id, at: UserDefaults.standard.double(forKey: "timerAb"))
            }
            #endif
        }
    }
}

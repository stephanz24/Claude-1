// Prüft in der Automatik, dass der iPhone-Timer genauso rechnet wie die Web-App.
// Aufruf: swiftc RueckenFit/Models/TimerPlan.swift RueckenFit/Models/TimerFilm.swift Pruefung/main.swift -o timercheck && ./timercheck Pruefung/timer-erwartet.txt
import Foundation

let expected = try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
var actual = ""
for id in TimerPlan.all.keys.sorted() {
    let plan = TimerPlan.all[id]!
    let segments = plan.segments()
    let fields = [id, String(Int(plan.total)), String(segments.count), String(segments.filter { $0.kind == .work }.count), plan.rowText,
                  TimerFilm.all[id].map { $0.name + " \($0.reps) " + ($0.side ?? "-") + ($0.hold == nil ? "" : " halten") } ?? "ohne Video",
                  (TimerFilm.keys[id] ?? []).joined(separator: " / ")]
    actual += fields.joined(separator: "|") + "\n"
}
if actual == expected {
    print("Timer-Pläne: \(TimerPlan.all.count) Übungen wie in der Web-App")
} else {
    print("error: Timer-Pläne weichen von der Web-App ab\n" + actual)
    exit(1)
}

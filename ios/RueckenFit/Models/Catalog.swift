import SwiftUI

struct Exercise: Identifiable, Hashable {
    let id: String
    let name: String
    var hint: String? = nil
    var isWorkout: Bool = false
    /// Extra: gibt Bonus, zählt nicht zum Tages-Soll
    var isOptional: Bool = false
    /// War vor `Catalog.sollSwitch` ein Extra – an alten Tagen zählt es weiter als Bonus
    var wasExtra: Bool = false
    var level: Level? = nil
    /// Überschreibt die Gruppe in der Liste
    var section: ListSection? = nil

    enum Level: Hashable {
        /// Tägliches Kern-Programm (= Tages-Soll)
        case kern
        /// Wenn Zeit ist
        case optional
        /// Nur mit Gerät im Fitnessstudio
        case studio
    }
}

/// Abschnitte der Übungsliste, in der Reihenfolge des Trainings
enum ListSection: Hashable {
    case aufwaermen, mobil, dehnen, kraft, workout

    var label: String {
        switch self {
        case .aufwaermen: return "Aufwärmen"
        case .mobil: return "Mobilisieren"
        case .dehnen: return "Dehnen"
        case .kraft: return "Kräftigen"
        case .workout: return "Workouts"
        }
    }
}

struct Factor: Identifiable, Hashable {
    let id: String
    let name: String
    let short: String
    let icon: String
    let color: Color
}

/// Übungen, Notizen und Texte – dieselben Kennungen wie in der Web-App,
/// damit exportierte Daten 1:1 übernommen werden können.
enum Catalog {
    static let motto = ["Erst mobilisieren", "Dann Gegenrichtung aufdehnen (Hüftbeuger)", "Dann kräftigen", "Zum Schluss dehnen"]

    /// Reihenfolge = Ablauf beim Training: Aufwärmen (Laufband / Peloton), Mobilisieren, Dehnen,
    /// Kräftigen, Workouts. Hintergrund: Gleitwirbel L5/S1 – keine Rückstreckung, keine Bauchlage.
    static let exercises: [Exercise] = [
        // Aufwärmen
        Exercise(id: "gehen", name: "Zügiges Gehen / Wandern (30 Min.)", hint: "am besten bergauf auf dem Laufband (9 bis 12 % Steigung, nicht am Geländer festhalten) oder wandern. Bergab kleine Schritte. Zieht es am ISG: Steigung senken.", isWorkout: true, wasExtra: true, level: .kern, section: .aufwaermen),
        Exercise(id: "cycling", name: "Indoor Cycling (Peloton)", hint: "zählt statt Gehen zum Tages-Soll: 20 bis 30 Min. Lenker eher hoch einstellen, Rücken lang.", isWorkout: true, wasExtra: true, section: .aufwaermen),
        Exercise(id: "rudergeraet", name: "Rudergerät (5 bis 10 Min.)", hint: "kein Muss – nur an guten Tagen, wenn das ISG ruhig ist. Dämpfer 3 bis 5, lockeres Tempo. Reihenfolge: Beine drücken, dann Oberkörper, dann Arme. Rücken lang, vorn nicht rund werden, hinten kaum zurücklehnen. Zieht es danach im Rücken: weglassen und lieber gehen.", isWorkout: true, level: .optional, section: .aufwaermen),
        // Mobilisieren
        Exercise(id: "transversus", name: "Transversus aktivieren", hint: "tiefe Bauchmuskulatur: Bauchnabel sanft nach innen ziehen, ohne die Luft anzuhalten. 10 × 10 Sekunden – gern zusammen mit der Bauchatmung", level: .kern),
        Exercise(id: "becken_kippen", name: "Becken kippen im Stehen", hint: "10-mal sanft vor und zurück: nur leicht Richtung Hohlkreuz kippen, nie bis zum Anschlag, dann aufrichten und kurz bleiben – so findest Du die aufgerichtete Position", level: .kern),
        Exercise(id: "bauchatmung", name: "Bauchatmung", hint: "ruhig in den Bauch atmen, Rippen weit werden lassen. 1 bis 2 Minuten – lässt sich gut mit Transversus zusammen machen", level: .optional),
        Exercise(id: "hueftbeuger", name: "Streckung des Hüftbeugers", hint: "kurz vor dem Kräftigen, damit sich das Becken aufrichten lässt: 2 × 20 bis 30 Sekunden pro Seite. Becken aufrichten, Po anspannen, kein Hohlkreuz.", level: .kern, section: .mobil),
        // Kräftigen
        Exercise(id: "curl_up", name: "Curl-up", hint: "Rückenlage, ein Bein angewinkelt, Hände unter die Lendenwirbelsäule, Kopf und Schultern 2 cm anheben. 5-3-1: erst 5, dann 3, dann 1 Wiederholung à 8 bis 10 Sekunden, kurze Pause dazwischen.", level: .kern),
        Exercise(id: "seitplanke", name: "Seitplanke", hint: "rechts und links: 5-3-1 × 10 Sekunden oder 3 × 20 bis 30 Sekunden pro Seite. Aufhören, solange Hüfte und Becken noch gerade sind – nicht bis zur Erschöpfung.", level: .kern),
        Exercise(id: "vierfuessler_diagonal", name: "Vierfüßler diagonal", hint: "rechter Arm vor, linkes Bein zurück, nur bis Hüfthöhe. 5-3-1 × 8 bis 10 Sekunden pro Seite. Rücken und Becken bleiben ruhig.", level: .kern),
        Exercise(id: "kaefer", name: "Großer Käfer", hint: "Rückenlage, Arme und Beine hoch, dann Arm und gegenüberliegendes Bein langsam lang strecken. 3 × 8 pro Seite, unten 2 bis 3 Sekunden halten. Der untere Rücken bleibt fest am Boden – hebt er ab, Bein weniger tief senken.", level: .kern),
        Exercise(id: "schulterbruecke", name: "Schulterbrücke", hint: "täglich, 3 × 10 bis 12: hoch, oben 2 bis 3 Sekunden halten, langsam ablegen. Erst Becken aufrichten und Po anspannen, dann nur bis Knie, Hüfte und Schulter eine Linie bilden – nicht höher, kein Hohlkreuz. Zu leicht und das ISG ruhig? Einbeinig, Becken bleibt waagerecht.", level: .kern),
        Exercise(id: "kniebeugen", name: "Kniebeugen", hint: "3 × 12 bis 15. Gewicht auf den Fersen, Knie über den Füßen, Rücken gerade – nur so tief, dass das Becken nicht einrollt. Zu leicht? Kurzhantel vor der Brust, keine schwere Stange auf den Schultern.", level: .kern),
        Exercise(id: "rudern_band", name: "Rudern mit Theraband", hint: "oberer Rücken, 2- bis 3-mal pro Woche: 3 × 12 bis 15. Band auf Bauchhöhe sicher befestigen (Türanker oder Geländer), beide Enden greifen, aufrecht stehen. Ellbogen eng am Körper nach hinten ziehen, Schulterblätter zusammen, 2 Sekunden halten, langsam zurück. Nicht zurücklehnen, kein Hohlkreuz.", level: .optional),
        Exercise(id: "fersen_tippen", name: "Fersen-Tippen", hint: "leichtere Variante vom Großen Käfer, für Tage, an denen der Rücken zwickt: Rückenlage, Beine 90 Grad, abwechselnd eine Ferse langsam zum Boden senken. 3 × 10 pro Seite. Rücken bleibt flach.", level: .optional),
        Exercise(id: "planke", name: "Planke", hint: "Auf den Unterarmen, 5-3-1 × 10 Sekunden mit voller Spannung: Po und Bauch fest, Ellbogen gedanklich zu den Füßen ziehen. Lieber kürzer und fester als lang. Becken hängt nicht durch. Spürst Du es im unteren Rücken: abbrechen.", level: .optional),
        Exercise(id: "liegestuetze", name: "Liegestütze", hint: "3 × 8 bis 12. Po und Bauch fest wie in der Planke, Becken hängt nicht durch. Zu schwer? Hände erhöht auf Bank oder Tisch.", level: .optional),
        Exercise(id: "beindrehen_seite", name: "Beindrehen in Seitenlage", hint: "3 × 12 bis 15 pro Seite: Bein hinten nach oben drehen, mit Theraband – Becken bleibt ruhig, kein Hohlkreuz. Kräftigt die äußere Hüfte, die das Becken stabil hält.", level: .optional),
        Exercise(id: "beinpresse", name: "Beinpresse", hint: "3 × 12 bis 15. Rücken und Becken fest an der Lehne – nur so tief, dass der Po nicht abhebt. Knie nicht ganz durchstrecken. Im Studio statt Kniebeugen.", level: .studio),
        Exercise(id: "adduktoren", name: "Adduktoren-Maschine", hint: "3 × 12 bis 15, moderates Gewicht. Beine gegen den Widerstand zusammendrücken – Innenseite der Oberschenkel, langsam zurück", level: .studio),
        Exercise(id: "abduktoren", name: "Abduktoren-Maschine", hint: "3 × 12 bis 15. Beine gegen den Widerstand auseinanderdrücken – äußere Hüfte und Gesäß, Becken ruhig. Im Studio statt Beindrehen.", level: .studio),
        Exercise(id: "rudern_seilzug", name: "Rudern am Seilzug", hint: "oberer Rücken, im Studio statt Theraband: 3 × 10 bis 12. Aufrecht sitzen, Ellbogen eng nach hinten ziehen, Schulterblätter zusammen. Oberkörper bleibt ruhig – nicht vor- und zurückschaukeln. Noch rückenschonender: Rudermaschine mit Brustpolster.", level: .studio),
        Exercise(id: "latzug", name: "Latzug", hint: "breiter Rücken: 3 × 10 bis 12. Stange vor dem Kopf zur Brust ziehen, nie in den Nacken. Rippen unten lassen, kein Hohlkreuz, Oberkörper fast aufrecht.", level: .studio),
        // Dehnen (nach dem Kräftigen)
        Exercise(id: "stretching", name: "Lower Body Stretch (Peloton)", hint: "extra – deckt Hüftbeuger, Oberschenkel hinten, Gesäß und Wade weitgehend ab. Posen mit Hohlkreuz oder in Bauchlage auslassen.", isWorkout: true, isOptional: true, section: .dehnen),
        Exercise(id: "oberschenkel_hinten", name: "Oberschenkel hinten", hint: "im Liegen Bein hoch, Knie leicht gebeugt. 2 × 30 bis 45 Sekunden pro Seite, sanft.", level: .kern),
        Exercise(id: "oberschenkel_vorne", name: "Oberschenkel vorne", hint: "in Seitenlage (unteres Knie angezogen – das schützt vor dem Hohlkreuz) oder im Stehen mit Festhalten: Ferse zum Po ziehen, 2 × 30 bis 45 Sekunden pro Seite. Erst Po anspannen und Becken aufrichten, dann ziehen. Das Knie wandert nicht nach hinten. Nicht in Bauchlage.", level: .optional),
        Exercise(id: "gesaess_dehnung", name: "Gesäß-Dehnung (Figure 4)", hint: "Rückenlage, Knöchel aufs andere Knie, heranziehen. 2 × 30 bis 45 Sekunden pro Seite, sanft. Sticht es am Kreuzbein oder in der Leiste: weniger ziehen.", level: .optional),
        Exercise(id: "wade", name: "Wade dehnen", hint: "an der Wand, 2 × 30 bis 45 Sekunden pro Seite", level: .optional),
        Exercise(id: "stretching_seite", name: "Stretching in die Seite", hint: "links + rechts, Innenseiten der Oberschenkel dehnen. 2 × 30 Sekunden pro Seite, sanft – gern mehrfach am Tag", level: .optional),
        // Workouts
        Exercise(id: "pilates", name: "Pilates Workout", hint: "zählt als voller Tag. Übungen mit Rückstreckung oder in Bauchlage (Swan, Swimming) auslassen.", isWorkout: true),
        Exercise(id: "yoga", name: "Yoga", hint: "extra – zählt nicht zum Tages-Soll. Rückbeugen (Kobra, heraufschauender Hund, Rad) auslassen, Drehungen nur sanft.", isWorkout: true, isOptional: true),
    ]

    /// Kern-Programm: so viele Übungen umfasst das Tages-Soll ab `sollSwitch`. Jede Übung der Liste
    /// zählt dafür (z. B. im Studio Beinpresse statt Kniebeugen) – nur Extras geben stattdessen Bonus.
    static let kernIDs: [String] = exercises.filter { $0.level == .kern }.map(\.id)

    /// Stillgelegte Übungen (Rückstreckung, Bauchlage oder ohne Nutzen): nicht mehr im Plan, bleiben aber in
    /// Verlauf und Statistik. An Tagen vor `sollSwitch` zählen sie weiter zum damaligen Soll.
    static let retired: [Exercise] = [
        Exercise(id: "situps", name: "Sit-ups", hint: "nicht mehr im Plan – antippen, um sie für diesen Tag zu entfernen"),
        Exercise(id: "beinheben_bauch", name: "Beinheben in Bauchlage", hint: "nicht mehr im Plan – antippen, um sie für diesen Tag zu entfernen"),
        Exercise(id: "superman", name: "Superman", hint: "nicht mehr im Plan – antippen, um sie für diesen Tag zu entfernen"),
        Exercise(id: "knie_zur_brust", name: "Unterer Rücken: Knie zur Brust", hint: "nicht mehr im Plan – antippen, um sie für diesen Tag zu entfernen"),
    ]
    /// Ab diesem Tag gilt die neue Übungsliste
    static let sollSwitch = "2026-12-28"
    /// So viele Pflicht-Übungen hatte die Liste davor
    static let oldSoll = 18

    static let required: [Exercise] = exercises.filter { !$0.isOptional }

    /// Zählt mit: aktuelle Pflicht-Übungen plus die stillgelegten (für alte Tage)
    static let countingIDs: [String] = required.map(\.id) + retired.map(\.id)

    /// Tages-Soll des jeweiligen Tages: alte Tage behalten das Soll, das damals galt
    static func requiredTotal(_ key: String) -> Int {
        key < sollSwitch ? oldSoll : kernIDs.count
    }

    /// Gruppe für die Zwischenüberschriften der Liste
    static func group(_ exercise: Exercise) -> ListSection {
        if let section = exercise.section { return section }
        if exercise.isWorkout { return .workout }
        switch icons[exercise.id]?.category ?? .kraft {
        case .mobil: return .mobil
        case .dehnen: return .dehnen
        case .kraft: return .kraft
        case .workout: return .workout
        }
    }

    /// Ab 10 Übungen zählt der Tag voll – fest, egal wie lang die Liste wird
    /// Vor `sollSwitch` zählte ein Tag ab 10 Übungen voll
    static let goodMin: Int = 10

    /// Ab so vielen Übungen zählt ein Tag voll: alte Tage 10, neue Tage das ganze Kern-Programm
    static func fullDayMin(_ key: String) -> Int { key < sollSwitch ? goodMin : kernIDs.count }

    /// Übungen, die vor `sollSwitch` Extras waren (Gehen, Peloton)
    static let wasExtraIDs: Set<String> = Set(exercises.filter(\.wasExtra).map(\.id))

    /// Gibt diese Übung an diesem Tag Bonus statt fürs Soll zu zählen?
    static func isExtra(_ exercise: Exercise, on key: String) -> Bool {
        exercise.isOptional || (exercise.wasExtra && key < sollSwitch)
    }

    static let factors: [Factor] = [
        Factor(id: "schmerzmittel", name: "Schmerzmittel genommen", short: "Schmerzmittel", icon: "💊", color: Color(hex: 0xE05D5D)),
        Factor(id: "voltaren", name: "Voltaren aufgetragen", short: "Voltaren", icon: "🧴", color: Color(hex: 0xE08A3C)),
        Factor(id: "physio", name: "Physio-Termin", short: "Physio", icon: "🧑‍⚕️", color: Color(hex: 0x4A90D9)),
        Factor(id: "anstrengend", name: "Anstrengender Tag, viel gestanden", short: "Viel gestanden", icon: "🦵", color: Color(hex: 0x9B6FC3)),
    ]

    // MARK: Symbole – dieselben Zeichendaten wie in der Web-App (24 × 24)

    enum IconCategory {
        case mobil, dehnen, kraft, workout

        var label: String {
            switch self {
            case .mobil: return "Mobilisieren"
            case .dehnen: return "Dehnen"
            case .kraft: return "Kräftigen"
            case .workout: return "Workouts"
            }
        }

        var color: Color {
            switch self {
            case .mobil: return Color(hex: 0x0A8FA9)
            case .dehnen: return Color(hex: 0x8459C4)
            case .kraft: return Color(hex: 0xD2602A)
            case .workout: return Color(hex: 0x3570C9)
            }
        }
    }

    struct IconSpec {
        let category: IconCategory
        let head: CGPoint
        let line: String
        var fill: String? = nil
    }

    static let icons: [String: IconSpec] = [
        "transversus": IconSpec(category: .mobil, head: CGPoint(x: 4.5, y: 14), line: "M6.5 15.5 L13.5 15.5 L16.5 11 L19.5 16 M11 6 L11 11.5 M9 9.8 L11 11.8 L13 9.8"),
        "bauchatmung": IconSpec(category: .mobil, head: CGPoint(x: 12, y: 5.5), line: "M12 8 L12 14 M7 17.5 Q12 12.5 17 17.5 M12 10 L8.5 13 M12 10 L15.5 13 M16.5 4.5 Q18 3 19.5 4.5 Q21 6 22.5 4.5 M16.5 7.5 Q18 6 19.5 7.5"),
        "stretching_seite": IconSpec(category: .dehnen, head: CGPoint(x: 9, y: 5), line: "M10 7.5 L12 14 L6.5 20 M12 14 L18.5 20 M10.5 9 Q14 3.5 18 5.5 M11 10 L8 13.5"),
        "hueftbeuger": IconSpec(category: .dehnen, head: CGPoint(x: 11, y: 4.5), line: "M11 7 L11 13 L15.5 13.5 L16 19.5 M11 13 L8 18.5 L3.5 18.5 M11 9 L13.5 11.5"),
        "liegestuetze": IconSpec(category: .kraft, head: CGPoint(x: 5.5, y: 9), line: "M8 11 L21 16.5 M8 11 L8 18 M21 16.5 L21 18"),
        "planke": IconSpec(category: .kraft, head: CGPoint(x: 5, y: 11.5), line: "M7.5 12.5 L21 15.5 M7.5 12.5 L8 16.5 L12 16.5 M21 15.5 L21 17"),
        "seitplanke": IconSpec(category: .kraft, head: CGPoint(x: 7, y: 6.5), line: "M8.5 9 L20.5 18.5 M8.5 10 L8.5 18.5 M9.5 10 L12.5 4"),
        "kaefer": IconSpec(category: .kraft, head: CGPoint(x: 4.5, y: 15), line: "M6.5 16 L14 16 M8.5 16 L8.5 8.5 M11 16 L11 9.5 M14 16 L17.5 11 L21 12.5"),
        "beinheben_bauch": IconSpec(category: .kraft, head: CGPoint(x: 5, y: 14.5), line: "M7 16.5 L14 16.5 L20.5 11.5 M3 17.5 L8 17.5"),
        "superman": IconSpec(category: .kraft, head: CGPoint(x: 7, y: 11.5), line: "M8.5 13.5 Q12 16 15.5 13.5 M8 13 L3 10 M15.5 13.5 L21 10.5", fill: "M10 14 L15 10 L14.5 13.5 Z"),
        "situps": IconSpec(category: .kraft, head: CGPoint(x: 9, y: 7.5), line: "M10 9.8 L12 16 L16.5 12 L19.5 16.5 M9.8 9.5 L7.5 7.5 L8.5 5.5 M3 18.5 L21 18.5"),
        "kniebeugen": IconSpec(category: .kraft, head: CGPoint(x: 10, y: 4.5), line: "M10.5 7 L12 12.5 L16 13.5 L15 19.5 M10.5 8.5 L16.5 8.5"),
        "beinpresse": IconSpec(category: .kraft, head: CGPoint(x: 6.5, y: 7.5), line: "M7.5 10 L10 15.5 L15 11.5 L18.5 7.5 M4 18.5 L7.5 9.5 M8 11.5 L11.5 11", fill: "M17 4.5 L18.5 3.5 L22.5 9 L21 10 Z"),
        "adduktoren": IconSpec(category: .kraft, head: CGPoint(x: 12, y: 4.5), line: "M12 7 L12 12.5 M12 9 L8.5 11.5 M12 9 L15.5 11.5 M12 12.5 L5.5 14.5 L5.5 20 M12 12.5 L18.5 14.5 L18.5 20", fill: "M11 17.5 L8 15.8 L8 19.2 Z M13 17.5 L16 15.8 L16 19.2 Z"),
        "abduktoren": IconSpec(category: .kraft, head: CGPoint(x: 12, y: 4.5), line: "M12 7 L12 12.5 M12 9 L8.5 11.5 M12 9 L15.5 11.5 M12 12.5 L9.5 14.5 L9.5 20 M12 12.5 L14.5 14.5 L14.5 20", fill: "M3 17.5 L6.2 15.8 L6.2 19.2 Z M21 17.5 L17.8 15.8 L17.8 19.2 Z"),
        "beindrehen_seite": IconSpec(category: .kraft, head: CGPoint(x: 4.5, y: 14.5), line: "M6.5 15.5 L14 16.5 L20.5 17.5 M14 16.5 L19 11.5 M17.5 7.5 Q21 7.5 21.5 11 M20 10 L21.5 11.5 L22.8 9.8"),
        "schulterbruecke": IconSpec(category: .kraft, head: CGPoint(x: 4, y: 16.5), line: "M6 17.5 L13 12 L17 13 L18 18.5 M7 18 L11.5 18.5"),
        "becken_kippen": IconSpec(category: .mobil, head: CGPoint(x: 10.5, y: 4.5), line: "M10.5 7 L10.5 13.5 L8.5 20.5 M10.5 13.5 L12.5 20.5 M10.5 9 L8 11.5 L9.8 13.2 M10.5 9 L13 11.5 L11.2 13.2 M16 9.5 Q19.8 13 16 16.5", fill: "M14.2 15.3 L16.9 18.1 L17.6 14.8 Z"),
        "gesaess_dehnung": IconSpec(category: .dehnen, head: CGPoint(x: 4, y: 16.5), line: "M6 17.5 L12 17.5 L15 11 L20 12.5 M12 17.5 L18.5 16 L15.5 11.5 M8 17.2 L14.6 12.8"),
        "oberschenkel_hinten": IconSpec(category: .dehnen, head: CGPoint(x: 4, y: 16.5), line: "M6 17.5 L12.5 17.5 L21 17.5 M12.5 17.5 L15.5 10 L16.3 3.5 M8 17.2 L15 10.5"),
        "wade": IconSpec(category: .dehnen, head: CGPoint(x: 14.5, y: 5.5), line: "M20.5 2.5 L20.5 21 M14 8 L10.5 13.5 L14 16.5 L14.5 20.5 M10.5 13.5 L5 20.5 M13.5 9.5 L20 8.5 M3 21 L20.5 21"),
        "vierfuessler_diagonal": IconSpec(category: .kraft, head: CGPoint(x: 6.5, y: 8.5), line: "M8.5 11 L16 11 M9 11 L9 18 M16 11 L16 18 L19.5 18 M16 11 L22.5 10 M8.5 11 L2.5 12.8"),
        "curl_up": IconSpec(category: .kraft, head: CGPoint(x: 5, y: 13.5), line: "M7.2 15 L13 17 L16 12 L19.5 17.5 M13 17 L21.5 17.5 M8.5 15.5 L11.5 18"),
        "fersen_tippen": IconSpec(category: .kraft, head: CGPoint(x: 4, y: 16.5), line: "M6 17.5 L12 17.5 L12 10.5 L18 10.5 M12 17.5 L16 12.5 L20.5 16 M17.5 18.5 L22.5 18.5"),
        "pilates": IconSpec(category: .workout, head: CGPoint(x: 8, y: 6.5), line: "M9 8.5 L12 15 L19.5 8.5 M9.5 10 L16 7 M5 17.5 L20 17.5"),
        "cycling": IconSpec(category: .workout, head: CGPoint(x: 14.5, y: 4.5), line: "M11 10 L15 7 M14.5 7.8 L17.5 9.5 M11 10 L14 13.5 L14 17 M9 10 L13 10 M17.5 9.5 L17 12 M8 19.5 L20 19.5 M17 15 Q20 15 20 17.5 Q20 19.5 17 19.5 Q14 19.5 14 17.5 Q14 15 17 15"),
        "gehen": IconSpec(category: .workout, head: CGPoint(x: 12, y: 4.5), line: "M12 7 L11 13 L8 19.5 M11 13 L15 19.5 M12 8.5 L15.5 11.5 M12 8.5 L8.5 10.5 M15.5 11.5 L19 20"),
        "yoga": IconSpec(category: .workout, head: CGPoint(x: 12, y: 7.4), line: "M12 10.5 L8.5 6 L11.2 2.8 M12 10.5 L15.5 6 L12.8 2.8 M12 10 L12 15.5 L12 21 M12 15.5 L16 17 L12.6 18.6 M6 21.5 L18 21.5"),
        "stretching": IconSpec(category: .dehnen, head: CGPoint(x: 9.8, y: 15.4), line: "M15.5 8 L15.5 20.5 M15.5 8 L11.2 13.2 M11.6 12.6 L14.2 20 M6.5 21 L20 21"),
        "oberschenkel_vorne": IconSpec(category: .dehnen, head: CGPoint(x: 9, y: 4.5), line: "M9 7 L9 13 L8.5 20.5 M9 13 L11.5 18.5 L15 14.5 M9 9 L12.5 12 L15 14.5 M9 9 L5 11.5 M3.5 3 L3.5 21"),
        "knie_zur_brust": IconSpec(category: .dehnen, head: CGPoint(x: 4.2, y: 16), line: "M6.2 17 L13.5 17.5 L10.8 10.5 L17.5 9.5 M8 16.8 L12.3 10.4"),
        "rudern_band": IconSpec(category: .kraft, head: CGPoint(x: 7, y: 4.5), line: "M7 7 L7 13.5 L5.5 20.5 M7 13.5 L8.8 20.5 M7 9 L4.3 12.2 L9.5 11.5 L20 11", fill: "M20 3 L22 3 L22 21 L20 21 Z"),
        "rudergeraet": IconSpec(category: .workout, head: CGPoint(x: 7, y: 6), line: "M7.3 8.4 L8.5 15 L13 12.5 L16.5 15.5 M7.6 10 L11 12 L16.5 12 M4 18 L20.5 18", fill: "M19.5 9.5 Q22.5 9.5 22.5 12.5 Q22.5 15.5 19.5 15.5 Q16.5 15.5 16.5 12.5 Q16.5 9.5 19.5 9.5 Z"),
        "rudern_seilzug": IconSpec(category: .kraft, head: CGPoint(x: 8, y: 5.5), line: "M8 8 L8 15 L13.5 15 L17 17.5 M8 10 L5.6 13 L10.5 12.5 L19 12.5 M5 18 L11 18", fill: "M19 5 L22 5 L22 20 L19 20 Z"),
        "latzug": IconSpec(category: .kraft, head: CGPoint(x: 12, y: 8.2), line: "M12 10.5 L12 16 L8 17.5 L8 21 M12 16 L16 17.5 L16 21 M12 11.8 L8 10.5 L6.5 4.5 M12 11.8 L16 10.5 L17.5 4.5 M12 3 L12 1", fill: "M3.5 3.2 L20.5 3.2 L20.5 4.8 L3.5 4.8 Z"),
    ]

    // MARK: Serien-Belohnung

    /// Übungen, die es früher gab – für die Gesamt-Statistik
    static let legacyExercises: [(id: String, name: String)] = {
        var list: [(id: String, name: String)] = [
            (id: "beinheben_seite", name: "Beinheben in Seitenlage"),
            (id: "beinheben_hinten", name: "Beinheben nach hinten"),
        ]
        for ex in retired { list.append((id: ex.id, name: ex.name)) }
        return list
    }()

    static let categoryLegend: [(label: String, category: IconCategory)] = [
        ("Mobilisieren", .mobil), ("Dehnen", .dehnen), ("Kräftigen", .kraft), ("Workout", .workout),
    ]

    static let milestones: [Int] = [3, 5, 7, 10, 14, 21, 30, 50, 75, 100, 150, 200, 365]

    static let milestoneTitles: [Int: String] = [
        3: "Dranbleiber", 5: "Gewohnheitstier", 7: "Wochen-Held", 10: "Zehner-Serie",
        14: "Zwei-Wochen-Profi", 21: "Drei-Wochen-Champion", 30: "Monats-Legende",
        50: "Halbes Hundert", 75: "Unaufhaltsam", 100: "Hunderter-Club",
        150: "Eiserner Wille", 200: "Rücken aus Stahl", 365: "Jahres-Legende",
    ]

    static let months = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
    static let weekdays = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
}

enum Theme {
    static let green = Color(hex: 0x26A077)
    static let greenDark = Color(hex: 0x1C7A5A)
    static let partial = Color(hex: 0xF0B429)
    static let chartLine = Color.adaptive(light: 0x3D7FC4, dark: 0x4E93DA)
    static let chartTrain = Color.adaptive(light: 0x26A077, dark: 0x2EA57F)
    static let stand = Color.adaptive(light: 0x8A5CC0, dark: 0xA77FD6)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let background = Color(uiColor: .systemGroupedBackground)
    static let line = Color(uiColor: .separator)
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension Color {
    init(hex: UInt32) { self.init(uiColor: UIColor(hex: hex)) }

    /// Eigene Farbwerte für hellen und dunklen Modus
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

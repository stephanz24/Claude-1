import Foundation

/// Video zur Ausführung einer Übung (Videos/<name>.mp4: oben Farbe, unten Deckkraft) – dieselben Angaben wie TIMER_FILMS in index.html.
struct TimerFilm {
    /// Dateiname ohne Endung
    let name: String
    /// Länge in Sekunden
    let duration: Double
    /// Höhe des Bildes bei 720 Punkten Breite
    let height: Double
    /// Bildstelle, die die Endposition zeigt (für "Bewegung reduzieren")
    let still: Double
    /// So viele Wiederholungen zeigt das Video
    var reps = 0
    /// Haltephase von … bis
    var hold: ClosedRange<Double>? = nil
    /// Gezeigte Seite; die andere wird gespiegelt
    var side: String? = nil

    static let all: [String: TimerFilm] = [
        "gehen": TimerFilm(name: "gehen", duration: 4.292, height: 540, still: 0),
        "cycling": TimerFilm(name: "cycling", duration: 4, height: 540, still: 0),
        "rudergeraet": TimerFilm(name: "rudergeraet", duration: 3, height: 432, still: 1.167),
        "transversus": TimerFilm(name: "transversus", duration: 7.583, height: 272, still: 1.583, hold: 1.583...5.583),
        "becken_kippen": TimerFilm(name: "becken_kippen", duration: 5, height: 540, still: 0, reps: 1),
        "bauchatmung": TimerFilm(name: "bauchatmung", duration: 10, height: 256, still: 4, reps: 1),
        "hueftbeuger": TimerFilm(name: "hueftbeuger", duration: 8, height: 540, still: 1.792, hold: 1.792...5.792, side: "rechts"),
        "curl_up": TimerFilm(name: "curl_up", duration: 6.792, height: 240, still: 1, hold: 1...5),
        "seitplanke": TimerFilm(name: "seitplanke", duration: 4, height: 368, still: 0, side: "rechts"),
        "vierfuessler_diagonal": TimerFilm(name: "vierfuessler_diagonal", duration: 8.375, height: 368, still: 2, hold: 2...6, side: "links"),
        "kaefer": TimerFilm(name: "kaefer", duration: 12, height: 352, still: 1.5, reps: 2),
        "schulterbruecke": TimerFilm(name: "schulterbruecke", duration: 6, height: 304, still: 1.5, reps: 1),
        "kniebeugen": TimerFilm(name: "kniebeugen", duration: 4, height: 540, still: 2, reps: 1),
        "rudern_band": TimerFilm(name: "rudern_band", duration: 5, height: 540, still: 1.25, reps: 1),
        "fersen_tippen": TimerFilm(name: "fersen_tippen", duration: 6, height: 384, still: 1.5, reps: 2),
        "planke": TimerFilm(name: "planke", duration: 4, height: 304, still: 0),
        "liegestuetze": TimerFilm(name: "liegestuetze", duration: 4, height: 480, still: 2, reps: 1),
        "beindrehen_seite": TimerFilm(name: "beindrehen_seite", duration: 3, height: 368, still: 1.5, reps: 1, side: "rechts"),
        "beinpresse": TimerFilm(name: "beinpresse", duration: 4, height: 540, still: 2, reps: 1),
        "adduktoren": TimerFilm(name: "adduktoren", duration: 4, height: 540, still: 2, reps: 1),
        "abduktoren": TimerFilm(name: "abduktoren", duration: 4, height: 540, still: 2, reps: 1),
        "rudern_seilzug": TimerFilm(name: "rudern_seilzug", duration: 4, height: 540, still: 2, reps: 1),
        "latzug": TimerFilm(name: "latzug", duration: 4, height: 540, still: 2, reps: 1),
        "stretching": TimerFilm(name: "oberschenkel_hinten", duration: 8, height: 432, still: 1.792),
        "oberschenkel_hinten": TimerFilm(name: "oberschenkel_hinten", duration: 8, height: 432, still: 1.792, hold: 1.792...5.792, side: "links"),
        "oberschenkel_vorne": TimerFilm(name: "oberschenkel_vorne", duration: 8, height: 540, still: 1.792, hold: 1.792...5.792, side: "rechts"),
        "gesaess_dehnung": TimerFilm(name: "gesaess_dehnung", duration: 8, height: 384, still: 1.792, hold: 1.792...5.792, side: "rechts"),
        "wade": TimerFilm(name: "wade", duration: 8, height: 540, still: 1.792, hold: 1.792...5.792, side: "rechts"),
        "stretching_seite": TimerFilm(name: "stretching_seite", duration: 8, height: 540, still: 1.792, hold: 1.792...5.792, side: "rechts"),
        "pilates": TimerFilm(name: "pilates", duration: 4, height: 416, still: 0),
        "yoga": TimerFilm(name: "yoga", duration: 6, height: 540, still: 0),
    ]

    /// Das Wichtigste zur Ausführung, groß lesbar während der Übung. "!" am Anfang = vermeiden.
    static let keys: [String: [String]] = [
        "gehen": ["Aufrecht, Blick nach vorn", "Arme locker mitschwingen", "!Nicht am Geländer festhalten"],
        "cycling": ["Rücken lang", "Schultern locker", "Lenker eher hoch einstellen"],
        "rudergeraet": ["Erst Beine, dann Rücken, dann Arme", "Rücken lang", "!Hinten nicht weit zurücklehnen"],
        "transversus": ["Bauchnabel sanft nach innen ziehen", "Ruhig weiteratmen", "!Nicht pressen"],
        "becken_kippen": ["Po anspannen und aufrichten", "Nur das Becken bewegt sich", "!Nie bis zum Anschlag kippen"],
        "bauchatmung": ["Ruhig in den Bauch atmen", "Rippen weit werden lassen", "Schultern bleiben locker"],
        "hueftbeuger": ["Po anspannen", "Becken aufrichten", "!Kein Hohlkreuz"],
        "curl_up": ["Kopf und Schultern nur 2 cm hoch", "Hände unter dem unteren Rücken", "!Kinn nicht zur Brust ziehen"],
        "seitplanke": ["Po und Bauch fest", "Hüfte oben, Körper gerade", "Ruhig weiteratmen"],
        "vierfuessler_diagonal": ["Bein nur bis Hüfthöhe", "Bauch fest, Becken ruhig", "!Kein Hohlkreuz"],
        "kaefer": ["Unterer Rücken fest am Boden", "Arm und Bein lang strecken", "!Rücken hebt ab? Bein höher lassen"],
        "schulterbruecke": ["Po anspannen, Becken aufrichten", "Knie, Hüfte, Schulter in einer Linie", "!Nicht höher – kein Hohlkreuz"],
        "kniebeugen": ["Gewicht auf die Fersen", "Knie über den Füßen", "Rücken gerade, Bauch fest"],
        "rudern_band": ["Ellbogen eng nach hinten", "Schulterblätter zusammen", "!Nicht zurücklehnen"],
        "fersen_tippen": ["Rücken bleibt flach am Boden", "Knie bleibt gebeugt", "Ferse langsam senken"],
        "planke": ["Po und Bauch fest", "Ellbogen zu den Füßen ziehen", "!Becken nicht durchhängen lassen"],
        "liegestuetze": ["Po und Bauch fest", "Körper gerade wie ein Brett", "!Becken nicht durchhängen lassen"],
        "beindrehen_seite": ["Knie bleiben zusammen", "Nur der Fuß dreht nach oben", "Becken bleibt ruhig"],
        "beinpresse": ["Rücken und Po fest an der Lehne", "!Po hebt ab? Weniger tief", "!Knie nicht ganz durchstrecken"],
        "adduktoren": ["Gleichmäßig zusammendrücken", "Langsam zurück", "Rücken bleibt an der Lehne"],
        "abduktoren": ["Gleichmäßig auseinanderdrücken", "Langsam zurück", "Becken bleibt ruhig"],
        "rudern_seilzug": ["Ellbogen eng nach hinten", "Schulterblätter zusammen", "!Nicht vor- und zurückschaukeln"],
        "latzug": ["Stange vor dem Kopf zur Brust", "Rippen unten lassen", "!Kein Hohlkreuz"],
        "stretching": ["Sanft dehnen, ruhig atmen", "!Kein Hohlkreuz, keine Bauchlage"],
        "oberschenkel_hinten": ["Knie leicht gebeugt", "Rücken bleibt am Boden", "Sanft ziehen, ruhig atmen"],
        "oberschenkel_vorne": ["Erst Po anspannen, dann ziehen", "Knie zeigt nach unten", "!Kein Hohlkreuz"],
        "gesaess_dehnung": ["Knöchel aufs andere Knie", "Bein sanft heranziehen", "!Sticht es? Weniger ziehen"],
        "wade": ["Hintere Ferse bleibt am Boden", "Hinteres Knie gestreckt", "Körper in einer Linie"],
        "stretching_seite": ["Beide Füße flach am Boden", "Oberkörper aufrecht", "Sanft dehnen, ruhig atmen"],
        "pilates": ["Bauch fest, Rücken flach", "Ruhig weiteratmen", "!Bauchlage und Rückstrecken auslassen"],
        "yoga": ["Ruhig und tief atmen", "Drehungen nur sanft", "!Rückbeugen auslassen"],
    ]
}

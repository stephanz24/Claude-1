# RückenFit als native iPhone-App

Dieser Ordner enthält die App als natives Xcode-Projekt (Swift / SwiftUI,
ab iOS 17). Sie hat denselben Funktionsumfang wie die Web-App im
Hauptordner – Übungen abhaken, Booster, Kalender mit Nachtragen,
Verlaufs-Diagramm, Notizen – und zusätzlich eine tägliche Erinnerung.

## Auf dem eigenen iPhone installieren (ohne Developer-Konto)

Voraussetzungen: ein Mac mit **Xcode 16 oder neuer** (kostenlos im Mac App
Store), ein iPhone mit iOS 17 oder neuer, ein Ladekabel und eine Apple-ID.

1. Repository auf den Mac holen (z. B. auf GitHub „Code → Download ZIP“
   oder `git clone`).
2. `ios/RueckenFit.xcodeproj` doppelklicken – Xcode öffnet das Projekt.
3. **Apple-ID hinterlegen:** Xcode → Settings → Accounts → „+“ → Apple ID.
   Ein kostenloses Konto genügt; Xcode legt daraus ein „Personal Team“ an.
4. Links im Projektbaum ganz oben auf **RueckenFit** klicken → Reiter
   **Signing & Capabilities** → bei **Team** das Personal Team wählen.
   Erscheint eine Meldung, der Bundle Identifier sei bereits vergeben,
   einfach am Ende etwas anhängen, z. B. `de.stephanzabel.rueckenfit2`.
5. iPhone per Kabel anschließen, auf dem iPhone „Diesem Computer
   vertrauen“ bestätigen. Beim ersten Mal muss der **Entwicklermodus**
   eingeschaltet werden: iPhone-Einstellungen → Datenschutz & Sicherheit →
   Entwicklermodus → ein (Neustart).
6. Oben in Xcode neben dem Play-Knopf das iPhone als Ziel auswählen und
   **Run** (⌘R) drücken. Xcode baut die App und installiert sie.
7. Beim ersten Start blockt iOS: Einstellungen → Allgemein →
   VPN & Geräteverwaltung → die eigene Apple-ID antippen → **Vertrauen**.
   Danach startet die App normal vom Home-Bildschirm.

### Widget (Homescreen und Sperrbildschirm)

Die App bringt ein Widget mit: Männchen, „7 von 11“, Booster und Serie
(klein), dazu die nächsten offenen Übungen (mittel) sowie eine Ring-,
Zeilen- und Textanzeige für den Sperrbildschirm. App und Widget teilen
die Daten über eine **App Group** (`group.de.stephanzabel.rueckenfit`).

- In Schritt 4 das Team **auch beim Ziel „RueckenFitWidget“** wählen
  (links im Projekt, unter „Targets“).
- Unter **Signing & Capabilities** steht bei beiden Zielen „App Groups“
  mit `group.de.stephanzabel.rueckenfit`. Ist der Haken dort nicht
  gesetzt oder rot, einmal anklicken; Xcode legt die Gruppe dann an.
- Wurde der Bundle Identifier der App geändert (z. B. auf
  `de.stephanzabel.rueckenfit2`), muss der des Widgets genauso beginnen:
  `de.stephanzabel.rueckenfit2.widget`. Lehnt Xcode die App Group ab,
  auch dort hinten etwas anhängen – dann in `Shared/WidgetData.swift`
  (`appGroup`) und in beiden `.entitlements`-Dateien denselben Namen
  eintragen.
- Auf dem iPhone: Homescreen lange drücken → „Bearbeiten“ → „Widget
  hinzufügen“ → RückenFit. Sperrbildschirm: lange drücken → „Anpassen“.
  Zeigt das Widget „Öffne RückenFit einmal“, die App einmal öffnen.

**Wichtig bei der kostenlosen Signatur:** Die App läuft **7 Tage**, dann
verweigert iOS den Start, bis sie über Xcode erneut installiert wird (Schritt
6 wiederholen – die Daten bleiben erhalten). Mit einem Developer-Konto
(99 €/Jahr) entfällt diese Grenze.

## Daten aus der Web-App übernehmen

In der Web-App unter **Übersicht → Daten exportieren** tippen (kopiert alle
Einträge in die Zwischenablage), dann in der iPhone-App unter
**Mehr → Aus der Web-App übernehmen → Aus der Zwischenablage einfügen →
Importieren**.

## Aufbau

```
ios/
  RueckenFit.xcodeproj/        Xcode-Projekt (Ordner-synchronisiert – neue
                               Dateien im Ordner RueckenFit werden automatisch Teil der App)
  RueckenFit/
    RueckenFitApp.swift        Einstieg, Tabs
    Models/Catalog.swift       Übungen, Notizen, Farben
    Models/TimerPlan.swift     Vorgaben und Ablauf des Übungs-Timers (wie Web-App)
    Models/TimerFilm.swift     Videodaten und Merksätze je Übung (wie Web-App)
    Models/WorkoutTimer.swift  Laufender Timer, Töne, Vibration, Bildschirm anlassen
    Views/TimerFilmView.swift  Freigestelltes Video im Takt der Übung
    Videos/                    Übungsvideos (gleiche Dateien wie videos/ der Web-App)
    Views/WorkoutTimerView.swift  Vollbild-Timer, Einstellen, „Geschafft!“
    Models/DayEntry.swift      Ein Tag; Datums-Schlüssel "yyyy-MM-dd"
    Models/Store.swift         Speichern (JSON), Booster-Rechnung, Import/Export
    Views/TodayView.swift      Heute
    Views/BoosterView.swift    Booster-Karte und Muskel-Männchen (Canvas)
    Views/OverviewView.swift   Kalender, Statistik
    Views/DayEditorView.swift  Nachtragen eines Tages
    Views/TrendChartView.swift Verlaufs-Diagramm (Swift Charts)
    Views/SettingsView.swift   Erinnerung, Import/Export, Löschen
    Reminders.swift            Tägliche Mitteilung (lokal, ohne Server)
    Figur/bf_*.webp            Bewegungen des Männchens als Bildleisten
  RueckenFitWidget/            Widget (WidgetKit): Homescreen und Sperrbildschirm
  Shared/WidgetData.swift      Tagesstand, den die App für das Widget ablegt
  RueckenFit.entitlements,
  RueckenFitWidget.entitlements  App Group für den gemeinsamen Speicher
```

Das Datenformat der gespeicherten Datei entspricht dem der Web-App, damit
Exporte in beide Richtungen funktionieren.

## Automatischer Build

`.github/workflows/ios-build.yml` übersetzt die App bei jedem Push auf
einem macOS-Runner für den Simulator – ohne Signatur, nur als
Übersetzungs-Prüfung.

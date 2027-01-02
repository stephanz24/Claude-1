# RückenFit 💪

Eine ganz einfache App zum täglichen Abhaken Deiner Rücken-Übungen – als
**Progressive Web App (PWA)**, die Du direkt auf dem iPhone-Home-Bildschirm
installieren kannst. Kein App Store, kein Account, keine Kosten.

## Funktionen

- **Tägliche Übungsliste zum Abhaken**, in der Reihenfolge des Trainings:
  Aufwärmen, Mobilisieren, Kräftigen, Dehnen, Workouts. Ausgelegt für einen
  Gleitwirbel L5/S1: keine Übungen mit Rückstreckung oder in Bauchlage.
  Markiert als **★ Kern** (täglich, = Tages-Soll von 11), **optional**
  (wenn Zeit ist) und **🏋️ Studio** (nur mit Gerät). Für das Soll zählt
  jede Übung der Liste, im Studio also z. B. Beinpresse statt Kniebeugen.
  Die Hinweise nennen die Menge (Halte-Übungen 5-3-1 × 8 bis 10 Sekunden,
  dynamische 3 Sätze) – lieber kurz und sauber als bis zur Erschöpfung.
  - Aufwärmen: Zügiges Gehen / Wandern 30 Min. ★ (am besten bergauf auf dem
    Laufband), Indoor Cycling (Peloton, zählt statt Gehen), Rudergerät
    (kurz und locker, nur an guten Tagen)
  - Mobilisieren: Transversus ★, Becken kippen im Stehen ★, Bauchatmung,
    Hüftbeuger-Streckung ★ (kurz, damit sich das Becken aufrichten lässt)
  - Kräftigen: Curl-up ★, Seitplanke ★, Vierfüßler diagonal ★, Großer Käfer ★,
    Schulterbrücke ★, Kniebeugen ★, Rudern mit Theraband (oberer Rücken),
    Fersen-Tippen, Planke, Liegestütze, Beindrehen in Seitenlage; im Studio
    Beinpresse, Adduktoren- und Abduktoren-Maschine, Rudern am Seilzug, Latzug
  - Dehnen (zum Schluss): Lower Body Stretch (Peloton, Extra), Oberschenkel
    hinten ★, Oberschenkel vorne, Gesäß-Dehnung (Figure 4), Wade dehnen,
    Stretching in die Seite
  - Workouts: Pilates (zählt als voller Tag), Yoga (Extra)
- **Timer:** Übung antippen, und der Zähler läuft im Vollbild los: Der ganze
  Bildschirm ist der Fortschrittsbalken, große Zahl für Sekunden oder
  Wiederholungen, Ansagen für Seitenwechsel und Pausen, Töne und Vibration
  (iPhone-App). Am Ende ist die Übung abgehakt, ein Tipp startet die nächste
  offene Kern-Übung. Der Bildschirm bleibt an (Web-App: ab iOS 18.4). Dabei
  läuft ein Video zur richtigen Ausführung im Takt mit (je Seite gespiegelt),
  darunter stehen zwei bis drei Merksätze, ✕ = vermeiden. Die Videos
  (`videos/*.mp4`, oben Farbe, unten Deckkraft, KI-erzeugt) werden einmal geladen
  und laufen danach auch offline. „Einstellen“ ändert
  Sätze, Wiederholungen, Sekunden, Tempo und Pause je Übung (gespeichert unter
  `rueckenfit-timer-v1`, getrennt von den Trainingsdaten). Der Kreis links hakt
  sofort ab, ohne Timer. Beim Nachtragen gibt es keinen Timer.
- **Frühere Übungen:** Sit-ups, Beinheben in Bauchlage und Superman sind
  seit dem 28. Dezember 2026 stillgelegt. Sie bleiben in Verlauf und
  Statistik (grau, „früher“); Tage davor werden weiter mit dem damaligen
  Soll von 18 Übungen bewertet, damit Kalender, Serien und Booster gleich bleiben.
  „Unterer Rücken: Knie zur Brust“ ist seit dem 1. Januar 2027 stillgelegt
- **Stehzeit:** Pro Tag optional „Stehen am Stück (Minuten, ohne
  Nachwehen)“. Im Verlauf ein eigenes Diagramm (Monat / 12 Monate) mit
  Durchschnitt und Wochenziel (Ø der letzten 7 Tage + 10 %)
- **Booster-Bühne:** Ein gezeichnetes Männchen lebt auf einer kleinen
  Bühne. Seine Bewegungen sind kurze, flüssige Bildfolgen (12 Bilder pro
  Sekunde, aus KI-Videos aufbereitet, `figur/bf_*.webp`): Winken,
  Kniebeugen, Liegestütze, Bizeps-Pose, Jubel-Sprünge und Gähnen. Es redet
  in Sprechblasen, begrüßt Dich, jubelt bei jeder abgehakten Übung und
  feiert volle Tage. Antippen bringt es in Bewegung. Neue Bewegungen
  schaltet es ab bestimmten Booster-Werten frei (Winken 2, Kniebeugen 3,
  Liegestütze 5, Bizeps 7, Jubel 9, goldener Glanz 10). Der Booster (0–10)
  ist ein gewichteter Schnitt der letzten 14 Tage: alle 11 Kern-Übungen
  (oder 11 beliebige der Liste) oder Pilates = voller Tag, weniger zählt
  anteilig, Lower Body Stretch und Yoga geben einen Bonus. Tage vor dem
  28.12.2026 zählen wie damals (10 Übungen, Gehen und Peloton als Bonus).
  Pausen machen das Männchen wieder müde. Bei „Bewegung reduzieren“ steht
  es still
- **Muskel-Karte:** In der Übersicht zeigt ein Körper (vorne und hinten),
  welche 15 Muskelgruppen Du gerade aufbaust (grün, mind. 2× pro Woche in
  den letzten 14 Tagen), welche brach liegen (gelb, zuletzt zu selten) und
  welche vernachlässigt sind (rot schraffiert, kaum trainiert). Berechnet
  aus den abgehakten Übungen; folgt dem angezeigten Monat. Antippen zeigt,
  wie oft ein Muskel dran war, womit, und welche Übung hilft
- **Symbole und Serien:** Jede Übung hat ein eigenes Symbol, farbig nach
  Mobilisieren, Dehnen, Kräftigen und Workout. Eine Flamme zeigt, wie
  viele Tage am Stück eine Übung gemacht wurde (⏳ = heute noch
  fortsetzen). Bei 3, 5, 7, 10, 14, 21, 30 … Tagen gibt es eine Feier mit
  Konfetti und einem Titel wie „Wochen-Held“
- **Tage nachtragen:** In der Monatsübersicht einen beliebigen Tag
  antippen – dort lassen sich Übungen, Gefühls-Wert und Notizen
  rückwirkend eintragen und jederzeit wieder ändern
- **Tages-Notizen für die Rück-Analyse:** Schmerzmittel genommen,
  Voltaren aufgetragen, Physio-Termin, anstrengender Tag mit viel
  Stehen – erscheinen als farbige Punkte im Kalender und als Zähler in
  der Monatsstatistik
- **Gefühls-Skala 1–10:** Beim Öffnen der App wählst Du mit einem Tipp,
  wie es Dir körperlich (Rücken) gerade geht
- **Monatsübersicht:** Kalender, der zeigt, an welchen Tagen Du trainiert
  hast (grün = alles geschafft, gelb = teilweise) plus Dein Tages-Gefühl
- **Verlaufs-Diagramm:** Zeigt den Gefühls-Wert als Kurve – wahlweise
  Tag für Tag im gewählten Monat oder als Monats-Durchschnitt über die
  letzten zwölf Monate. Darunter ein Streifen, der pro Tag anzeigt, wie
  viele Übungen geschafft wurden (je dunkler, desto mehr); Antippen oder
  Wischen zeigt die Werte des einzelnen Tages
- **Übungen im Überblick:** In der Web-App eine Übungs-Spirale (D3.js):
  ein leuchtender Strahl pro Übung, im Uhrzeigersinn nach Häufigkeit
  sortiert. Alle Strahlen sind gleich dick, nur die Länge zeigt den Wert
  (linear, mit Messringen bei 25/50/75/100 % der Tage); außen stehen
  Symbol und genaue Anzahl. Antippen zeigt in der Mitte Name, Anzahl,
  Anteil und Platz. Darunter die genaue Liste zum Aufklappen. Umschaltbar
  zwischen angezeigtem Monat und insgesamt. In der iPhone-App als
  Balkendiagramm
- **Statistik:** Tage komplett, Tage trainiert, durchschnittliches Gefühl
- **Offline-fähig:** Funktioniert auch ohne Internet, alle Daten bleiben
  lokal auf Deinem iPhone (localStorage) – nichts wird irgendwohin gesendet

## So bekommst Du die App aufs iPhone

1. **Veröffentlichen über GitHub Pages** (einmalig):
   - Diesen Branch in den Standard-Branch (z. B. `main`) mergen
   - Im Repository auf GitHub: **Settings → Pages → Source: „Deploy from a
     branch"**, Branch `main`, Ordner `/ (root)` wählen und speichern
   - Hinweis: Bei einem privaten Repository braucht GitHub Pages einen
     Bezahl-Plan – alternativ das Repository öffentlich machen (die App
     enthält keine persönlichen Daten, Deine Einträge bleiben nur auf dem
     Handy) oder einen kostenlosen Host wie Netlify/Vercel nutzen
2. **Auf dem iPhone installieren:**
   - Die GitHub-Pages-Adresse (z. B.
     `https://stephanz24.github.io/Claude-1/`) in **Safari** öffnen
   - Auf das **Teilen-Symbol** (Quadrat mit Pfeil nach oben) tippen
   - **„Zum Home-Bildschirm"** wählen und bestätigen
   - Fertig – die App liegt mit eigenem Icon auf dem Home-Bildschirm und
     öffnet sich wie eine normale App im Vollbild

## Technik

- Eine einzige `index.html` mit HTML, CSS und JavaScript – keine
  Frameworks; einzige Bibliothek ist D3.js für die Übungs-Spirale
- `manifest.webmanifest` + `sw.js` (Service Worker) machen daraus eine
  installierbare, offline-fähige PWA
- `vendor/d3.v7.min.js`: D3.js 7.9.2 (ISC-Lizenz, siehe
  `vendor/d3-LICENSE.txt`) liegt lokal in der App und wird vom Service
  Worker zwischengespeichert, damit die Spirale auch offline funktioniert
- Daten werden pro Tag unter dem Schlüssel `rueckenfit-v1` im
  localStorage gespeichert: `{ "yyyy-mm-dd": { done, feel, factors, standMin? } }`.
  `standMin` ist optional; alte Sicherungen ohne das Feld lassen sich
  weiter einlesen (Web: „Daten sichern → Sicherung einfügen“, iPhone:
  „Mehr → Aus der Web-App übernehmen“)
- Beim ersten Start nach dem Umbau legt die App einmalig eine
  unveränderte Kopie aller Daten ab (Web: `rueckenfit-v1-kopie-vor-umbau`,
  exportierbar unter „Daten sichern“; iPhone: `rueckenfit-kopie-vor-umbau.json`)

## Lokal ausprobieren

```bash
python3 -m http.server 8000
# dann http://localhost:8000 im Browser öffnen
```

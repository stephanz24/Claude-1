import SwiftUI
import WidgetKit

// RückenFit-Widget: Tagesfortschritt mit Männchen (Homescreen) und kleine Anzeige (Sperrbildschirm).
// Die Daten schreibt die App in den gemeinsamen Speicher (siehe Shared/WidgetData.swift).

@main
struct RueckenFitWidgets: WidgetBundle {
    var body: some Widget {
        RueckenFitProgressWidget()
    }
}

// MARK: - Daten

struct ProgressEntry: TimelineEntry {
    let date: Date
    /// nil: Die App wurde noch nicht geöffnet (oder der gemeinsame Speicher fehlt)
    let day: WidgetDay?
}

struct ProgressProvider: TimelineProvider {
    static let sample = WidgetDay(key: "", done: 7, total: 11, power: 6.2, streak: 3,
                                  open: ["Schulterbrücke", "Kniebeugen", "Seitplanke"])

    func placeholder(in context: Context) -> ProgressEntry {
        ProgressEntry(date: Date(), day: Self.sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (ProgressEntry) -> Void) {
        let data = WidgetData.load()
        let day = data?.day(for: WidgetData.key(Date())) ?? (context.isPreview ? Self.sample : nil)
        completion(ProgressEntry(date: Date(), day: day))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ProgressEntry>) -> Void) {
        let now = Date()
        let data = WidgetData.load()
        let cal = Calendar.current
        let midnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now)
        var entries = [ProgressEntry(date: now, day: data?.day(for: WidgetData.key(now)))]
        // Um Mitternacht beginnt ein neuer Tag – auch wenn die App nicht geöffnet wird
        entries.append(ProgressEntry(date: midnight, day: data?.day(for: WidgetData.key(midnight))))
        completion(Timeline(entries: entries, policy: .after(midnight.addingTimeInterval(24 * 3600))))
    }
}

// MARK: - Widget

struct RueckenFitProgressWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "RueckenFitProgress", provider: ProgressProvider()) { entry in
            ProgressWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color("WidgetBackground") }
        }
        .configurationDisplayName("RückenFit")
        .description("Dein Tagesfortschritt, Booster und Männchen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

private enum WColors {
    static let green = Color(red: 0.149, green: 0.627, blue: 0.467)
    static let gold = Color(red: 0.961, green: 0.722, blue: 0.180)
}

struct ProgressWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ProgressEntry

    var body: some View {
        if let day = entry.day {
            switch family {
            case .systemMedium: MediumView(day: day)
            case .accessoryCircular: CircularView(day: day)
            case .accessoryRectangular: RectangularView(day: day)
            case .accessoryInline: Text("RückenFit \(day.done)/\(day.total)")
            default: SmallView(day: day)
            }
        } else {
            switch family {
            case .accessoryCircular, .accessoryRectangular, .accessoryInline:
                Text("RückenFit öffnen")
            default:
                VStack(spacing: 6) {
                    Image("bf_winken").resizable().scaledToFit()
                    Text("Öffne RückenFit einmal, dann geht's los.")
                        .font(.caption2).multilineTextAlignment(.center).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Fortschrittsbalken
private struct Bar: View {
    let day: WidgetDay

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.2))
                Capsule()
                    .fill(day.isComplete ? WColors.gold : WColors.green)
                    .frame(width: geo.size.width * min(1, Double(day.done) / Double(max(1, day.total))))
            }
        }
        .frame(height: 7)
    }
}

/// Booster und Serie in einer Zeile
private struct BoostLine: View {
    let day: WidgetDay

    var body: some View {
        HStack(spacing: 8) {
            Label(day.powerText, systemImage: "bolt.fill")
            if day.streak > 0 { Label("\(day.streak)", systemImage: "flame.fill") }
        }
        .labelStyle(TightLabel())
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.secondary)
    }
}

private struct TightLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 2) { configuration.icon; configuration.title }
    }
}

private struct SmallView: View {
    let day: WidgetDay

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom, spacing: 4) {
                Image(day.figure).resizable().scaledToFit()
                    .frame(maxHeight: .infinity, alignment: .bottom)
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(day.done)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(day.isComplete ? WColors.gold : WColors.green)
                    Text("von \(day.total)").font(.caption2).foregroundStyle(.secondary)
                }
            }
            Bar(day: day)
            BoostLine(day: day)
        }
    }
}

private struct MediumView: View {
    let day: WidgetDay

    var body: some View {
        HStack(spacing: 12) {
            Image(day.figure).resizable().scaledToFit()
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(day.done)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(day.isComplete ? WColors.gold : WColors.green)
                    Text("von \(day.total) Übungen").font(.footnote).foregroundStyle(.secondary)
                }
                Bar(day: day)
                if day.isComplete {
                    Text("Alles geschafft – voller Tag! 🎉").font(.caption.weight(.semibold))
                } else if !day.open.isEmpty {
                    Text("Als Nächstes").font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    ForEach(day.open.prefix(3), id: \.self) { name in
                        Text("• " + name).font(.caption).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                BoostLine(day: day)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct CircularView: View {
    let day: WidgetDay

    var body: some View {
        Gauge(value: Double(min(day.done, day.total)), in: 0...Double(max(1, day.total))) {
            Image(systemName: "figure.strengthtraining.functional")
        } currentValueLabel: {
            Text("\(day.done)/\(day.total)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }
}

private struct RectangularView: View {
    let day: WidgetDay

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("RückenFit").font(.headline).widgetAccentable()
            Text(day.isComplete ? "Voller Tag! 🎉" : "\(day.done) von \(day.total) Übungen")
            Text("Booster \(day.powerText)" + (day.streak > 0 ? " · Serie \(day.streak)" : ""))
                .foregroundStyle(.secondary)
        }
        .font(.caption)
    }
}

import SwiftUI

// Booster-Männchen: gezeichnete Bilder (Assets bf_*), Posen und Bewegungsabläufe.
// Bühnen-Koordinaten wie in der Web-App: 320 breit, y von -30 bis 170, Boden bei y = 161,5.
// Alle Bilder haben dieselbe Bodenlinie (bei 98,74 % ihrer Höhe).

/// Die Bilder des Männchens
enum BFImage: String, CaseIterable {
    case muede, winken, flex, flexMax = "flex_max", jubel
    case knieOben = "knie_oben", knieUnten = "knie_unten", liegeOben = "liege_oben", liegeUnten = "liege_unten"

    var assetName: String { "bf_" + rawValue }
    var isPushup: Bool { self == .liegeOben || self == .liegeUnten }

    /// Grundpose nach Booster-Stand
    static func base(power: Double, isMax: Bool) -> BFImage {
        if isMax { return .flexMax }
        if power >= 8 { return .flex }
        return power >= 2 ? .winken : .muede
    }
}

/// Was gerade gezeigt wird: Bild plus kleine Verschiebung
struct BFPose {
    var image: BFImage = .winken
    var lift = 0.0
    var rot = 0.0
    var sx = 1.0
    var sy = 1.0

    mutating func approach(_ target: BFPose, k: Double) {
        lift += (target.lift - lift) * k
        rot += (target.rot - rot) * k
        sx += (target.sx - sx) * k
        sy += (target.sy - sy) * k
        image = target.image
    }
}

// MARK: - Bewegungen

enum BFAction: CaseIterable {
    case wave, yawn, squat, pushup, flex, cheer, victory

    var duration: Double {
        switch self {
        case .wave: return 2.4
        case .yawn: return 3.4
        case .squat: return 4.2
        case .pushup: return 4.8
        case .flex: return 2.6
        case .cheer: return 1.4
        case .victory: return 2.8
        }
    }

    private static func wave(_ p: Double, _ n: Double) -> Double { sin(p * n * .pi * 2) }
    /// true in der unteren Hälfte jeder der n Wiederholungen
    private static func down(_ p: Double, _ n: Double) -> Bool {
        let q = (p * n).truncatingRemainder(dividingBy: 1)
        return q > 0.28 && q < 0.72
    }

    /// Pose zum Fortschritt p (0 … 1)
    func pose(_ p: Double, isMax: Bool) -> BFPose {
        var P = BFPose()
        switch self {
        case .wave:
            P.image = .winken; P.rot = Self.wave(p, 2) * 2.5; P.lift = abs(Self.wave(p, 2)) * 2
        case .yawn:
            P.image = .muede; P.rot = -sin(p * .pi) * 4; P.sy = 1 + sin(p * .pi) * 0.02
        case .squat:
            P.image = Self.down(p, 3) ? .knieUnten : .knieOben
        case .pushup:
            P.image = Self.down(p, 4) ? .liegeUnten : .liegeOben
        case .flex:
            let pump = (1 - cos(p * 3 * .pi * 2)) / 2
            P.image = isMax ? .flexMax : .flex; P.sx = 1 + pump * 0.03; P.sy = 1 + pump * 0.015; P.lift = pump * 1.5
        case .cheer:
            P.image = .jubel; P.lift = sin(p * .pi) * 16
        case .victory:
            P.image = .jubel; P.lift = abs(sin(p * 2 * .pi)) * 18; P.rot = Self.wave(p, 1) * 3
        }
        return P
    }
}

// MARK: - Belohnungen: neue Bewegungen

struct BFUnlock {
    let at: Double
    let key: String
    let name: String
    let to: String

    static let all: [BFUnlock] = [
        BFUnlock(at: 2, key: "wave", name: "Aufstehen & Winken 👋", to: "bis ich aufstehe und Dir winke"),
        BFUnlock(at: 3, key: "squat", name: "Kniebeugen", to: "bis zu meinen Kniebeugen"),
        BFUnlock(at: 5, key: "pushup", name: "Liegestütze 💪", to: "bis zu meinen Liegestützen"),
        BFUnlock(at: 7, key: "flex", name: "Bizeps-Pose 💪", to: "bis zur Bizeps-Pose"),
        BFUnlock(at: 9, key: "cheer", name: "Jubel-Sprünge 🎉", to: "bis zu meinen Jubel-Sprüngen"),
        BFUnlock(at: 10, key: "glow", name: "Goldener Booster-Glanz ✨", to: "bis zum goldenen Glanz"),
    ]

    static func items(for power: Double) -> Set<String> {
        Set(all.filter { power >= $0.at }.map { $0.key })
    }

    /// Was das Männchen beim aktuellen Stand von sich aus macht
    static func pool(power: Double, items: Set<String>) -> [BFAction] {
        if power < 2 { return [.yawn] }
        var pool: [BFAction] = [.wave]
        if items.contains("squat") { pool.append(.squat) }
        if items.contains("pushup") { pool += [.pushup, .pushup] }
        if items.contains("flex") { pool.append(.flex) }
        if items.contains("cheer") { pool.append(.victory) }
        return pool
    }
}

/// Farben der Bühne
enum BFColors {
    static let ink = Color(hex: 0x15261F)
    static let gold = Color(hex: 0xF5B82E)
    static let zzz = Color(hex: 0x2F62C0)
}

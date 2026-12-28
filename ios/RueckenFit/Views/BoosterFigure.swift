import SwiftUI
import UIKit

// Booster-Männchen: gezeichnete Standbilder (Assets bf_*), Bewegungen als Bildfolgen (Figur/bf_*.webp).
// Bühnen-Koordinaten wie in der Web-App: 320 breit, y von -30 bis 170, Boden bei y = 161,5.
// Alle Bilder haben dieselbe Bodenlinie (bei 98,74 % ihrer Höhe).

/// Standbilder des Männchens für die Ruhepose
enum BFImage: String, CaseIterable {
    case muede, winken, flex, flexMax = "flex_max"

    var assetName: String { "bf_" + rawValue }

    /// Grundpose nach Booster-Stand
    static func base(power: Double, isMax: Bool) -> BFImage {
        if isMax { return .flexMax }
        if power >= 8 { return .flex }
        return power >= 2 ? .winken : .muede
    }
}

/// Eine Bewegung als Bildfolge aus einem kurzen Video (Figur/bf_<name>.webp, Raster mit `cols` Spalten).
/// x/y/w/h: Ausschnitt im 512 × 478-Raster der Standbilder (y < 0 = über dem Kopf).
struct BFAnim {
    let name: String
    let n: Int
    let fps: Double
    let cols: Int
    let x: Double, y: Double, w: Double, h: Double

    var duration: Double { Double(n) / fps }

    // BF_ANIMS: aus der Bildaufbereitung (wie in index.html)
    static let wave = BFAnim(name: "wave", n: 48, fps: 12, cols: 8, x: 105, y: 3, w: 254, h: 471)
    static let yawn = BFAnim(name: "yawn", n: 48, fps: 12, cols: 8, x: 3, y: -9, w: 509, h: 483)
    static let squat = BFAnim(name: "squat", n: 48, fps: 12, cols: 8, x: 175, y: 6, w: 290, h: 468)
    static let pushup = BFAnim(name: "pushup", n: 48, fps: 12, cols: 8, x: 0, y: 162, w: 488, h: 312)
    static let flex = BFAnim(name: "flex", n: 48, fps: 12, cols: 8, x: 134, y: 2, w: 251, h: 472)
    static let cheer = BFAnim(name: "cheer", n: 48, fps: 12, cols: 8, x: 132, y: -62, w: 268, h: 539)
    // END BF_ANIMS
}

/// Einzelbilder der Bewegungen, einmal aus den Bildleisten geschnitten und dann behalten (nur im Haupt-Thread benutzt)
enum BFFrames {
    private static var cache: [String: [CGImage]] = [:]

    static func frames(_ a: BFAnim) -> [CGImage] {
        if let f = cache[a.name] { return f }
        var out: [CGImage] = []
        if let path = Bundle.main.path(forResource: "bf_" + a.name, ofType: "webp"),
           let sheet = UIImage(contentsOfFile: path)?.cgImage {
            let rows = (a.n + a.cols - 1) / a.cols
            let fw = sheet.width / a.cols, fh = sheet.height / rows
            for i in 0..<a.n {
                let r = CGRect(x: (i % a.cols) * fw, y: (i / a.cols) * fh, width: fw, height: fh)
                if let f = sheet.cropping(to: r) { out.append(f) }
            }
        }
        cache[a.name] = out
        return out
    }
}

/// Was gerade gezeigt wird: Standbild oder Bild einer Bewegung, plus kleine Verschiebung
struct BFPose {
    var image: BFImage = .winken
    var anim: BFAnim? = nil
    var frame = 0
    var lift = 0.0
    var rot = 0.0
    var sx = 1.0
    var sy = 1.0

    /// Welche Ebene sichtbar ist (zum Überblenden beim Wechsel)
    var layerID: String { anim.map { "a:" + $0.name } ?? image.rawValue }
    var isPushup: Bool { anim?.name == "pushup" }
    var isSitting: Bool { anim?.name == "yawn" || (anim == nil && image == .muede) }

    mutating func approach(_ target: BFPose, k: Double) {
        lift += (target.lift - lift) * k
        rot += (target.rot - rot) * k
        sx += (target.sx - sx) * k
        sy += (target.sy - sy) * k
        image = target.image
        anim = target.anim
        frame = target.frame
    }
}

// MARK: - Bewegungen

enum BFAction: CaseIterable {
    case wave, yawn, squat, pushup, flex, cheer, victory

    var anim: BFAnim {
        switch self {
        case .wave: return .wave
        case .yawn: return .yawn
        case .squat: return .squat
        case .pushup: return .pushup
        case .flex: return .flex
        case .cheer, .victory: return .cheer
        }
    }

    var duration: Double { anim.duration }

    /// Pose nach `elapsed` Sekunden
    func pose(elapsed: Double, base: BFImage) -> BFPose {
        var P = BFPose()
        P.image = base
        P.anim = anim
        P.frame = min(anim.n - 1, max(0, Int(elapsed * anim.fps)))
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

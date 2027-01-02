// Prüft in der Automatik auf den Bildschirmfotos, dass das Übungsvideo zu sehen ist (grünes T-Shirt der Figur)
// und sich zwischen zwei Fotos bewegt. Dazu eine grobe Karte des Bildes fürs Log.
// Aufruf: bildcheck foto.jpg [späteres-foto.jpg]
import CoreGraphics
import Foundation
import ImageIO

let columns = 196

func load(_ path: String) -> (width: Int, height: Int, pixels: [UInt8]) {
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { print("error: \(path) nicht lesbar"); exit(1) }
    let rows = columns * image.height / image.width
    var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
    pixels.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: columns, height: rows, bitsPerComponent: 8, bytesPerRow: columns * 4,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: columns, height: rows))
    }
    return (columns, rows, pixels)
}

func kind(_ i: Int, _ pixels: [UInt8]) -> Character {
    let r = Double(pixels[i * 4]), g = Double(pixels[i * 4 + 1]), b = Double(pixels[i * 4 + 2])
    if g > 70, g > r * 1.6, g > b * 1.4 { return "G" }          // T-Shirt
    if min(r, g, b) > 215 { return "W" }                         // Schrift, Knöpfe
    if r > 190, g > 120, g < 190, b > 70, b < 160 { return "h" } // Haut
    return "."
}

let first = load(CommandLine.arguments[1])
let count = first.width * first.height
let shirt = (0..<count).filter { kind($0, first.pixels) == "G" }
let share = 100 * Double(shirt.count) / Double(count)
guard share > 0.2 else { print("error: \(CommandLine.arguments[1]): Video nicht zu sehen (\(share) %)"); exit(1) }
let xs = shirt.map { $0 % columns * 100 / columns }, ys = shirt.map { $0 / columns * 100 / first.height }
print("Bild \(CommandLine.arguments[1]): Figur \(String(format: "%.2f", share)) %, x \(xs.min()!)–\(xs.max()!), y \(ys.min()!)–\(ys.max()!)")

if CommandLine.arguments.count > 2 {
    let second = load(CommandLine.arguments[2])
    let top = first.height * 15 / 100, bottom = first.height * 50 / 100
    let moved = (top * columns..<bottom * columns).filter {
        (kind($0, first.pixels) == "h") != (kind($0, second.pixels) == "h") || (kind($0, first.pixels) == "G") != (kind($0, second.pixels) == "G")
    }.count
    print("Bild Bewegung: \(moved) Punkte")
    guard moved > 40 else { print("error: Video steht"); exit(1) }
}

for y in stride(from: 0, to: first.height - 5, by: 6) {
    var line = ""
    for x in stride(from: 0, to: columns - 2, by: 3) {
        var found: [Character: Int] = [:]
        for dy in 0..<6 { for dx in 0..<3 { found[kind((y + dy) * columns + x + dx, first.pixels), default: 0] += 1 } }
        line.append("GhW".first { found[$0, default: 0] >= ($0 == "W" ? 3 : 6) } ?? ".")
    }
    print("Karte " + line)
}

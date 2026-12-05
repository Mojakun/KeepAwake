// Draws the app icon, a white cup on a saucer, and writes an .iconset folder with every
// size macOS uses. Turn it into AppIcon.icns with: iconutil -c icns <dir>/AppIcon.iconset
// Usage: swift scripts/icon/make-icon.swift <output directory>
// Drawn with paths rather than SF Symbols, whose license doesn't allow them in app icons.
import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
    .appendingPathComponent("AppIcon.iconset")

/// Draws on a 1024×1024 canvas (AppKit's y axis points up): a plain white cup and saucer on a
/// single-color rounded square, in the spirit of the menu bar icon
/// - Parameters:
///   - scale: pixels per canvas point, for the parts that don't follow the drawing transform
///   - small: 16 and 32 pixels, where thin parts would blur: no shadow, a thicker handle and a wider gap
func draw(scale: Double, small: Bool) {
    // Everything spans y 337...687, centered on the tile's 512
    // The macOS icon shape: a rounded square inset from the canvas, with a soft shadow
    let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
    let shape = NSBezierPath(roundedRect: tile, xRadius: 185, yRadius: 185)
    NSGraphicsContext.saveGraphicsState()
    if !small {
        // A shadow's offset and blur are in pixels, not in the scaled canvas
        let shadow = NSShadow()
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.25)
        shadow.shadowOffset = NSSize(width: 0, height: -8 * scale)
        shadow.shadowBlurRadius = 20 * scale
        shadow.set()
    }
    NSColor(srgbRed: 0.93, green: 0.55, blue: 0.22, alpha: 1).setFill()
    shape.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSColor.white.setFill()
    NSColor.white.setStroke()

    // Cup: a rounded rectangle, flat on top. The solid cup outweighs the thin handle, so cup and
    // handle sit 36 points right of their geometric center to look centered
    let cup = NSBezierPath(roundedRect: NSRect(x: 318, y: 397, width: 340, height: 290), xRadius: 70, yRadius: 70)
    cup.append(NSBezierPath(rect: NSRect(x: 318, y: 617, width: 340, height: 70)))
    cup.fill()

    // Handle
    let handle = NSBezierPath(roundedRect: NSRect(x: 618, y: 467, width: 140, height: 160), xRadius: 70, yRadius: 70)
    handle.lineWidth = small ? 64 : 40
    handle.stroke()

    // Saucer, centered on the tile
    let saucerY = small ? 307.0 : 337.0   // a wider gap below the cup when small
    NSBezierPath(roundedRect: NSRect(x: 250, y: saucerY, width: 524, height: 40), xRadius: 20, yRadius: 20).fill()
}

try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
// The file names iconutil expects, and their sizes in pixels
let sizes: [(String, Int)] = [
    ("icon_16x16", 16), ("icon_16x16@2x", 32), ("icon_32x32", 32), ("icon_32x32@2x", 64),
    ("icon_128x128", 128), ("icon_128x128@2x", 256), ("icon_256x256", 256), ("icon_256x256@2x", 512),
    ("icon_512x512", 512), ("icon_512x512@2x", 1024),
]
for (name, pixels) in sizes {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)
    else { fatalError("Could not create \(name)") }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = Double(pixels) / 1024
    let transform = NSAffineTransform()
    transform.scale(by: scale)
    transform.concat()
    draw(scale: scale, small: pixels <= 32)
    NSGraphicsContext.restoreGraphicsState()
    // Tag the pixels as sRGB, the space the colors above are given in
    guard let png = rep.retagging(with: .sRGB)?.representation(using: .png, properties: [:]) else { fatalError("Could not encode \(name)") }
    try png.write(to: output.appendingPathComponent("\(name).png"))
}

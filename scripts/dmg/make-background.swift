// Draws the DMG window background: an arrow from the app (left) to Applications (right)
// and a one-line instruction. Writes background.png and background@2x.png (Retina).
// Usage: swift scripts/dmg/make-background.swift <output directory>
// The sizes and positions must match scripts/dmg/settings.py.
import AppKit

let width = 600.0, height = 360.0
let iconY = 170.0                       // icon centers, from the top
let appX = 160.0, applicationsX = 440.0
let output = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")

func draw() {
    NSColor(calibratedWhite: 0.97, alpha: 1).setFill()
    NSRect(x: 0, y: 0, width: width, height: height).fill()

    // Arrow between the icons (AppKit's y axis points up)
    let y = height - iconY
    let start = appX + 75, end = applicationsX - 75
    let arrow = NSBezierPath()
    arrow.lineWidth = 6
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    arrow.move(to: NSPoint(x: start, y: y))
    arrow.line(to: NSPoint(x: end, y: y))
    arrow.move(to: NSPoint(x: end - 18, y: y + 16))
    arrow.line(to: NSPoint(x: end, y: y))
    arrow.line(to: NSPoint(x: end - 18, y: y - 16))
    NSColor(calibratedWhite: 0.55, alpha: 1).setStroke()
    arrow.stroke()

    let text = "Drag KeepAwake onto Applications" as NSString
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .medium),
        .foregroundColor: NSColor(calibratedWhite: 0.35, alpha: 1),
        .paragraphStyle: style,
    ]
    text.draw(in: NSRect(x: 0, y: 50, width: width, height: 24), withAttributes: attributes)
}

for scale in [1.0, 2.0] {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(width * scale), pixelsHigh: Int(height * scale),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .calibratedRGB, bytesPerRow: 0, bitsPerPixel: 0)
    else { fatalError("Could not create the image") }
    rep.size = NSSize(width: width, height: height)   // points, so the 2x image keeps the same layout
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    let name = scale == 1 ? "background.png" : "background@2x.png"
    guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode \(name)") }
    try png.write(to: output.appendingPathComponent(name))
}

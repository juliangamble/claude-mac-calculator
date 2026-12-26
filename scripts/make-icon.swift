// Draws the app icon and writes Resources/AppIcon.icns.
// Run from the project folder: swift scripts/make-icon.swift
import AppKit

func drawIcon(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

    // Everything below is laid out on a 1024-point canvas.
    let scale = CGFloat(pixels) / 1024
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)

    let tile = NSBezierPath(
        roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
    NSGradient(
        starting: NSColor(srgbRed: 1.0, green: 0.68, blue: 0.30, alpha: 1),
        ending: NSColor(srgbRed: 0.95, green: 0.45, blue: 0.10, alpha: 1))!.draw(in: tile, angle: -90)

    NSColor.white.set()
    let arm: CGFloat = 95
    func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
        let path = NSBezierPath()
        path.lineWidth = 52
        path.lineCapStyle = .round
        path.move(to: NSPoint(x: x1, y: y1))
        path.line(to: NSPoint(x: x2, y: y2))
        path.stroke()
    }
    func dot(_ x: CGFloat, _ y: CGFloat) {
        NSBezierPath(ovalIn: NSRect(x: x - 34, y: y - 34, width: 68, height: 68)).fill()
    }
    let left: CGFloat = 342, right: CGFloat = 682, top: CGFloat = 682, bottom: CGFloat = 342
    let diagonal = arm * 0.78

    // Plus, minus, times, divide
    line(left - arm, top, left + arm, top)
    line(left, top - arm, left, top + arm)
    line(right - arm, top, right + arm, top)
    line(left - diagonal, bottom - diagonal, left + diagonal, bottom + diagonal)
    line(left - diagonal, bottom + diagonal, left + diagonal, bottom - diagonal)
    line(right - arm, bottom, right + arm, bottom)
    dot(right, bottom + 88)
    dot(right, bottom - 88)

    NSGraphicsContext.restoreGraphicsState()
    return bitmap.representation(using: .png, properties: [:])!
}

let iconset = FileManager.default.temporaryDirectory
    .appendingPathComponent("AppIcon-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }

// No 16 or 32 point versions: macOS 27 draws those on a grey plate, but scales
// the larger ones down cleanly.
for size in [128, 256, 512] {
    try drawIcon(pixels: size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
    try drawIcon(pixels: size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}

let iconutil = Process()
iconutil.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { fatalError("iconutil failed") }
print("Wrote Resources/AppIcon.icns")

import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let px = size * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let u = CGFloat(px) / 16
        func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> NSColor {
            NSColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
        }
        let back = NSBezierPath(roundedRect: NSRect(x: u, y: u, width: 14 * u, height: 14 * u),
                                xRadius: 3.2 * u, yRadius: 3.2 * u)
        NSGradient(starting: rgb(14, 30, 54), ending: rgb(36, 66, 102))!.draw(in: back, angle: 90)
        // Four tiles and a centre diamond make the X.
        for (x, y, color) in [(3.2, 9.4, rgb(255, 111, 97)), (9.4, 9.4, rgb(255, 196, 61)),
                              (3.2, 3.2, rgb(72, 202, 228)), (9.4, 3.2, rgb(126, 217, 87))] as [(CGFloat, CGFloat, NSColor)] {
            color.setFill()
            NSBezierPath(roundedRect: NSRect(x: x * u, y: y * u, width: 3.4 * u, height: 3.4 * u),
                         xRadius: u, yRadius: u).fill()
        }
        let diamond = NSBezierPath()
        diamond.move(to: NSPoint(x: 8 * u, y: 10.3 * u))
        for (x, y) in [(10.3, 8), (8, 5.7), (5.7, 8)] as [(CGFloat, CGFloat)] {
            diamond.line(to: NSPoint(x: x * u, y: y * u))
        }
        diamond.close()
        NSColor.white.setFill()
        diamond.fill()
        let suffix = scale == 2 ? "@2x" : ""
        try rep.representation(using: .png, properties: [:])!
            .write(to: out.appendingPathComponent("icon_\(size)x\(size)\(suffix).png"))
    }
}

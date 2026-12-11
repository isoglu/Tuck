// Draws Tuck's 1024 px app icon: three lines that get shorter, as if tucked away. build.sh turns it into Tuck.icns.
// Usage: swift icon.swift out.png
import AppKit

let size = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
// macOS icon grid: an 824 pt rounded square centred in 1024
let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
NSGradient(starting: NSColor(srgbRed: 0.33, green: 0.50, blue: 1.00, alpha: 1),
           ending: NSColor(srgbRed: 0.16, green: 0.22, blue: 0.70, alpha: 1))!.draw(in: tile, angle: -90)
NSColor.white.setFill()
for (i, width) in [480.0, 360, 240].enumerated() {
    NSBezierPath(roundedRect: NSRect(x: 272, y: 612 - Double(i) * 136, width: width, height: 72), xRadius: 36, yRadius: 36).fill()
}
NSGraphicsContext.current?.flushGraphics()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))

// Draws the README and release images into docs/: hero, before-after, menu, how-it-works.
// The menu bar contents are made-up examples, not anyone's real apps.
// Usage, from the repo root: swift icon.swift docs/icon.png && swift docs/visuals.swift
// With a folder it writes the frames of docs/tuck.webp there instead, 25 a second:
//   swift docs/visuals.swift <folder> && img2webp -loop 0 -lossy -q 82 -d 40 <folder>/*.png -o docs/tuck.webp
import AppKit

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
}
let white = NSColor.white, ink = rgb(0x1d1d1f), blue = rgb(0x0a84ff)

// Every image is drawn at 2x with a top-left origin.
let frames = CommandLine.arguments.dropFirst().first
func png(_ name: String, _ w: CGFloat, _ h: CGFloat, scale: CGFloat = 2, _ draw: () -> Void) {
    if frames != nil, !name.hasPrefix("/") { return }
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(w * scale), pixelsHigh: Int(h * scale), bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: w, height: h)
    let cg = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    cg.translateBy(x: 0, y: h)
    cg.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
    draw()
    NSGraphicsContext.current = nil
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: name.hasPrefix("/") ? name + ".png" : "docs/\(name).png"))
}

func font(_ size: CGFloat, _ weight: NSFont.Weight) -> NSFont { .systemFont(ofSize: size, weight: weight) }

func attributed(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor) -> NSAttributedString {
    NSAttributedString(string: s, attributes: [.font: font(size, weight), .foregroundColor: color])
}

@discardableResult
func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = white) -> CGFloat {
    let a = attributed(s, size, weight, color)
    a.draw(at: NSPoint(x: x, y: y))
    return a.size().width
}

func wrapped(_ s: String, _ r: NSRect, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = white) {
    let style = NSMutableParagraphStyle()
    style.lineSpacing = 3
    NSAttributedString(string: s, attributes: [.font: font(size, weight), .foregroundColor: color, .paragraphStyle: style])
        .draw(with: r, options: [.usesLineFragmentOrigin, .usesFontLeading])
}

func symbol(_ name: String, _ cx: CGFloat, _ cy: CGFloat, _ size: CGFloat, _ color: NSColor = white, _ weight: NSFont.Weight = .regular) {
    let config = NSImage.SymbolConfiguration(pointSize: size, weight: weight).applying(.init(paletteColors: [color]))
    let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)!.withSymbolConfiguration(config)!
    let s = img.size
    img.draw(in: NSRect(x: cx - s.width / 2, y: cy - s.height / 2, width: s.width, height: s.height),
             from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
}

func wallpaper(_ r: NSRect, _ radius: CGFloat = 18) {
    NSGradient(colors: [rgb(0x16224f), rgb(0x2b4fb8), rgb(0x5f8ff0)])!.draw(in: NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius), angle: 20)
}

// Menu bar icons, drawn right-aligned like the real bar. Returns each icon's frame.
struct Icon { var sym: String? = nil; var text: String? = nil }
@discardableResult
func bar(_ icons: [Icon], right: CGFloat, midY: CGFloat, alpha: CGFloat = 1, gap: CGFloat = 15) -> [NSRect] {
    var x = right, frames: [NSRect] = []
    for icon in icons.reversed() {
        let tw = icon.text.map { attributed($0, 13.5, .medium, white).size().width } ?? 0
        let w = (icon.sym == nil ? 0 : 18) + (icon.sym != nil && icon.text != nil ? 5 : 0) + tw
        x -= w
        if let s = icon.sym { symbol(s, x + 9, midY, 14, white.withAlphaComponent(alpha)) }
        if let t = icon.text { text(t, x + w - tw, midY - 9, 13.5, .medium, white.withAlphaComponent(alpha)) }
        frames.insert(NSRect(x: x, y: midY - 12, width: w, height: 24), at: 0)
        x -= gap
    }
    return frames
}

let tuckIcon = Icon(sym: "line.3.horizontal")
let tucked = [Icon(sym: "bubble.left"), Icon(sym: "paperplane"), Icon(sym: "music.note"), Icon(sym: "waveform"),
              Icon(sym: "cloud.sun", text: "4°"), Icon(sym: "timer"), Icon(sym: "doc.on.clipboard"), Icon(sym: "cpu"),
              Icon(sym: "calendar", text: "Now: Standup"), Icon(sym: "folder"), Icon(sym: "icloud"), Icon(sym: "lock.shield"),
              Icon(sym: "key"), Icon(sym: "clock.arrow.circlepath"), Icon(sym: "moon")]
let kept = [Icon(sym: "wifi"), Icon(sym: "battery.75percent"), Icon(sym: "magnifyingglass"), Icon(sym: "switch.2"),
            Icon(text: "Fri 11 Dec  9:41")]

// The same made-up apps as menu lines: name, symbol, tile colour.
let apps: [(String, String, UInt32)] = [
    ("Chat", "bubble.left.fill", 0x34c759), ("Send", "paperplane.fill", 0x0a84ff), ("Music", "music.note", 0xff2d55),
    ("Dictation", "waveform", 0xff9f0a), ("Weather – 4° Cloudy", "cloud.sun.fill", 0x40c8e0), ("Timer", "timer", 0xff9f0a),
    ("Clipboard", "doc.on.clipboard.fill", 0xbf5af2), ("System Monitor", "cpu", 0x8e8e93),
    ("Calendar – Now: Standup", "calendar", 0xff3b30), ("Files", "folder.fill", 0x0a84ff),
    ("Cloud Sync – Up to date", "icloud.fill", 0x5ac8fa), ("VPN", "lock.shield.fill", 0x30d158), ("Passwords", "key.fill", 0x8e8e93),
    ("Backup", "clock.arrow.circlepath", 0x5e5ce6), ("Focus", "moon.fill", 0x5e5ce6)]

func appTile(_ sym: String, _ color: UInt32, _ r: NSRect) {
    let path = NSBezierPath(roundedRect: r, xRadius: r.width * 0.24, yRadius: r.width * 0.24)
    NSGradient(starting: rgb(color).blended(withFraction: 0.3, of: white)!, ending: rgb(color))!.draw(in: path, angle: 90)
    symbol(sym, r.midX, r.midY, r.width * 0.5, white, .semibold)
}

enum Row { case item(String, tile: (String, UInt32)? = nil, check: Bool = false, arrow: Bool = false, selected: Bool = false), sep }

// A macOS-style menu. Returns the y of each row's top.
@discardableResult
func menu(_ rows: [Row], x: CGFloat, y: CGFloat, width: CGFloat) -> [CGFloat] {
    let h = rows.reduce(CGFloat(12)) { total, row in if case .sep = row { total + 11 } else { total + 26 } }
    let panel = NSBezierPath(roundedRect: NSRect(x: x, y: y, width: width, height: h), xRadius: 12, yRadius: 12)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = .black.withAlphaComponent(0.45)
    shadow.shadowBlurRadius = 30
    shadow.shadowOffset = NSSize(width: 0, height: -10)
    shadow.set()
    rgb(0xf6f6f8, 0.97).setFill()
    panel.fill()
    NSGraphicsContext.restoreGraphicsState()
    rgb(0x000000, 0.12).setStroke()
    panel.lineWidth = 0.5
    panel.stroke()
    var top = y + 6, tops: [CGFloat] = []
    for row in rows {
        tops.append(top)
        switch row {
        case .sep:
            rgb(0x000000, 0.1).setFill()
            NSRect(x: x + 14, y: top + 5, width: width - 28, height: 1).fill()
            top += 11
        case let .item(title, tile, check, arrow, selected):
            if selected {
                blue.setFill()
                NSBezierPath(roundedRect: NSRect(x: x + 5, y: top, width: width - 10, height: 26), xRadius: 6, yRadius: 6).fill()
            }
            let color = selected ? white : ink
            if check { symbol("checkmark", x + 19, top + 13, 11, color, .bold) }
            var tx = x + 30
            if let (sym, c) = tile { appTile(sym, c, NSRect(x: tx, y: top + 5, width: 16, height: 16)); tx += 24 }
            text(title, tx, top + 4, 13.5, .regular, color)
            if arrow { symbol("chevron.right", x + width - 20, top + 13, 10, selected ? white : rgb(0x6e6e73), .semibold) }
            top += 26
        }
    }
    return tops
}

// 1. Hero, also the repo's social preview: logo, name, one line on what it does, and a folded menu bar on top.
png("hero", 1280, 640) {
    wallpaper(NSRect(x: 0, y: 0, width: 1280, height: 640), 0)
    rgb(0xffffff, 0.08).setFill()
    NSRect(x: 0, y: 0, width: 1280, height: 34).fill()
    let frames = bar([tuckIcon] + kept, right: 1256, midY: 17)
    rgb(0xffffff, 0.22).setFill()
    NSBezierPath(roundedRect: frames[0].insetBy(dx: -7, dy: 1), xRadius: 6, yRadius: 6).fill()
    NSImage(contentsOfFile: "docs/icon.png")!.draw(in: NSRect(x: 110, y: 170, width: 320, height: 320), from: .zero,
                                                   operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    text("Tuck", 470, 186, 132, .bold)
    text("One icon for a crowded Mac menu bar.", 476, 352, 38, .medium)
    text("Free and open source  ·  macOS 13 or later", 478, 412, 24, .regular, white.withAlphaComponent(0.65))
}

// 2. Before and after: the same bar, crowded and tucked.
png("before-after", 1200, 236) {
    for (i, (label, icons)) in [("Before", tucked + kept), ("With Tuck", [tuckIcon] + kept)].enumerated() {
        let card = NSRect(x: 0, y: CGFloat(i) * 136, width: 1200, height: 100)
        wallpaper(card, 16)
        rgb(0xffffff, 0.08).setFill()
        NSBezierPath(roundedRect: NSRect(x: card.minX, y: card.minY, width: card.width, height: 34), xRadius: 16, yRadius: 16).fill()
        bar(icons, right: 1176, midY: card.minY + 17)
        text(label, 24, card.minY + 56, 20, .semibold)
        let count = i == 0 ? "20 icons fighting for space" : "1 icon, plus the few you choose to keep"
        text(count, 24 + attributed(label, 20, .semibold, white).size().width + 12, card.minY + 59, 16, .regular, white.withAlphaComponent(0.7))
    }
}

// 3. The menu: every tucked icon on its own line, and the Choose Icons submenu.
png("menu", 1100, 700) {
    wallpaper(NSRect(x: 0, y: 0, width: 1100, height: 700))
    rgb(0xffffff, 0.08).setFill()
    NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: 1100, height: 34), xRadius: 18, yRadius: 18).fill()
    let frames = bar([tuckIcon] + kept, right: 1076, midY: 17)
    rgb(0xffffff, 0.22).setFill()
    NSBezierPath(roundedRect: frames[0].insetBy(dx: -7, dy: 1), xRadius: 6, yRadius: 6).fill()
    let rows: [Row] = apps.map { .item($0.0, tile: ($0.1, $0.2)) } + [
        .sep, .item("Choose Icons to Tuck", arrow: true, selected: true), .item("Show All Icons (⌘-drag to arrange)"),
        .sep, .item("Open at Login", check: true), .item("Check for Updates…"), .item("Quit Tuck")]
    let width: CGFloat = 300, mx = min(frames[0].minX - 6, 1100 - width - 14)
    menu(rows, x: mx, y: 40, width: width)
    let sub: [Row] = apps.map { .item($0.0, tile: ($0.1, $0.2), check: true) } +
        [("Wi-Fi", "wifi", 0x0a84ff), ("Battery", "battery.75percent", 0x30d158), ("Spotlight", "magnifyingglass", 0x8e8e93)]
            .map { .item($0.0, tile: ($0.1, $0.2)) }
    menu(sub, x: mx - 262, y: 700 - 18 - (12 + 26 * CGFloat(sub.count)), width: 270)
    let notes = [("Click ≡", "Every tucked icon, one per line."), ("Pick a line", "It opens as if you clicked it in the bar."),
                 ("Choose Icons to Tuck", "Ticked icons hide. Untick one to keep it in the bar.")]
    for (i, (title, body)) in notes.enumerated() {
        let y = 90 + CGFloat(i) * 120
        text(title, 40, y, 24, .semibold)
        wrapped(body, NSRect(x: 40, y: y + 36, width: 380, height: 70), 17, .regular, white.withAlphaComponent(0.78))
    }
}

// 4. How it works: the wide divider pushes tucked icons off screen; three steps below.
png("how-it-works", 1200, 410) {
    let top = NSRect(x: 0, y: 0, width: 1200, height: 170)
    wallpaper(top)
    let edge: CGFloat = 400
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: top, xRadius: 18, yRadius: 18).addClip()
    rgb(0x000000, 0.38).setFill()
    NSRect(x: 0, y: 0, width: edge, height: top.height).fill()
    rgb(0xffffff, 0.08).setFill()
    NSRect(x: edge, y: 0, width: 1200 - edge, height: 34).fill()
    NSGraphicsContext.restoreGraphicsState()
    let right = bar([tuckIcon] + kept, right: 1176, midY: 17)
    let left = bar(Array(tucked.suffix(5)), right: 210, midY: 17, alpha: 0.45)
    let divider = NSRect(x: left.last!.maxX + 14, y: 6, width: right[0].minX - left.last!.maxX - 28, height: 22)
    let outline = NSBezierPath(roundedRect: divider, xRadius: 11, yRadius: 11)
    outline.lineWidth = 1.5
    outline.setLineDash([6, 5], count: 2, phase: 0)
    white.withAlphaComponent(0.85).setStroke()
    outline.stroke()
    symbol("chevron.compact.left", divider.maxX - 14, divider.midY, 13, white.withAlphaComponent(0.85))
    let edgeLine = NSBezierPath()
    edgeLine.move(to: NSPoint(x: edge, y: 0))
    edgeLine.line(to: NSPoint(x: edge, y: top.height))
    edgeLine.lineWidth = 2
    edgeLine.setLineDash([4, 4], count: 2, phase: 0)
    white.withAlphaComponent(0.6).setStroke()
    edgeLine.stroke()
    text("Screen edge", edge + 10, top.height - 26, 13, .semibold, white.withAlphaComponent(0.75))
    text("Off screen", 22, top.height - 26, 13, .semibold, white.withAlphaComponent(0.6))
    // brackets under each part, with what it is
    let parts: [(CGFloat, CGFloat, String, String)] = [
        (left.first!.minX, left.last!.maxX, "Tucked icons", "pushed off screen"),
        (divider.minX, divider.maxX, "Tuck's divider: 10,000 points wide", "too wide to fit, so macOS hides it and everything to its left"),
        (right.first!.minX, right.last!.maxX, "Always visible", "Tuck's ≡ and the icons you keep")]
    for (x0, x1, title, body) in parts {
        let line = NSBezierPath()
        line.move(to: NSPoint(x: x0, y: 42)); line.line(to: NSPoint(x: x0, y: 48)); line.line(to: NSPoint(x: x1, y: 48)); line.line(to: NSPoint(x: x1, y: 42))
        line.lineWidth = 1.5
        white.withAlphaComponent(0.8).setStroke()
        line.stroke()
        let tx = x0 < edge && x1 > edge ? edge + 14 : x0  // keep the divider's label clear of the screen-edge line
        wrapped(title, NSRect(x: tx, y: 60, width: max(x1 - tx, 170), height: 24), 16, .semibold)
        wrapped(body, NSRect(x: tx, y: 84, width: max(x1 - tx, 170), height: 60), 14, .regular, white.withAlphaComponent(0.75))
    }
    let steps = [("Click ≡", "cursorarrow.click", "Tuck reads every menu bar icon through the Accessibility API and lists the tucked ones, one per line."),
                 ("Pick a line", "hand.point.up.left", "The bar unfolds and Tuck clicks that icon for you, so its menu opens right where it always does."),
                 ("Close it", "arrow.down.right.and.arrow.up.left", "The bar folds again. Tuck runs no timers, so it uses no CPU until your next click.")]
    for (i, (title, sym, body)) in steps.enumerated() {
        let card = NSRect(x: CGFloat(i) * 408, y: 200, width: 384, height: 210)
        rgb(0x111a3a).setFill()
        NSBezierPath(roundedRect: card, xRadius: 16, yRadius: 16).fill()
        blue.setFill()
        NSBezierPath(ovalIn: NSRect(x: card.minX + 24, y: card.minY + 24, width: 34, height: 34)).fill()
        text("\(i + 1)", card.minX + 41 - attributed("\(i + 1)", 18, .bold, white).size().width / 2, card.minY + 30, 18, .bold)
        symbol(sym, card.maxX - 42, card.minY + 41, 22, white.withAlphaComponent(0.7))
        text(title, card.minX + 24, card.minY + 76, 24, .semibold)
        wrapped(body, NSRect(x: card.minX + 24, y: card.minY + 116, width: card.width - 48, height: 100), 16, .regular, white.withAlphaComponent(0.78))
    }
}

// 5. The film: the bar folds, a click lists the tucked icons, and the picked one opens where it always does.
func film(_ t: CGFloat) {
    func grow(_ from: CGFloat, _ length: CGFloat) -> CGFloat { let x = max(0, min(1, (t - from) / length)); return x * x * (3 - 2 * x) }
    func faded(_ alpha: CGFloat, _ draw: () -> Void) {
        guard alpha > 0 else { return }
        let cg = NSGraphicsContext.current!.cgContext
        cg.saveGState(); cg.setAlpha(alpha); cg.beginTransparencyLayer(auxiliaryInfo: nil); draw(); cg.endTransparencyLayer(); cg.restoreGState()
    }
    let page = NSRect(x: 0, y: 0, width: 1200, height: 620)
    wallpaper(page)
    NSGraphicsContext.saveGraphicsState()
    NSBezierPath(roundedRect: page, xRadius: 18, yRadius: 18).addClip()
    rgb(0xffffff, 0.08).setFill()
    NSRect(x: 0, y: 0, width: 1200, height: 34).fill()

    // the bar: 1 is folded, 0 is unfolded
    let fold = grow(1.6, 0.7) - grow(6.5, 0.45) + grow(9.0, 0.6) - grow(10.6, 0.6)
    let right = bar(kept, right: 1176, midY: 17), button = NSRect(x: right[0].minX - 33, y: 5, width: 18, height: 24)
    let pressed = grow(3.7, 0.1) - grow(6.4, 0.1)
    rgb(0xffffff, 0.22 * pressed).setFill()
    NSBezierPath(roundedRect: button.insetBy(dx: -7, dy: 1), xRadius: 6, yRadius: 6).fill()
    symbol(tuckIcon.sym!, button.midX, 17, 14)
    let open = bar(tucked, right: button.minX - 15 - fold * 1250, midY: 17)
    let calendar = open[8]

    // the list under ≡
    faded(grow(3.75, 0.15) - grow(6.35, 0.15)) {
        let rows: [Row] = apps.enumerated().map { i, a in .item(a.0, tile: (a.1, a.2), selected: i == 8 && t > 5.35) } + [
            .sep, .item("Choose Icons to Tuck", arrow: true), .item("Show All Icons (⌘-drag to arrange)"), .sep, .item("Open at Login", check: true), .item("Check for Updates…"), .item("Quit Tuck")]
        menu(rows, x: 1200 - 300 - 14, y: 40, width: 300)
    }
    // the calendar's own menu, where it always opens
    faded(grow(6.95, 0.15) - grow(8.8, 0.15)) {
        rgb(0xffffff, 0.22).setFill()
        NSBezierPath(roundedRect: calendar.insetBy(dx: -7, dy: 1), xRadius: 6, yRadius: 6).fill()
        bar([tucked[8]], right: calendar.maxX, midY: 17)
        menu([.item("Now: Standup, until 9:45", tile: ("calendar", 0xff3b30)), .sep, .item("10:30  Plan the week"), .item("13:00  Lunch"), .item("15:00  Call with the printer"), .sep, .item("Open Calendar")], x: calendar.minX - 10, y: 40, width: 260)
    }
    // what is going on
    let notes: [(CGFloat, CGFloat, String, String)] = [
        (0, 1.6, "20 icons", "fighting for space in the menu bar."), (2.0, 3.6, "One icon", "plus the few you choose to keep."),
        (3.8, 6.4, "Click ≡", "Every tucked icon, one per line."), (6.6, 8.9, "Pick a line", "It opens as if you clicked it in the bar."), (9.2, 10.6, "Tucked away", "until the next click.")]
    for (from, to, title, body) in notes {
        faded((from == 0 ? 1 : grow(from, 0.25)) - grow(to, 0.25)) {
            text(title, 64, 236, 76, .bold)
            text(body, 68, 332, 26, .medium, white.withAlphaComponent(0.82))
        }
    }
    faded(grow(10.75, 0.25)) { text(notes[0].2, 64, 236, 76, .bold); text(notes[0].3, 68, 332, 26, .medium, white.withAlphaComponent(0.82)) }
    // the pointer: to ≡, to the calendar line, away
    let a = NSPoint(x: 760, y: 470), b = NSPoint(x: button.midX - 2, y: 16), c = NSPoint(x: 1010, y: 40 + 6 + 26 * 8 + 12)
    let go = grow(2.7, 0.8), down = grow(4.4, 0.8), back = grow(8.6, 1)
    func path(_ k: KeyPath<NSPoint, CGFloat>) -> CGFloat { a[keyPath: k] + (b[keyPath: k] - a[keyPath: k]) * go + (c[keyPath: k] - b[keyPath: k]) * down + (a[keyPath: k] - c[keyPath: k]) * back }
    let press = 1.6 - 0.24 * (grow(3.6, 0.08) - grow(3.75, 0.1) + grow(6.2, 0.08) - grow(6.35, 0.1))
    faded(grow(2.4, 0.3) - grow(9.3, 0.3)) {
        let outline: [(CGFloat, CGFloat)] = [(0, 0), (0, 17), (4, 13.2), (6.9, 19.6), (9.5, 18.5), (6.7, 12.2), (12, 12.2)], p = NSBezierPath()
        for (i, o) in outline.enumerated() { let q = NSPoint(x: path(\.x) + o.0 * press, y: path(\.y) + o.1 * press); i == 0 ? p.move(to: q) : p.line(to: q) }
        p.close(); p.lineJoinStyle = .round; p.lineWidth = 3
        white.setStroke(); p.stroke(); NSColor.black.setFill(); p.fill()
    }
    NSGraphicsContext.restoreGraphicsState()
}
if let frames {
    for i in 0..<285 { png("\(frames)/\(String(format: "%03d", i))", 1200, 620, scale: 1.4) { film(CGFloat(i) / 25) } }
    print("wrote the frames of tuck.webp")
} else { print("wrote docs/hero.png, before-after.png, menu.png, how-it-works.png") }

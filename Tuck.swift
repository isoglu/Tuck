// Tuck: folds the menu bar into one icon. Every icon left of Tuck's divider (‹) is pushed off screen;
// clicking the Tuck icon lists them one per line, and picking a line opens that icon as if clicked.
// "Choose Icons" moves an icon across the divider for you (the same ⌘-drag a person would do), and
// macOS remembers where every icon sits, so Tuck keeps no settings of its own.
// Nothing runs while the menu is closed: no timers, no polling. Needs Accessibility (to read, click and move icons).
// Build: ./build.sh   Self-check: Tuck --selftest
import AppKit
import ServiceManagement
import Sparkle

// Text of one line: the app's name plus what the icon says about itself, without repeating the name.
func label(app: String, description: String?, title: String?) -> String {
    let name = app.replacingOccurrences(of: "MenuBarExtra", with: "")
    let detail = [description, title]
        .compactMap { $0?.split(separator: "\n").first?.trimmingCharacters(in: .whitespaces) }
        .first { !$0.isEmpty && ($0.contains(" ") || !$0.contains(".")) } ?? ""  // skip ids like apple.passwords
    return detail.isEmpty ? name : detail.contains(name) ? detail : "\(name) – \(detail)"
}

func attr(_ el: AXUIElement, _ key: String) -> CFTypeRef? {
    var v: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, key as CFString, &v) == .success ? v : nil
}

func frame(_ el: AXUIElement) -> CGRect? {
    // Check the CF type IDs first: the casts themselves are unchecked reinterpretations,
    // so a misbehaving app returning the wrong type must not take Tuck down with it.
    guard let p = attr(el, kAXPositionAttribute), let s = attr(el, kAXSizeAttribute),
          CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
    var origin = CGPoint.zero, size = CGSize.zero
    AXValueGetValue(p as! AXValue, .cgPoint, &origin)
    AXValueGetValue(s as! AXValue, .cgSize, &size)
    return CGRect(origin: origin, size: size)
}

func onScreenWindows(_ pid: pid_t) -> Set<Int> {
    let all = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []
    return Set(all.filter { $0[kCGWindowOwnerPID as String] as? pid_t == pid }.compactMap { $0[kCGWindowNumber as String] as? Int })
}

func mouse(_ type: CGEventType, _ at: CGPoint, _ flags: CGEventFlags = []) {
    let e = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: at, mouseButton: .left)
    e?.flags = flags
    e?.post(tap: .cghidEventTap)
}

// The clock and Control Center are pinned by macOS and cannot be moved.
let pinned: Set<String> = ["com.apple.menuextra.clock", "com.apple.menuextra.controlcenter"]

struct Extra { let line: String; let icon: NSImage?; let pid: pid_t; let el: AXUIElement; let x: CGFloat; let tucked: Bool }

final class Tuck: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var icon: NSStatusItem!, divider: NSStatusItem!
    var watch: Timer?
    let updater = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)

    func applicationDidFinishLaunching(_ n: Notification) {
        // first launch only: Tuck rightmost, divider just left of it; ⌘-dragging rewrites these keys
        for (name, pos) in [("TuckIcon", 0), ("TuckDivider", 1)] {
            let key = "NSStatusItem Preferred Position \(name)"
            if UserDefaults.standard.object(forKey: key) == nil { UserDefaults.standard.set(pos, forKey: key) }
        }
        icon = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        icon.autosaveName = "TuckIcon"
        icon.button?.image = NSImage(systemSymbolName: "line.3.horizontal", accessibilityDescription: "Tuck")
        icon.menu = NSMenu()
        icon.menu?.delegate = self
        divider = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        divider.autosaveName = "TuckDivider"
        fold(true)
        AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
    }

    // A 10,000 pt divider does not fit, so macOS hides it and every icon left of it.
    func fold(_ on: Bool) {
        divider.length = on ? 10_000 : NSStatusItem.variableLength
        divider.button?.image = on ? nil : NSImage(systemSymbolName: "chevron.compact.left", accessibilityDescription: "Tuck divider")
    }

    // Every movable icon in the bar, left to right; tucked ones sit left of the divider.
    // shortcut: positions are read on the main display's menu bar only; other displays would need their own frames
    func extras() -> [Extra] {
        guard let edge = divider.button?.window?.frame.minX else { return [] }
        var out: [Extra] = []
        for app in NSWorkspace.shared.runningApplications where app.processIdentifier != getpid() {
            let ax = AXUIElementCreateApplication(app.processIdentifier)
            AXUIElementSetMessagingTimeout(ax, 0.1)  // a hung app must not freeze the menu
            guard let barRef = attr(ax, "AXExtrasMenuBar"), CFGetTypeID(barRef) == AXUIElementGetTypeID(),
                  let kids = attr(barRef as! AXUIElement, kAXChildrenAttribute) as? [AXUIElement] else { continue }
            var img: NSImage?  // the app's icon, copied once and shared by all of its extras
            for el in kids where !pinned.contains(attr(el, "AXIdentifier") as? String ?? "") {
                guard let f = frame(el), f.width > 0 else { continue }
                if img == nil, let src = app.icon {
                    img = src.copy() as? NSImage
                    img?.size = NSSize(width: 16, height: 16)
                }
                out.append(Extra(line: label(app: app.localizedName ?? "?", description: attr(el, kAXDescriptionAttribute) as? String,
                                             title: attr(el, kAXTitleAttribute) as? String),
                                 icon: img, pid: app.processIdentifier, el: el, x: f.minX, tucked: f.maxX <= edge))
            }
        }
        return out.sorted { $0.x < $1.x }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        watch?.invalidate()
        fold(true)
        menu.removeAllItems()
        func add(_ title: String, _ action: Selector?, to m: NSMenu = menu, _ x: Extra? = nil) -> NSMenuItem {
            let item = m.addItem(withTitle: title, action: action, keyEquivalent: "")
            item.target = self
            item.image = x?.icon
            item.representedObject = x
            return item
        }
        if !AXIsProcessTrusted() {
            _ = add("Allow Tuck in Accessibility…", #selector(openSettings))
        } else {
            let all = extras()
            for x in all where x.tucked { _ = add(x.line, #selector(pick(_:)), x) }
            if !all.contains(where: \.tucked) { _ = add("No tucked icons", nil) }
            menu.addItem(.separator())
            let choose = NSMenu()
            for x in all { add(x.line, #selector(move(_:)), to: choose, x).state = x.tucked ? .on : .off }
            add("Choose Icons to Tuck", nil).submenu = choose
        }
        _ = add("Show All Icons (⌘-drag to arrange)", #selector(showAll))
        menu.addItem(.separator())
        add("Open at Login", #selector(toggleLogin)).state = SMAppService.mainApp.status == .enabled ? .on : .off
        add("Check for Updates…", #selector(SPUStandardUpdaterController.checkForUpdates(_:))).target = updater
        _ = add("Quit Tuck", #selector(quit))
    }

    // Unfold, then act on the icon where it now is. The frame is polled until two reads agree, so a slow
    // bar layout can't make us click a stale spot — the old fixed 0.3 s sleep could. Worst case still 0.3 s.
    func unfolded(_ x: Extra, _ then: @escaping (CGRect) -> Void) {
        fold(false)
        var last: CGRect?
        var polls = 1
        func poll() {
            guard let f = frame(x.el) else { return fold(true) }  // the icon's app quit, or it hung
            if let last, last == f { return then(f) }             // frame settled: safe to click
            last = f
            guard polls < 4 else { return then(f) }               // still moving after 0.3 s: use the latest frame
            polls += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: poll)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: poll)
    }

    @objc func pick(_ sender: NSMenuItem) {
        guard let x = sender.representedObject as? Extra else { return }
        unfolded(x) { [self] f in
            let before = onScreenWindows(x.pid)
            mouse(.leftMouseDown, CGPoint(x: f.midX, y: f.midY))
            mouse(.leftMouseUp, CGPoint(x: f.midX, y: f.midY))
            // fold again once the menu or panel the click opened is closed (or ~1 s after the click if it opened none)
            // shortcut: an icon that opens a normal app window keeps the bar unfolded until that window closes or Tuck is clicked
            watch?.invalidate()  // defensive: never let two watchers fold the bar for different icons
            var ticks = 0
            watch = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [self] t in
                ticks += 1
                if ticks > 3 && onScreenWindows(x.pid).isSubset(of: before) { t.invalidate(); fold(true) }
            }
        }
    }

    // ⌘-drag the icon across the divider: onto the divider's left edge to tuck it, just past Tuck's icon to show it.
    @objc func move(_ sender: NSMenuItem) {
        guard let x = sender.representedObject as? Extra else { return }
        unfolded(x) { [self] f in
            guard let edge = divider.button?.window?.frame, let mine = icon.button?.window?.frame else { return fold(true) }
            let from = CGPoint(x: f.midX, y: f.midY), to = CGPoint(x: x.tucked ? mine.maxX + 6 : edge.minX + 4, y: f.midY)
            DispatchQueue.global().async {
                mouse(.leftMouseDown, from, .maskCommand)
                usleep(150_000)
                for i in 1...16 {
                    mouse(.leftMouseDragged, CGPoint(x: from.x + (to.x - from.x) * CGFloat(i) / 16, y: from.y), .maskCommand)
                    usleep(20_000)
                }
                usleep(200_000)
                mouse(.leftMouseUp, to, .maskCommand)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.fold(true) }
            }
        }
    }

    @objc func toggleLogin() {
        let login = SMAppService.mainApp
        do { try login.status == .enabled ? login.unregister() : login.register() } catch { NSAlert(error: error).runModal() }
    }

    @objc func showAll() { fold(false) }
    @objc func quit() { NSApp.terminate(nil) }
    @objc func openSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
}

if CommandLine.arguments.contains("--selftest") {
    precondition(label(app: "Google Drive", description: "Google Drive", title: "") == "Google Drive")
    precondition(label(app: "Microsoft Outlook", description: nil, title: "Now: Standup ") == "Microsoft Outlook – Now: Standup")
    precondition(label(app: "OneDrive", description: nil, title: "OneDrive – Personal\nUp to date") == "OneDrive – Personal")
    precondition(label(app: "PasswordsMenuBarExtra", description: nil, title: "apple.passwords") == "Passwords")
    precondition(label(app: "Cloudflare WARP", description: nil, title: "") == "Cloudflare WARP")
    precondition(label(app: "Feeds", description: nil, title: nil) == "Feeds")
    precondition(label(app: "Feeds", description: "com.apple.feedprovider", title: nil) == "Feeds")  // id-only detail skipped
    precondition(label(app: "Feeds", description: "com.apple.feedprovider", title: "Now Reading") == "Feeds – Now Reading")
    print("selftest ok")
    exit(0)
}
let tuck = Tuck()
NSApplication.shared.delegate = tuck
NSApplication.shared.run()

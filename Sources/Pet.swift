import AppKit

final class Pet: NSView {
    let prefs: UserDefaults
    private(set) var holiday: Holiday
    private let sheets: [Holiday: NSBitmapImageRep]
    private var motion = Motion()
    private var timer: Timer?
    private var pressed: NSPoint?
    private var initial = NSPoint.zero
    private var dragged = false
    var pose = Pose() { didSet { if oldValue != pose { needsDisplay = true } } }
    let center = CGPoint(x: 232, y: 108)
    var petBox: CGRect { CGRect(x: center.x-75, y: center.y-96+pose.lift, width: 150, height: 192) }
    private var clock: TimeInterval { ProcessInfo.processInfo.systemUptime }

    init(folder: URL, prefs: UserDefaults = .standard) {
        self.prefs = prefs
        holiday = Holiday.preferred(prefs, month: Calendar.current.component(.month, from: Date()))
        sheets = Dictionary(uniqueKeysWithValues: Holiday.allCases.map { kind in
            let path = folder.appendingPathComponent(kind.rawValue+".png")
            guard let data = try? Data(contentsOf: path), let rep = NSBitmapImageRep(data: data), rep.pixelsWide == 1200,
                  rep.pixelsHigh == 384 else { fatalError("Invalid costume: " + kind.rawValue) }
            return (kind,rep)
        })
        super.init(frame: NSRect(x: 0, y: 0, width: 464, height: 308))
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel("咩薪薪，右键更换节日装扮")
    }
    required init?(coder: NSCoder) { fatalError() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext, let image = sheets[holiday]?.cgImage else { return }
        ctx.clear(bounds)
        ctx.interpolationQuality = .high
        let frame = CGRect(x: pose.index*300, y: 0, width: 300, height: 384)
        if let sprite = image.cropping(to: frame) {
            ctx.saveGState()
            ctx.setShadow(offset: .init(width: 0, height: -2), blur: 5,
                          color: NSColor.black.withAlphaComponent(0.16).cgColor)
            ctx.draw(sprite, in: petBox)
            ctx.restoreGState()
        }
        if let age = pose.effect {
            ctx.saveGState()
            ctx.translateBy(x: center.x, y: 0)
            Confetti.draw(holiday: holiday, age: age, ctx: ctx)
            ctx.restoreGState()
        }
    }

    func insidePet(_ p: CGPoint) -> Bool {
        let r = petBox
        guard r.contains(p), let rep = sheets[holiday] else { return false }
        let x = pose.index * 300 + Int((p.x - r.minX) * 2)
        let y = 383 - Int((p.y - r.minY) * 2)
        return (rep.colorAt(x: x,y: y)?.alphaComponent ?? 0) > 0.15
    }

    func run() {
        let timer = Timer(timeInterval: 1/30, repeats: true) { [weak self] _ in self?.tick() }
        timer.tolerance = 0.004
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
        tick()
    }

    private func tick() {
        guard let window, pressed == nil else { return }
        let p = window.mouseLocationOutsideOfEventStream
        let pass = !insidePet(p)
        if window.ignoresMouseEvents != pass { window.ignoresMouseEvents = pass }
        let t = clock
        let reduce = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        motion.tick(at: t, distance: hypot(p.x-center.x,p.y-center.y), reduce: reduce)
        pose = motion.pose(at: t, reduce: reduce)
    }

    func makeMenu() -> NSMenu {
        let menu = NSMenu(title: "咩薪薪")
        for kind in Holiday.allCases {
            let item = menu.addItem(withTitle: kind.title, action: #selector(change(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = kind.rawValue
            item.state = holiday == kind ? .on : .off
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: holiday.special, action: #selector(celebrate), keyEquivalent: "").target = self
        menu.addItem(withTitle: "回到屏幕右下角", action: #selector(resetPosition), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "退出咩薪薪", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
        return menu
    }
    @objc private func change(_ item: NSMenuItem) {
        guard let raw = item.representedObject as? String, let kind = Holiday(rawValue: raw) else { return }
        holiday = kind
        prefs.set(raw, forKey: "holiday")
        motion = Motion()
        pose = Pose()
        needsDisplay = true
        motion.begin(.greet, at: clock)
    }
    @objc private func celebrate() { motion.begin(.shower, at: clock) }
    @objc private func resetPosition() { prefs.removeObject(forKey: "center"); restore() }

    func restore() {
        guard let screen = NSScreen.main else { return }
        let f = screen.visibleFrame
        let fallback = NSPoint(x: f.maxX-228, y: f.minY+119)
        var p = prefs.string(forKey: "center").map(NSPointFromString) ?? fallback
        if !NSScreen.screens.contains(where: { $0.frame.contains(p) }) { p = fallback }
        position(p)
    }
    private func position(_ p: NSPoint) {
        guard let s = NSScreen.screens.first(where: { $0.frame.contains(p) }) ?? window?.screen ?? NSScreen.main else { return }
        let pt = Placement.clamp(p, to: s.visibleFrame)
        window?.setFrameOrigin(.init(x: pt.x-center.x,y: pt.y-center.y))
    }
    override func rightMouseDown(with event: NSEvent) {
        NSMenu.popUpContextMenu(makeMenu(), with: event, for: self)
    }
    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { rightMouseDown(with:event); return }
        pressed = NSEvent.mouseLocation
        initial = window?.convertPoint(toScreen: center) ?? .zero
        dragged = false
    }
    override func mouseDragged(with event: NSEvent) {
        guard let pressed else { return }
        let p = NSEvent.mouseLocation
        let dx = p.x-pressed.x, dy = p.y-pressed.y
        guard dragged || hypot(dx,dy) > 3 else { return }
        dragged = true
        pose = Pose(index: 3)
        position(.init(x: initial.x+dx,y: initial.y+dy))
    }
    override func mouseUp(with event: NSEvent) {
        guard pressed != nil else { return }
        pressed = nil
        if dragged {
            if let p = window?.convertPoint(toScreen: center) { prefs.set(NSStringFromPoint(p),forKey:"center") }
            motion = Motion()
        } else { celebrate() }
    }
}

func makePanel(_ pet: Pet) -> NSPanel {
    let panel = NSPanel(contentRect: pet.bounds, styleMask: [.borderless,.nonactivatingPanel],
                        backing: .buffered, defer: false)
    panel.title = "咩薪薪"
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.hidesOnDeactivate = false
    panel.isReleasedWhenClosed = false
    panel.level = .floating
    panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
    panel.contentView = pet
    pet.restore()
    return panel
}

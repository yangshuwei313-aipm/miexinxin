import AppKit

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let pet = Pet(folder: Bundle.main.resourceURL!)
    private var panel: NSPanel!
    private var status: NSStatusItem!
    func applicationDidFinishLaunching(_ notification: Notification) {
        panel = makePanel(pet)
        panel.orderFrontRegardless()
        pet.run()
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.title = "🐑"
        status.button?.toolTip = "咩薪薪 · 节日装扮"
        status.menu = NSMenu()
        status.menu?.delegate = self
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let fresh = pet.makeMenu()
        for item in fresh.items { fresh.removeItem(item); menu.addItem(item) }
    }
    func applicationDidChangeScreenParameters(_ notification: Notification) { pet.restore() }
}
let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

import AppKit

@main struct Interface {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let suite = "MieUI." + UUID().uuidString
        let d = UserDefaults(suiteName:suite)!
        defer { d.removePersistentDomain(forName:suite) }
        let folder = URL(fileURLWithPath:CommandLine.arguments[1])
        let pet = Pet(folder:folder,prefs:d)
        let panel = makePanel(pet)
        panel.orderFrontRegardless()
        precondition(panel.isVisible && !panel.isOpaque)
        for (i,h) in Holiday.allCases.enumerated() {
            let menu = pet.makeMenu()
            precondition(menu.items[i].title == h.title)
            menu.performActionForItem(at:i)
            precondition(pet.holiday == h && pet.makeMenu().items[i].state == .on)
            let reopened = Pet(folder:folder,prefs:d)
            precondition(reopened.holiday == h && reopened.makeMenu().items[3].title == h.special)
            precondition(pet.insidePet(pet.center) && !pet.insidePet(.zero))
            var m = Motion()
            m.begin(.shower,at:0)
            for (id,t) in [0.0,0.80,1.06,1.36].enumerated() {
                pet.pose = m.pose(at:t,reduce:false)
                pet.display()
                let bitmap = pet.bitmapImageRepForCachingDisplay(in:pet.bounds)!
                pet.cacheDisplay(in:pet.bounds,to:bitmap)
                let data = bitmap.representation(using:.png,properties:[:])!
                try! data.write(to: URL(fileURLWithPath:"build/\(h.rawValue)-\(id).png"))
            }
        }
        panel.orderOut(nil)
        print("PASS • window, actions, right-click menu, both costumes, pointer hit-test, persistence")
    }
}

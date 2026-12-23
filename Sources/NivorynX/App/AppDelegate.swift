import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let library = AppLibrary()
    private lazy var drawer = DrawerController(library: library)
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "square.grid.3x3.fill",
                                     accessibilityDescription: "NivorynX")
        let menu = NSMenu()
        for (title, action, key) in [
            ("Open NivorynX", #selector(openDrawer), "o"),
            ("Refresh applications", #selector(refresh), "r"),
        ] {
            let entry = NSMenuItem(title: title, action: action, keyEquivalent: key)
            entry.target = self
            menu.addItem(entry)
        }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit NivorynX",
                                action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
        library.refresh()
    }

    @objc private func openDrawer() { drawer.show() }
    @objc private func refresh() { library.refresh() }
}

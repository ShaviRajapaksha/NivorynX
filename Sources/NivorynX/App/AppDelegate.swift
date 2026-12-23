import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let library = AppLibrary()
    private lazy var drawer = DrawerController(library: library) { [weak self] in self?.openSettings() }
    private var activator: Activator?
    private var observer: AnyCancellable?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = Self.menuIcon()
        let menu = NSMenu()
        for (title, action, key) in [
            ("Open NivorynX", #selector(openDrawer), "o"),
            ("Settings…", #selector(openSettings), ","),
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
        observer = library.store.$value.sink { [weak self] prefs in
            self?.statusItem?.isVisible = prefs.menuBar ?? true
            let policy: NSApplication.ActivationPolicy = prefs.dock == true ? .regular : .accessory
            if NSApp.activationPolicy() != policy { NSApp.setActivationPolicy(policy) }
        }
        activator = Activator(store: library.store) { [weak self] in self?.drawer.toggle() }
    }

    private var settingsWindow: NSWindow?

    @objc private func openSettings() {
        if settingsWindow == nil {
            let window = NSWindow(contentViewController:
                NSHostingController(rootView: SettingsView(store: library.store, library: library) { [weak self] in
                    self?.activator?.register($0) ?? false
                }))
            window.title = "Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    // Opening the app again shows the drawer, even with both icons off.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        drawer.show()
        return false
    }

    /// Five tiles forming an X. A template image follows the menu bar colour.
    private static func menuIcon() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setFill()
            for (x, y) in [(1.5, 1.5), (11.5, 1.5), (6.5, 6.5), (1.5, 11.5), (11.5, 11.5)] {
                NSBezierPath(roundedRect: NSRect(x: x, y: y, width: 5, height: 5), xRadius: 1.5, yRadius: 1.5).fill()
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "NivorynX"
        return image
    }

    @objc private func openDrawer() { drawer.show() }
    @objc private func refresh() { library.refresh() }
}

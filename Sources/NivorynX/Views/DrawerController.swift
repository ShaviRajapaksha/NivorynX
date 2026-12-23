import AppKit
import SwiftUI

private final class DrawerPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { orderOut(nil) }   // Escape
    var onKey: ((UInt16) -> Bool)?
    override func keyDown(with event: NSEvent) {
        if onKey?(event.keyCode) != true { super.keyDown(with: event) }
    }
    override func resignKey() {
        super.resignKey()
        orderOut(nil)
    }
}

@MainActor
final class DrawerController {
    private let library: AppLibrary
    private let panel = DrawerPanel(contentRect: .zero, styleMask: [.borderless],
                                    backing: .buffered, defer: true)

    private var scrolled: CGFloat = 0
    private var turned = false
    private var lastWheel: TimeInterval = 0

    private func key(_ code: UInt16) -> Bool {
        switch code {
        case 123: library.moveSelection(by: -1)
        case 124: library.moveSelection(by: 1)
        case 125: library.moveSelection(by: library.columns)
        case 126: library.moveSelection(by: -library.columns)
        case 116: library.turnPage(by: -1)      // Page Up
        case 121: library.turnPage(by: 1)       // Page Down
        case 36, 76:                            // Return
            guard let app = library.apps.first(where: { $0.id == library.selection }) else { return true }
            library.launch(app)
            panel.orderOut(nil)
        default: return false
        }
        return true
    }

    /// One page per trackpad swipe or wheel notch.
    private func scroll(_ event: NSEvent) {
        guard event.momentumPhase.isEmpty else { return }
        let delta = abs(event.scrollingDeltaX) > abs(event.scrollingDeltaY)
            ? event.scrollingDeltaX : event.scrollingDeltaY
        if event.phase.isEmpty {
            guard delta != 0, event.timestamp - lastWheel > 0.25 else { return }
            lastWheel = event.timestamp
            library.turnPage(by: delta < 0 ? 1 : -1)
            return
        }
        if event.phase.contains(.began) { scrolled = 0; turned = false }
        scrolled += delta
        if !turned, abs(scrolled) > 40 {
            turned = true
            library.turnPage(by: scrolled < 0 ? 1 : -1)
        }
    }

    init(library: AppLibrary) {
        self.library = library
        panel.onKey = { [weak self] in self?.key($0) ?? false }
        NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            guard let self, event.window === self.panel else { return event }
            self.scroll(event)
            return nil
        }
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]

        let material = NSVisualEffectView()
        material.material = .fullScreenUI
        material.blendingMode = .behindWindow
        material.state = .active
        material.maskImage = Self.roundedMask(radius: 24)

        let host = NSHostingView(rootView: DrawerView(library: library, store: library.store) { [weak panel] in
            panel?.orderOut(nil)
        })
        host.autoresizingMask = [.width, .height]
        material.addSubview(host)
        panel.contentView = material
    }

    /// Opens on the display under the pointer, below the menu bar.
    func show() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) })
                ?? NSScreen.main else { return }
        panel.setFrame(screen.visibleFrame.insetBy(dx: 12, dy: 12), display: true)
        library.selection = nil
        library.refresh()   // picks up installs and removals without polling
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

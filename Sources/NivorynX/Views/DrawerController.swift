import AppKit
import SwiftUI

private final class DrawerPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { orderOut(nil) }   // Escape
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

    init(library: AppLibrary) {
        self.library = library
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]

        let material = NSVisualEffectView()
        material.material = .fullScreenUI
        material.blendingMode = .behindWindow
        material.state = .active
        material.maskImage = Self.roundedMask(radius: 24)

        let host = NSHostingView(rootView: DrawerView(library: library) { [weak panel] in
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

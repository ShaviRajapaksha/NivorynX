import AppKit
import SwiftUI

final class DrawerPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    var duration: () -> Double? = { nil }
    private(set) var closing = false
    private var generation = 0

    func present(at frame: NSRect) {
        generation += 1
        closing = false
        let time = duration()
        alphaValue = time == nil ? 1 : 0
        setFrame(time == nil ? frame : frame.insetBy(dx: frame.width * 0.03, dy: frame.height * 0.03), display: true)
        makeKeyAndOrderFront(nil)
        guard let time else { return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = time
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            animator().alphaValue = 1
            animator().setFrame(frame, display: true)
        }
    }

    func dismiss() {
        guard isVisible, !closing else { return }
        guard let time = duration() else { orderOut(nil); return }
        closing = true
        let current = generation
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = time * 0.7
            animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.generation == current else { return }   // reopened meanwhile
                self.orderOut(nil)
                self.closing = false
            }
        })
    }

    override func cancelOperation(_ sender: Any?) { dismiss() }
    override func resignKey() { super.resignKey(); if NSApp.modalWindow == nil { dismiss() } }
}

@MainActor
final class DrawerController {
    private let library: AppLibrary
    private let panel = DrawerPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                                    backing: .buffered, defer: true)

    private let material = NSVisualEffectView()

    init(library: AppLibrary, openSettings: @escaping () -> Void) {
        self.library = library
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]

        material.blendingMode = .behindWindow
        material.state = .active
        let radius: CGFloat = 28
        let mask = NSImage(size: NSSize(width: 57, height: 57), flipped: false) { rect in
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        mask.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        material.maskImage = mask

        let host = NSHostingView(rootView: DrawerView(
            library: library, store: library.store,
            close: { [weak panel] in panel?.dismiss() }, openSettings: openSettings))
        host.sizingOptions = []
        host.autoresizingMask = [.width, .height]
        // Blur and content are siblings, so blur strength never fades the icons.
        let container = NSView()
        container.wantsLayer = true
        container.layer?.cornerRadius = radius
        container.layer?.masksToBounds = true
        material.autoresizingMask = [.width, .height]
        container.addSubview(material)
        container.addSubview(host)
        panel.contentView = container
        panel.duration = { [weak library] in library?.duration }
    }

    func toggle() { panel.isVisible && !panel.closing ? panel.dismiss() : show() }

    func show() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) })
                ?? NSScreen.main else { return }
        library.query = ""
        library.category = nil
        library.openFolder = nil
        library.refresh()
        let area = screen.visibleFrame
        let prefs = library.store.value
        let width = min(prefs.width ?? prefs.columns * 96.5 + 32, area.width - 24)
        let height = min(prefs.height ?? 488, area.height - 24)
        library.columns = max(1, min(Int(prefs.columns), Int((width - 32) / (prefs.icon + 24))))
        library.launching = nil
        library.opened += 1
        let materials: [String: NSVisualEffectView.Material] =
            ["Menu": .menu, "HUD": .hudWindow, "Sidebar": .sidebar, "Full screen": .fullScreenUI]
        material.material = materials[prefs.material ?? ""] ?? .popover
        material.alphaValue = prefs.blur ?? 1
        panel.present(at: NSRect(x: area.midX - width / 2, y: area.midY - height / 2,
                                 width: width, height: height))
        panel.makeFirstResponder(library.searchField)
    }
}

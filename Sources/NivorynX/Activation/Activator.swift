import AppKit
import Carbon.HIToolbox

/// Global shortcut (Carbon) and hot corners (mouse monitors). Neither needs Accessibility access.
@MainActor
final class Activator {
    static let shortcuts: [(name: String, modifiers: Int)] = [
        ("Option + Space", optionKey), ("Control + Option + Space", controlKey | optionKey),
        ("Command + Shift + Space", cmdKey | shiftKey)]
    private let store: PrefsStore
    private let toggle: () -> Void
    private var hotKey: EventHotKeyRef?
    private var pending: Task<Void, Never>?
    private var armed = true

    init(store: PrefsStore, toggle: @escaping () -> Void) {
        self.store = store
        self.toggle = toggle
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, data in
            let me = Unmanaged<Activator>.fromOpaque(data!).takeUnretainedValue()
            MainActor.assumeIsolated { me.toggle() }
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), nil)
        register(store.value.shortcut)

        NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in self?.moved() }
        NSEvent.addLocalMonitorForEvents(matching: .mouseMoved) { [weak self] event in
            self?.moved()
            return event
        }
    }

    /// Returns false if macOS refuses the shortcut.
    @discardableResult
    func register(_ index: Int) -> Bool {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = nil
        let choice = Self.shortcuts[min(index, Self.shortcuts.count - 1)]
        return RegisterEventHotKey(UInt32(kVK_Space), UInt32(choice.modifiers),
                                   EventHotKeyID(signature: 0x4E56_5258, id: 1),
                                   GetApplicationEventTarget(), 0, &hotKey) == noErr
    }

    private func inCorner() -> Bool {
        let p = NSEvent.mouseLocation, reach = store.value.sensitivity
        return NSScreen.screens.contains { screen in
            let f = screen.frame
            let points = [CGPoint(x: f.minX, y: f.maxY), CGPoint(x: f.maxX, y: f.maxY),
                          CGPoint(x: f.minX, y: f.minY), CGPoint(x: f.maxX, y: f.minY)]
            return store.value.corners.contains { abs(p.x - points[$0].x) <= reach && abs(p.y - points[$0].y) <= reach }
        }
    }

    private var modifierHeld: Bool {
        let flags: [String: NSEvent.ModifierFlags] =
            ["Command": .command, "Option": .option, "Control": .control, "Shift": .shift]
        return flags[store.value.modifier].map { NSEvent.modifierFlags.contains($0) } ?? true
    }

    private func moved() {
        guard inCorner() else {
            pending?.cancel()
            pending = nil
            armed = true            // must leave the corner before it fires again
            return
        }
        guard armed, pending == nil else { return }
        pending = Task {
            try? await Task.sleep(for: .seconds(store.value.delay))
            guard !Task.isCancelled else { return }
            pending = nil
            if inCorner(), modifierHeld { armed = false; toggle() }
        }
    }
}

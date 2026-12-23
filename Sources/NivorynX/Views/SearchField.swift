import SwiftUI

struct SearchField: NSViewRepresentable {
    let library: AppLibrary
    let open: () -> Void

    func makeNSView(context: Context) -> NSTextField {
        let field = NSTextField()
        field.placeholderString = "Applications"
        field.font = .systemFont(ofSize: 22)
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.delegate = context.coordinator
        library.searchField = field
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        if field.stringValue != library.query { field.stringValue = library.query }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    @MainActor
    final class Coordinator: NSObject, NSTextFieldDelegate {
        let parent: SearchField
        init(_ parent: SearchField) { self.parent = parent }

        func controlTextDidChange(_ note: Notification) {
            if let field = note.object as? NSTextField { parent.library.query = field.stringValue }
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy command: Selector) -> Bool {
            let library = parent.library, columns = library.columns
            switch command {
            case #selector(NSResponder.moveDown(_:)): library.move(columns)
            case #selector(NSResponder.moveUp(_:)): library.move(-columns)
            case #selector(NSResponder.moveRight(_:)) where library.query.isEmpty: library.move(1)
            case #selector(NSResponder.moveLeft(_:)) where library.query.isEmpty: library.move(-1)
            case #selector(NSResponder.insertNewline(_:)): parent.open()
            case #selector(NSResponder.cancelOperation(_:)) where !library.query.isEmpty: library.query = ""
            case #selector(NSResponder.cancelOperation(_:)): (control.window as? DrawerPanel)?.dismiss()
            default: return false
            }
            return true
        }
    }
}

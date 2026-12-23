import AppKit
import SwiftUI

@MainActor
final class AppLibrary: ObservableObject {
    @Published private(set) var apps: [AppInfo] = []
    @Published var selection: String?
    @Published private(set) var page = 0
    let store = GridStore()
    private(set) var forward = true
    var columns = 1, perPage = 1        // set by the view after fitting the screen
    private var isScanning = false
    private let icons = NSCache<NSString, NSImage>()

    func refresh() {
        guard !isScanning else { return }
        isScanning = true
        Task {
            apps = await Task.detached(priority: .userInitiated) { AppScanner.scan() }.value
            isScanning = false
        }
    }

    var pageCount: Int { max(1, (apps.count + perPage - 1) / perPage) }

    func show(page target: Int) {
        let next = min(max(target, 0), pageCount - 1)
        guard next != page else { return }
        forward = next > page
        let still = store.grid.transition == .none
            || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        withAnimation(still ? nil : .easeInOut(duration: 0.25)) { page = next }
    }

    func turnPage(by step: Int) { show(page: min(page, pageCount - 1) + step) }

    func moveSelection(by step: Int) {
        guard !apps.isEmpty else { return }
        let current = apps.firstIndex { $0.id == selection }
        let next = current.map { min(max($0 + step, 0), apps.count - 1) }
            ?? min(page * perPage, apps.count - 1)
        selection = apps[next].id
        show(page: next / perPage)
    }

    func launch(_ app: AppInfo) {
        NSWorkspace.shared.openApplication(at: app.url, configuration: .init()) { _, error in
            if let error { NSLog("NivorynX launch failed: %@", error.localizedDescription) }
        }
    }

    func icon(for app: AppInfo) -> NSImage {
        let key = app.url.path as NSString
        if let cached = icons.object(forKey: key) { return cached }
        let image = NSWorkspace.shared.icon(forFile: app.url.path)
        icons.setObject(image, forKey: key)
        return image
    }
}

import AppKit

@MainActor
final class AppLibrary: ObservableObject {
    @Published private(set) var apps: [AppInfo] = []
    @Published var selection: String?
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

    func icon(for app: AppInfo) -> NSImage {
        let key = app.url.path as NSString
        if let cached = icons.object(forKey: key) { return cached }
        let image = NSWorkspace.shared.icon(forFile: app.url.path)
        icons.setObject(image, forKey: key)
        return image
    }
}

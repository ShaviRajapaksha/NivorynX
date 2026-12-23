import AppKit

@MainActor
final class AppLibrary: ObservableObject {
    static let categories = ["Utilities", "Social", "Productivity", "Other"]
    @Published private(set) var apps: [AppInfo] = []
    @Published var query = "" { didSet { selection = query.isEmpty ? nil : visible.first?.id } }
    @Published var category: String?
    @Published var selection: String?
    @Published var opened = 0
    @Published var launching: String?
    var columns = 7        // fitted to the drawer width each time it opens
    /// nil when animation is off or Reduce Motion is on.
    var duration: Double? {
        store.value.animate == false || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            ? nil : 0.2 / (store.value.speed ?? 1)
    }
    @Published var openFolder: String?
    let store = PrefsStore()
    weak var searchField: NSTextField?
    private var isScanning = false
    private let icons = NSCache<NSString, NSImage>()

    func refresh() {
        guard !isScanning else { return }
        isScanning = true
        let roots = AppScanner.defaultRoots + (store.value.extra ?? []).map { URL(filePath: $0) }
        Task {
            apps = await Task.detached(priority: .userInitiated) { AppScanner.scan(roots: roots) }.value
            isScanning = false
        }
    }

    func name(_ app: AppInfo) -> String { store.value.names[app.id] ?? app.name }

    private func group(_ app: AppInfo) -> String {
        let type = app.category ?? ""
        if type.hasSuffix("utilities") || app.url.path.contains("/Utilities/") { return "Utilities" }
        if type.hasSuffix("social-networking") { return "Social" }
        if type.hasSuffix("productivity") { return "Productivity" }
        return "Other"
    }

    var folders: [Folder] { store.value.folders ?? [] }

    var visible: [AppInfo] {
        let filed = Set(folders.flatMap(\.apps))
        let open = folders.first { $0.name == openFolder }
        return sorted(apps.filter { app in
            if store.value.hidden.contains(app.id) { return false }
            if !query.isEmpty { return name(app).localizedStandardContains(query) }
            if let open { return open.apps.contains(app.id) }
            if let category { return group(app) == category }
            return !filed.contains(app.id)
        })
    }

    private func sorted(_ list: [AppInfo]) -> [AppInfo] {
        let rank = Dictionary((store.value.order ?? []).enumerated().map { ($1, $0) },
                              uniquingKeysWith: { first, _ in first })
        return list.sorted { a, b in
            if store.value.sort == "Custom", rank[a.id] != rank[b.id] {
                return rank[a.id] ?? .max < rank[b.id] ?? .max
            }
            if store.value.sort == "Recently added", a.added != b.added {
                return a.added ?? .distantPast > b.added ?? .distantPast
            }
            return name(a).localizedStandardCompare(name(b)) == .orderedAscending
        }
    }

    func reorder(_ id: String, before target: String) {
        var ids = sorted(apps).map(\.id)
        guard id != target, ids.contains(id) else { return }
        ids.removeAll { $0 == id }
        ids.insert(id, at: ids.firstIndex(of: target) ?? ids.endIndex)
        store.value.order = ids
        store.value.sort = "Custom"
    }

    /// nil takes the app out of its folder. Apps on disk are never moved.
    func file(_ id: String, in folder: String?) {
        guard apps.contains(where: { $0.id == id }) else { return }
        var list = folders
        for i in list.indices { list[i].apps.removeAll { $0 == id } }
        if let folder {
            if let i = list.firstIndex(where: { $0.name == folder }) { list[i].apps.append(id) }
            else { list.append(Folder(name: folder, apps: [id])) }
        }
        store.value.folders = list.filter { !$0.apps.isEmpty }
        if !folders.contains(where: { $0.name == openFolder }) { openFolder = nil }
    }

    func renameFolder(_ old: String) {
        guard let new = ask("Rename folder", old), !new.isEmpty,
              !folders.contains(where: { $0.name == new }),
              let i = folders.firstIndex(where: { $0.name == old }) else { return }
        store.value.folders?[i].name = new
        openFolder = new
    }

    func ask(_ title: String, _ initial: String) -> String? {
        let field = NSTextField(string: initial)
        field.frame = NSRect(x: 0, y: 0, width: 240, height: 24)
        let alert = NSAlert()
        alert.messageText = title
        alert.accessoryView = field
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.window.level = .modalPanel
        NSApp.activate()
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        return field.stringValue.trimmingCharacters(in: .whitespaces)
    }

    func clearIcons() { icons.removeAllObjects(); objectWillChange.send() }

    /// Top row: apps recently opened here, topped up with running apps.
    var suggested: [AppInfo] {
        guard query.isEmpty, category == nil else { return [] }
        let running = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }.compactMap(\.bundleIdentifier)
        var seen = store.value.hidden
        return (store.value.recent + running)
            .filter { seen.insert($0).inserted }
            .compactMap { id in apps.first { $0.id == id } }
            .prefix(columns).map { $0 }
    }

    func move(_ step: Int) {
        let list = visible
        guard !list.isEmpty else { return }
        let current = list.firstIndex { $0.id == selection }
        selection = list[current.map { min(max($0 + step, 0), list.count - 1) } ?? 0].id
    }

    func launch(_ app: AppInfo) {
        store.value.recent = Array(([app.id] + store.value.recent.filter { $0 != app.id }).prefix(12))
        NSWorkspace.shared.openApplication(at: app.url, configuration: .init()) { _, error in
            if let error { NSLog("NivorynX launch failed: %@", error.localizedDescription) }
        }
    }

    func rename(_ app: AppInfo) {
        guard let new = ask("Display name for \(app.name)", name(app)) else { return }
        store.value.names[app.id] = new.isEmpty ? nil : new
    }

    func icon(for app: AppInfo) -> NSImage {
        let key = app.url.path as NSString
        if let cached = icons.object(forKey: key) { return cached }
        let image = NSWorkspace.shared.icon(forFile: app.url.path)
        icons.setObject(image, forKey: key)
        return image
    }
}

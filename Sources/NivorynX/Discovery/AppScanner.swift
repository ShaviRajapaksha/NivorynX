import AppKit

struct AppInfo: Identifiable, Sendable {
    let id: String          // bundle identifier, or path if it has none
    let name: String
    let version: String?
    let category: String?
    let url: URL
    let added: Date?
}

enum AppScanner {
    static var defaultRoots: [URL] {
        [URL(filePath: "/System/Applications"),
         URL(filePath: "/Applications"),
         FileManager.default.homeDirectoryForCurrentUser.appending(path: "Applications")]
    }

    static func scan(roots: [URL] = defaultRoots) -> [AppInfo] {
        var found: [String: AppInfo] = [:]
        add(URL(filePath: "/System/Cryptexes/App/System/Applications/Safari.app"), to: &found)
        for root in roots { visit(root, depth: 0, into: &found) }
        // Safari can live on a separate system volume, so ask Launch Services too.
        if let safari = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Safari") {
            add(safari, to: &found)
        }
        return found.values.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    private static func visit(_ folder: URL, depth: Int, into found: inout [String: AppInfo]) {
        // Unreadable or missing folders are skipped.
        guard depth < 3, let items = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]) else { return }
        for item in items {
            if item.pathExtension == "app" {
                add(item, to: &found)   // never descend into bundles
            } else if (try? item.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true {
                visit(item, depth: depth + 1, into: &found)
            }
        }
    }

    private static func add(_ link: URL, to found: inout [String: AppInfo]) {
        let url = link.resolvingSymlinksInPath()
        guard let plist = NSDictionary(contentsOf: url.appending(path: "Contents/Info.plist")),
              plist["LSBackgroundOnly"] as? Bool != true else { return }
        let id = plist["CFBundleIdentifier"] as? String ?? url.path
        guard id != "com.nivoryn.desktop", found[id] == nil else { return }
        var name = FileManager.default.displayName(atPath: url.path)
        if name.hasSuffix(".app") { name.removeLast(4) }
        found[id] = AppInfo(
            id: id, name: name,
            version: plist["CFBundleShortVersionString"] as? String,
            category: plist["LSApplicationCategoryType"] as? String,
            url: url,
            added: (try? url.resourceValues(forKeys: [.addedToDirectoryDateKey]))?.addedToDirectoryDate)
    }
}

import AppKit

// Diagnostic mode: print the discovered inventory and exit.
if CommandLine.arguments.contains("--list") {
    let apps = AppScanner.scan()
    for app in apps { print("\(app.name)\t\(app.id)\t\(app.url.path)") }
    print("\(apps.count) applications")
    exit(0)
}


// XCTest needs Xcode, so this check runs from the binary.
if CommandLine.arguments.contains("--selftest") {
    let temp = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    for root in ["a", "b"] {
        let contents = temp.appending(path: "\(root)/Test.app/Contents")
        try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
        try (["CFBundleIdentifier": "test.duplicate"] as NSDictionary)
            .write(to: contents.appending(path: "Info.plist"))
    }
    let hits = AppScanner.scan(roots: [temp.appending(path: "a"), temp.appending(path: "b")])
        .filter { $0.id == "test.duplicate" }
    let ok = hits.count == 1 && hits[0].url.path.contains("/a/")
        && AppScanner.defaultRoots.first?.path.hasPrefix("/System") == true
    try FileManager.default.removeItem(at: temp)
    print(ok ? "Self-test passed" : "Self-test FAILED")
    exit(ok ? 0 : 1)
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.accessory)
application.run()

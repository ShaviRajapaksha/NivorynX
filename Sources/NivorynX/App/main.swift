import AppKit

// Diagnostic mode: print the discovered inventory and exit.
if CommandLine.arguments.contains("--list") {
    let apps = AppScanner.scan()
    for app in apps { print("\(app.name)\t\(app.id)\t\(app.url.path)") }
    print("\(apps.count) applications")
    exit(0)
}

if CommandLine.arguments.contains("--selftest") { GridLayout.selfTest(); exit(0) }

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.accessory)
application.run()

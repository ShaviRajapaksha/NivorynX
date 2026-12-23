import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: PrefsStore
    let library: AppLibrary
    let register: (Int) -> Bool

    var body: some View {
        Form {
            Section("Grid") {
                slider("Columns", \.columns, 5...10, 1)
                slider("Icon size", \.icon, 40...80, 2)
                slider("Label size", \.label, 10...14, 0.5)
            }
            Section("Drawer") {
                optional("Width", \.width, store.value.columns * 96.5 + 32, 500...1400, 20)
                optional("Height", \.height, 488, 360...900, 20)
                Picker("Blur style", selection: Binding(get: { store.value.material ?? "Popover" },
                                                        set: { store.value.material = $0 })) {
                    ForEach(["Popover", "Menu", "HUD", "Sidebar", "Full screen"], id: \.self) { Text($0) }
                }
                optional("Blur strength", \.blur, 1, 0.3...1, 0.05)
                Toggle("Opening and launch animation", isOn: Binding(get: { store.value.animate ?? true },
                                                                    set: { store.value.animate = $0 }))
                Picker("Launch animation", selection: Binding(get: { store.value.launchStyle ?? "Zoom" },
                                                              set: { store.value.launchStyle = $0 })) {
                    ForEach(["Zoom", "Pop", "Bounce", "Spin"], id: \.self) { Text($0) }
                }
                optional("Animation speed", \.speed, 1, 0.5...2, 0.25)
            }
            Section("Hot corners") {
                ForEach(Array(["Top left", "Top right", "Bottom left", "Bottom right"].enumerated()), id: \.offset) { i, name in
                    Toggle(name, isOn: Binding(
                        get: { store.value.corners.contains(i) },
                        set: { on in if on { store.value.corners.insert(i) } else { store.value.corners.remove(i) } }))
                }
                slider("Delay (seconds)", \.delay, 0...1, 0.1)
                slider("Corner size (points)", \.sensitivity, 1...20, 1)
                Picker("Hold key", selection: $store.value.modifier) {
                    ForEach(["None", "Command", "Option", "Control", "Shift"], id: \.self) { Text($0) }
                }
            }
            Section("Organization") {
                Picker("Sort", selection: Binding(get: { store.value.sort ?? "Name" }, set: { store.value.sort = $0 })) {
                    ForEach(["Name", "Custom", "Recently added"], id: \.self) { Text($0) }
                }
                ForEach(store.value.extra ?? [], id: \.self) { path in
                    Button("Stop scanning \(path)") { store.value.extra?.removeAll { $0 == path }; library.refresh() }
                }
                Button("Add application folder…") {
                    let panel = NSOpenPanel()
                    panel.canChooseDirectories = true
                    panel.canChooseFiles = false
                    guard panel.runModal() == .OK, let url = panel.url else { return }
                    store.value.extra = (store.value.extra ?? []) + [url.path]
                    library.refresh()
                }
            }
            Section("Privacy and about") {
                Text("Your app list and settings stay on this Mac. NivorynX sends nothing over the network.")
                Button("Refresh applications") { library.refresh() }
                Button("Clear cached icons") { library.clearIcons() }
                Text("NivorynX 0.1.0, for macOS 14 or later")
            }
            Section("General") {
                Toggle("Show Dock icon", isOn: Binding(get: { store.value.dock ?? false }, set: { store.value.dock = $0 }))
                Toggle("Show menu bar icon", isOn: Binding(get: { store.value.menuBar ?? true }, set: { store.value.menuBar = $0 }))
                Picker("Shortcut", selection: Binding(
                    get: { store.value.shortcut },
                    set: { if register($0) { store.value.shortcut = $0 } else { _ = register(store.value.shortcut); NSSound.beep() } })) {
                    ForEach(Activator.shortcuts.indices, id: \.self) { Text(Activator.shortcuts[$0].name).tag($0) }
                }
                Toggle("Start at login", isOn: Binding(
                    get: { SMAppService.mainApp.status == .enabled },
                    set: { on in
                        do { try on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister() }
                        catch { NSAlert(error: error).runModal() }
                        store.objectWillChange.send()
                    }))
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 600)
    }

    private func optional(_ title: String, _ key: WritableKeyPath<Prefs, Double?>, _ fallback: Double,
                          _ range: ClosedRange<Double>, _ step: Double) -> some View {
        Slider(value: Binding(get: { store.value[keyPath: key] ?? fallback }, set: { store.value[keyPath: key] = $0 }),
               in: range, step: step) { Text("\(title): \((store.value[keyPath: key] ?? fallback).formatted())") }
    }

    private func slider(_ title: String, _ key: WritableKeyPath<Prefs, Double>,
                        _ range: ClosedRange<Double>, _ step: Double) -> some View {
        Slider(value: Binding(get: { store.value[keyPath: key] }, set: { store.value[keyPath: key] = $0 }),
               in: range, step: step) { Text("\(title): \(store.value[keyPath: key].formatted())") }
    }
}

import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: GridStore

    var body: some View {
        Form {
            Picker("Preset", selection: preset) {
                ForEach(GridSettings.presets.map(\.name) + ["Custom"], id: \.self) { Text($0) }
            }
            .pickerStyle(.segmented)
            slider("Columns", \.columns, 3...12)
            slider("Rows", \.rows, 2...8)
            slider("Icon size", \.icon, 40...160, step: 4)
            slider("Label size", \.label, 10...18)
            slider("Horizontal spacing", \.hSpacing, 8...64, step: 4)
            slider("Vertical spacing", \.vSpacing, 4...64, step: 2)
            slider("Margins", \.margin, 16...120, step: 8)
            Picker("Page transition", selection: $store.grid.transition) {
                ForEach(GridSettings.Transition.allCases, id: \.self) { Text($0.rawValue.capitalized) }
            }
            Text("\(Int(store.grid.columns * store.grid.rows)) apps per page, fewer if the display is too small.")
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 460)
    }

    private var preset: Binding<String> {
        Binding(
            get: { GridSettings.presets.first {
                var candidate = $0.value
                candidate.transition = store.grid.transition
                return candidate == store.grid
            }?.name ?? "Custom" },
            set: { name in
                guard var value = GridSettings.presets.first(where: { $0.name == name })?.value else { return }
                value.transition = store.grid.transition
                store.grid = value
            })
    }

    private func slider(_ title: String, _ key: WritableKeyPath<GridSettings, Double>,
                        _ range: ClosedRange<Double>, step: Double = 1) -> some View {
        Slider(value: Binding(get: { store.grid[keyPath: key] },
                              set: { store.grid[keyPath: key] = $0 }),
               in: range, step: step) { Text("\(title): \(Int(store.grid[keyPath: key]))") }
    }
}

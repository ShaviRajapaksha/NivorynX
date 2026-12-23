import Foundation

@MainActor
final class GridStore: ObservableObject {
    @Published var grid: GridSettings {
        didSet {
            if let data = try? JSONEncoder().encode(grid) {
                UserDefaults.standard.set(data, forKey: "grid")
            }
        }
    }

    init() {
        grid = UserDefaults.standard.data(forKey: "grid")
            .flatMap { try? JSONDecoder().decode(GridSettings.self, from: $0) } ?? .init()
    }
}

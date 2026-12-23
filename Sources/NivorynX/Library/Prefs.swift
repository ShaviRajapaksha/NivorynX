import Foundation

struct Folder: Codable, Equatable {
    var name: String
    var apps: [String]
}

struct Prefs: Codable {
    var columns = 7.0, icon = 62.0, label = 11.5
    var corners: Set<Int> = [2]          // 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right
    var delay = 0.2, sensitivity = 4.0
    var modifier = "None", shortcut = 0
    var hidden: Set<String> = []
    var names: [String: String] = [:]
    var recent: [String] = []
    // Optional so that settings saved by earlier builds still load.
    var folders: [Folder]?
    var sort: String?
    var order: [String]?
    var extra: [String]?
    var dock: Bool?
    var menuBar: Bool?
    var width: Double?
    var height: Double?
    var material: String?
    var blur: Double?
    var speed: Double?
    var animate: Bool?
    var launchStyle: String?
}

@MainActor
final class PrefsStore: ObservableObject {
    @Published var value: Prefs {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: "prefs") }
    }
    init() {
        value = UserDefaults.standard.data(forKey: "prefs")
            .flatMap { try? JSONDecoder().decode(Prefs.self, from: $0) } ?? Prefs()
    }
}

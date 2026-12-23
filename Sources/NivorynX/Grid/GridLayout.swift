import Foundation

struct GridSettings: Codable, Equatable {
    enum Transition: String, Codable, CaseIterable { case slide, fade, none }
    var columns = 7.0, rows = 5.0, icon = 80.0, label = 13.0
    var hSpacing = 24.0, vSpacing = 20.0, margin = 48.0
    var transition = Transition.slide

    static let presets: [(name: String, value: GridSettings)] = [
        ("Compact", .init(columns: 9, rows: 6, icon: 56, label: 11, hSpacing: 12, vSpacing: 10, margin: 32)),
        ("Balanced", .init()),
        ("Spacious", .init(columns: 6, rows: 4, icon: 112, label: 14, hSpacing: 40, vSpacing: 32, margin: 72)),
    ]
}

/// Fits the requested grid into a display without overlap. The saved settings
/// are never changed, so they return in full on a larger display.
struct GridLayout: Equatable {
    let columns, rows: Int
    let icon, cellWidth, cellHeight: Double

    init(_ s: GridSettings, width: Double, height: Double) {
        let minIcon = 32.0, padding = 32.0
        let labelHeight = (s.label * 1.4).rounded(.up)
        let w = max(width - 2 * s.margin, minIcon + padding)
        let h = max(height - 2 * s.margin - 32, minIcon + labelHeight + 24)   // 32: page dots
        columns = max(1, min(Int(s.columns), Int((w + s.hSpacing) / (minIcon + padding + s.hSpacing))))
        rows = max(1, min(Int(s.rows), Int((h + s.vSpacing) / (minIcon + labelHeight + 24 + s.vSpacing))))
        let maxWidth = (w - Double(columns - 1) * s.hSpacing) / Double(columns)
        let maxHeight = (h - Double(rows - 1) * s.vSpacing) / Double(rows)
        icon = max(minIcon, min(s.icon, maxWidth - padding, maxHeight - labelHeight - 24))
        cellWidth = min(maxWidth, icon + 64)
        cellHeight = icon + labelHeight + 24
    }

    /// XCTest ships with Xcode, so these checks run from the binary instead.
    static func selfTest() {
        var failures = 0
        for (name, s) in GridSettings.presets {
            for (w, h) in [(1024.0, 640.0), (1440, 850), (3840, 2100)] {
                let g = GridLayout(s, width: w, height: h)
                let usedW = Double(g.columns) * g.cellWidth + Double(g.columns - 1) * s.hSpacing + 2 * s.margin
                let usedH = Double(g.rows) * g.cellHeight + Double(g.rows - 1) * s.vSpacing + 2 * s.margin + 32
                if usedW > w + 0.5 || usedH > h + 0.5 { failures += 1; print("FAIL \(name) \(w)x\(h)") }
            }
        }
        print(failures == 0 ? "Grid layout checks passed" : "\(failures) failures")
        if failures > 0 { exit(1) }
    }
}

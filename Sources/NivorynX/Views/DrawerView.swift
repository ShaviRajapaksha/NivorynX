import AppKit
import SwiftUI

struct DrawerView: View {
    @ObservedObject var library: AppLibrary
    let close: () -> Void

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 128), spacing: 24)], spacing: 28) {
                ForEach(library.apps) { app in tile(app) }
            }
            .padding(56)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func tile(_ app: AppInfo) -> some View {
        VStack(spacing: 8) {
            Image(nsImage: library.icon(for: app))
                .resizable()
                .frame(width: 80, height: 80)
            Text(app.name)
                .font(.system(size: 13))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(library.selection == app.id ? Color.primary.opacity(0.12) : .clear,
                    in: RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { launch(app) }
        .simultaneousGesture(TapGesture().onEnded { library.selection = app.id })
        .help(app.name)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { launch(app) }
    }

    private func launch(_ app: AppInfo) {
        NSWorkspace.shared.openApplication(at: app.url, configuration: .init()) { _, error in
            if let error { NSLog("NivorynX launch failed: %@", error.localizedDescription) }
        }
        close()
    }
}

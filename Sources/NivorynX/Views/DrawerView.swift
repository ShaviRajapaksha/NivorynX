import SwiftUI

struct DrawerView: View {
    @ObservedObject var library: AppLibrary
    @ObservedObject var store: PrefsStore
    let close: () -> Void
    let openSettings: () -> Void

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 0), count: library.columns)
    }

    var body: some View {
        VStack(spacing: 0) {
            header.padding(.horizontal, 18).frame(height: 50)
            Divider().padding(.horizontal, 16)
            HStack(spacing: 7) {
                ForEach(AppLibrary.categories, id: \.self) { name in chip(name) }
            }
            .padding(.horizontal, 16).padding(.vertical, 8)
            ScrollViewReader { proxy in
                ScrollView(.vertical) {
                    VStack(spacing: 8) {
                        if !library.suggested.isEmpty {
                            LazyVGrid(columns: columns) {
                                ForEach(library.suggested) { tile($0, highlight: false) }
                            }
                            Divider()
                        }
                        if let folder = library.openFolder {
                            HStack {
                                Button("Back") { show(nil) }
                                Spacer()
                                Button(folder) { library.renameFolder(folder) }
                                Spacer()
                            }
                        }
                        LazyVGrid(columns: columns, spacing: 4) {
                            if library.openFolder == nil, library.query.isEmpty, library.category == nil {
                                ForEach(library.folders, id: \.name) { folderTile($0) }
                            }
                            ForEach(library.visible) { app in
                                tile(app, highlight: true).id(app.id)
                                    .draggable(app.id)
                                    .dropDestination(for: String.self) { ids, _ in
                                        ids.forEach { library.reorder($0, before: app.id) }
                                        return true
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 8)
                }
                .onChange(of: library.selection) { _, id in
                    if let id { proxy.scrollTo(id) }
                }
            }
            .id(library.opened)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "square.grid.2x2").font(.system(size: 21)).foregroundStyle(.secondary)
            SearchField(library: library) {
                if let app = library.visible.first(where: { $0.id == library.selection }) { open(app) }
            }
            Menu {
                Button("Settings…", action: openSettings)
                Button("Refresh applications") { library.refresh() }
                Menu("Hidden applications") {
                    ForEach(library.apps.filter { store.value.hidden.contains($0.id) }) { app in
                        Button("Show \(library.name(app))") { store.value.hidden.remove(app.id) }
                    }
                }
                Divider()
                Button("Quit NivorynX") { NSApp.terminate(nil) }
            } label: { Image(systemName: "ellipsis") }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        }
    }

    private func chip(_ name: String) -> some View {
        Button { library.category = library.category == name ? nil : name } label: {
            Text(name).font(.system(size: 12.5, weight: .medium)).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 22)
                .background(Color.primary.opacity(library.category == name ? 0.22 : 0.08),
                            in: RoundedRectangle(cornerRadius: 8))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func tile(_ app: AppInfo, highlight: Bool) -> some View {
        VStack(spacing: 3) {
            Image(nsImage: library.icon(for: app)).resizable()
                .frame(width: store.value.icon, height: store.value.icon)
            Text(library.name(app)).font(.system(size: store.value.label, weight: .medium)).lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 3).padding(.horizontal, 2)
        .background(highlight && library.selection == app.id ? Color.primary.opacity(0.12) : .clear,
                    in: RoundedRectangle(cornerRadius: 12))
        .scaleEffect(library.launching != app.id ? 1 : ["Zoom": 2, "Pop": 1.3][launchStyle] ?? 1.1)
        .opacity(library.launching != app.id ? 1 : launchStyle == "Zoom" ? 0 : 0.5)
        .rotationEffect(.degrees(library.launching == app.id && launchStyle == "Spin" ? 360 : 0))
        .offset(y: library.launching == app.id && launchStyle == "Bounce" ? -22 : 0)
        .zIndex(library.launching == app.id ? 1 : 0)
        .contentShape(Rectangle())
        .onTapGesture { open(app) }
        .contextMenu {
            Button("Open") { open(app) }
            Button("Change display name…") { library.rename(app) }
            Menu("Move to folder") {
                ForEach(library.folders, id: \.name) { folder in
                    Button(folder.name) { library.file(app.id, in: folder.name) }
                }
                Button("New folder…") {
                    if let name = library.ask("New folder", "Folder"), !name.isEmpty { library.file(app.id, in: name) }
                }
                Button("Remove from folder") { library.file(app.id, in: nil) }
            }
            Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([app.url]); close() }
            Button("Hide from NivorynX") { store.value.hidden.insert(app.id) }
        }
    }

    private func show(_ folder: String?) {
        withAnimation(library.duration.map { .spring(duration: $0 * 1.25) }) { library.openFolder = folder }
    }

    private func folderTile(_ folder: Folder) -> some View {
        let inside = library.apps.filter { folder.apps.contains($0.id) && !store.value.hidden.contains($0.id) }
        return VStack(spacing: 3) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
                ForEach(inside.prefix(4)) { app in
                    Image(nsImage: library.icon(for: app)).resizable().scaledToFit()
                }
            }
            .padding(6)
            .frame(width: store.value.icon, height: store.value.icon)
            .background(Color.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
            Text(folder.name).font(.system(size: store.value.label, weight: .medium)).lineLimit(1)
        }
        .contentShape(Rectangle())
        .onTapGesture { show(folder.name) }
        .dropDestination(for: String.self) { ids, _ in
            ids.forEach { library.file($0, in: folder.name) }
            return true
        }
    }

    private var launchStyle: String { store.value.launchStyle ?? "Zoom" }

    private func open(_ app: AppInfo) {
        library.launch(app)
        guard let time = library.duration else { close(); return }
        let length = time * 1.75
        withAnimation(launchStyle == "Bounce" ? .spring(duration: length, bounce: 0.6)
                                              : .easeOut(duration: length)) { library.launching = app.id }
        Task {
            try? await Task.sleep(for: .seconds(length))
            close()
        }
    }
}

import AppKit
import SwiftUI

struct DrawerView: View {
    @ObservedObject var library: AppLibrary
    @ObservedObject var store: GridStore
    let close: () -> Void

    var body: some View {
        GeometryReader { geo in
            let layout = GridLayout(store.grid, width: geo.size.width, height: geo.size.height)
            let _ = (library.columns = layout.columns, library.perPage = layout.columns * layout.rows)
            let page = min(library.page, library.pageCount - 1)
            VStack(spacing: 12) {
                ZStack {
                    grid(layout, page: page).id(page).transition(transition)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                HStack(spacing: 4) {
                    ForEach(0..<library.pageCount, id: \.self) { index in
                        Button { library.show(page: index) } label: {
                            Circle()
                                .fill(Color.primary.opacity(index == page ? 0.8 : 0.25))
                                .frame(width: 8, height: 8)
                                .padding(6)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Page \(index + 1)")
                    }
                }
                .frame(height: 20)
            }
            .padding(store.grid.margin)
        }
    }

    private var transition: AnyTransition {
        switch store.grid.transition {
        case .slide: .asymmetric(insertion: .move(edge: library.forward ? .trailing : .leading),
                                 removal: .move(edge: library.forward ? .leading : .trailing))
        case .fade: .opacity
        case .none: .identity
        }
    }

    private func grid(_ layout: GridLayout, page: Int) -> some View {
        let apps = Array(library.apps.dropFirst(page * library.perPage).prefix(library.perPage))
        return VStack(alignment: .leading, spacing: store.grid.vSpacing) {
            ForEach(0..<layout.rows, id: \.self) { row in
                HStack(spacing: store.grid.hSpacing) {
                    ForEach(0..<layout.columns, id: \.self) { column in
                        let index = row * layout.columns + column
                        Group {
                            if index < apps.count { tile(apps[index], layout) } else { Color.clear }
                        }
                        .frame(width: layout.cellWidth, height: layout.cellHeight)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func tile(_ app: AppInfo, _ layout: GridLayout) -> some View {
        VStack(spacing: 8) {
            Image(nsImage: library.icon(for: app))
                .resizable()
                .frame(width: layout.icon, height: layout.icon)
            Text(app.name)
                .font(.system(size: store.grid.label))
                .lineLimit(1)
        }
        .padding(8)
        .frame(width: layout.cellWidth, height: layout.cellHeight)
        .background(library.selection == app.id ? Color.primary.opacity(0.12) : .clear,
                    in: RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { open(app) }
        .simultaneousGesture(TapGesture().onEnded { library.selection = app.id })
        .help(app.name)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { open(app) }
    }

    private func open(_ app: AppInfo) {
        library.launch(app)
        close()
    }
}

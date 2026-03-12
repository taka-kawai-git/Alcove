import SwiftUI
import SwiftData

struct HomeCarouselView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Binding var currentCategory: Category?
    @State private var editingItem: BookmarkItem?
    @State private var currentGroupIndex: Int?

    /// カテゴリごとにグループ化（All → 未分類 → 各カテゴリ）
    private var groupedBookmarks: [(label: String, bookmarks: [BookmarkItem])] {
        var uncategorized: [BookmarkItem] = []
        var categoryMap: [UUID: (category: Category, bookmarks: [BookmarkItem])] = [:]

        for item in viewModel.bookmarks {
            if let category = item.category {
                categoryMap[category.id, default: (category, [])].bookmarks.append(item)
            } else {
                uncategorized.append(item)
            }
        }

        var result: [(label: String, bookmarks: [BookmarkItem])] = []

        // All（全アイテム）
        result.append((String(localized: "All"), viewModel.bookmarks))

        // 未分類
        if !uncategorized.isEmpty {
            result.append((String(localized: "Uncategorized"), uncategorized))
        }
        // カテゴリは作成順
        for category in viewModel.categories {
            if let entry = categoryMap[category.id] {
                result.append((entry.category.name, entry.bookmarks))
            }
        }
        return result
    }

    var body: some View {
        Group {

            // -------- No Items --------

            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()

            // -------- Single group: show without vertical scroll --------

            } else if groupedBookmarks.count <= 1 {
                singleCarouselView(items: viewModel.bookmarks)

            // -------- Multiple groups: vertical snap carousel --------

            } else {
                verticalCarouselView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .onChange(of: currentGroupIndex) { _, newIndex in
            guard let index = newIndex,
                  groupedBookmarks.indices.contains(index) else {
                currentCategory = nil
                return
            }
            let label = groupedBookmarks[index].label
            currentCategory = viewModel.categories.first { $0.name == label }
        }
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }


    // ======================================== Private Views ========================================

    /// 縦スナップカルーセル（カテゴリごと）
    private var verticalCarouselView: some View {
        GeometryReader { geometry in
            let pageHeight: CGFloat = 430
            let spacing: CGFloat = 20
            let verticalPadding = (geometry.size.height - pageHeight) / 2

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: spacing) {
                    ForEach(Array(groupedBookmarks.enumerated()), id: \.offset) { index, group in
                        VStack(spacing: 0) {
                            Text(group.label)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 8)

                            horizontalCarousel(items: group.bookmarks, geometry: geometry)
                        }
                        .frame(height: pageHeight)
                        .id(index)
                    }
                }
                .scrollTargetLayout()
                .padding(.vertical, verticalPadding)
            }
            .scrollPosition(id: $currentGroupIndex)
            .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollClipDisabled()
        }
    }

    /// 単一グループ時（従来と同じ横カルーセルのみ）
    private func singleCarouselView(items: [BookmarkItem]) -> some View {
        GeometryReader { geometry in
            horizontalCarousel(items: items, geometry: geometry)
                .frame(maxHeight: .infinity)
        }
    }

    /// 横カルーセル（共通部品）
    private func horizontalCarousel(items: [BookmarkItem], geometry: GeometryProxy) -> some View {
        let cardWidth: CGFloat = 240
        let spacing: CGFloat = 20
        let horizontalPadding = (geometry.size.width - cardWidth) / 2
        let screenCenter = geometry.frame(in: .global).midX

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spacing) {
                ForEach(items, id: \.id) { item in
                    Button {
                        if let url = URL(string: item.url) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        BookCardView(
                            title: item.title,
                            url: item.url,
                            designStyle: item.designStyle,
                            ogImageURL: item.ogImageURL,
                            size: .large
                        )
                    }
                    .buttonStyle(.plain)
                    .contentShape(.interaction, RoundedRectangle(cornerRadius: 16))
                    .visualEffect { content, proxy in
                        let frame = proxy.frame(in: .global)
                        let cardCenter = frame.midX
                        let distance = abs(cardCenter - screenCenter)
                        let maxDistance: CGFloat = cardWidth + spacing
                        let progress = min(distance / maxDistance, 1.0)
                        return content
                            .scaleEffect(1.0 - 0.15 * progress)
                            .opacity(1.0 - 0.4 * progress)
                    }
                    .contextMenu {
                        Button {
                            editingItem = item
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            viewModel.deleteBookmark(item)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } preview: {
                        BookCardView(
                            title: item.title,
                            url: item.url,
                            designStyle: item.designStyle,
                            ogImageURL: item.ogImageURL,
                            size: .large
                        )
                    }
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, horizontalPadding)
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollClipDisabled()
        .frame(height: 380)
    }
}

#Preview {
    HomeCarouselView(currentCategory: .constant(nil))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

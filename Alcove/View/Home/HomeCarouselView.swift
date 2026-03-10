import SwiftUI
import SwiftData

struct HomeCarouselView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @State private var editingItem: BookmarkItem?

    /// カテゴリごとにグループ化（未分類は先頭）
    private var groupedBookmarks: [(category: Category?, bookmarks: [BookmarkItem])] {
        var uncategorized: [BookmarkItem] = []
        var categoryMap: [UUID: (category: Category, bookmarks: [BookmarkItem])] = [:]

        for item in viewModel.bookmarks {
            if let category = item.category {
                categoryMap[category.id, default: (category, [])].bookmarks.append(item)
            } else {
                uncategorized.append(item)
            }
        }

        var result: [(category: Category?, bookmarks: [BookmarkItem])] = []
        if !uncategorized.isEmpty {
            result.append((nil, uncategorized))
        }
        // カテゴリは作成順
        for category in viewModel.categories {
            if let entry = categoryMap[category.id] {
                result.append((entry.category, entry.bookmarks))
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
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }


    // ======================================== Private Views ========================================

    /// 縦スナップカルーセル（カテゴリごと）
    private var verticalCarouselView: some View {
        GeometryReader { geometry in
            let pageHeight = geometry.size.height

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(groupedBookmarks.enumerated()), id: \.offset) { _, group in
                        VStack(spacing: 0) {
                            Text(group.category?.name ?? String(localized: "Uncategorized"))
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.bottom, 8)

                            horizontalCarousel(items: group.bookmarks, geometry: geometry)
                        }
                        .frame(height: pageHeight)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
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
    HomeCarouselView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

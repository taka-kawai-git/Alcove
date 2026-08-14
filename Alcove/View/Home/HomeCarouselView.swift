import SwiftUI
import SwiftData

struct HomeCarouselView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @StateObject private var subscriptionVM = SubscriptionViewModel.shared
    @Binding var currentCategory: Category?
    @State private var editingItem: BookmarkItem?
    @State private var currentGroupKey: BookmarkGroup.Key?

    private var groups: [BookmarkGroup] {
        let lockedIDs = subscriptionVM.entitlements.lockedCategoryIDs(in: viewModel.categories)

        var uncategorized: [BookmarkItem] = []
        var categoryMap: [UUID: [BookmarkItem]] = [:]

        for item in viewModel.bookmarks {
            if let category = item.category {
                categoryMap[category.id, default: []].append(item)
            } else {
                uncategorized.append(item)
            }
        }

        var result: [BookmarkGroup] = []
        result.append(BookmarkGroup(key: .all, label: String(localized: "All"), bookmarks: viewModel.bookmarks, isLocked: false))

        if !uncategorized.isEmpty {
            result.append(BookmarkGroup(key: .uncategorized, label: String(localized: "Uncategorized"), bookmarks: uncategorized, isLocked: false))
        }
        for category in viewModel.categories {
            if let items = categoryMap[category.id] {
                result.append(BookmarkGroup(
                    key: .category(category.id),
                    label: category.name,
                    bookmarks: items,
                    isLocked: lockedIDs.contains(category.id)
                ))
            }
        }
        return result
    }

    var body: some View {
        Group {
            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()
            } else if groups.count <= 1 {
                singleCarouselView(items: viewModel.bookmarks)
            } else {
                verticalCarouselView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .onChange(of: currentGroupKey) { _, newKey in
            switch newKey {
            case .category(let id):
                currentCategory = viewModel.categories.first { $0.id == id }
            default:
                currentCategory = nil
            }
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
                VStack(spacing: spacing) {
                    ForEach(groups) { group in
                        VStack(spacing: 0) {
                            HStack(spacing: 4) {
                                Text(group.label)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                if group.isLocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 8)

                            horizontalCarousel(items: group.bookmarks, isLocked: group.isLocked)
                        }
                        .frame(height: pageHeight)
                        .id(group.key)
                    }
                }
                .scrollTargetLayout()
                .padding(.vertical, verticalPadding)
            }
            .scrollPosition(id: $currentGroupKey)
            .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
            .scrollClipDisabled()
        }
    }

    /// 単一グループ時（従来と同じ横カルーセルのみ）
    private func singleCarouselView(items: [BookmarkItem]) -> some View {
        horizontalCarousel(items: items)
            .frame(maxHeight: .infinity)
    }

    /// 横カルーセル（共通部品）
    private func horizontalCarousel(items: [BookmarkItem], isLocked: Bool = false) -> some View {
        GeometryReader { geometry in
            let cardWidth: CGFloat = 240
            let spacing: CGFloat = 20
            let horizontalPadding = (geometry.size.width - cardWidth) / 2

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(items, id: \.id) { item in
                        cardView(item: item, isLocked: isLocked)
                            .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                let progress = min(abs(phase.value), 1.0)
                                return content
                                    .scaleEffect(1.0 - 0.15 * progress)
                                    .opacity(1.0 - 0.4 * progress)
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
        .frame(height: 380)
    }

    @ViewBuilder
    private func cardView(item: BookmarkItem, isLocked: Bool) -> some View {
        let card = BookCardView(
            title: item.title,
            url: item.url,
            designStyle: item.designStyle,
            ogImageURL: item.ogImageURL,
            size: .large,
            bookmarkID: item.id
        )

        if isLocked {
            card
                .overlay {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.black.opacity(0.45))
                        Image(systemName: "lock.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                    }
                }
        } else {
            Button {
                if let url = URL(string: item.url) {
                    UIApplication.shared.open(url)
                }
            } label: {
                card
            }
            .buttonStyle(.plain)
            .contentShape(.interaction, RoundedRectangle(cornerRadius: 16))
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
                    size: .large,
                    bookmarkID: item.id
                )
            }
        }
    }


}


// MARK: - BookmarkGroup

struct BookmarkGroup: Identifiable {
    enum Key: Hashable {
        case all
        case uncategorized
        case category(UUID)
    }

    let key: Key
    let label: String
    let bookmarks: [BookmarkItem]
    let isLocked: Bool

    var id: Key { key }
}

#Preview {
    HomeCarouselView(currentCategory: .constant(nil))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

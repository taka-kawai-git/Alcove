import SwiftUI
import SwiftData

struct HomeCarouselViewSmall: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @StateObject private var subscriptionVM = SubscriptionViewModel.shared
    @Binding var currentCategory: Category?
    @State private var editingItem: BookmarkItem?
    @State private var groups: [BookmarkGroupSmall] = []

    var body: some View {
        Group {
            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()
            } else {
                verticalScrollContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .task { recomputeGroups() }
        .onChange(of: viewModel.bookmarks) { _, _ in recomputeGroups() }
        .onChange(of: viewModel.categories) { _, _ in recomputeGroups() }
        .onChange(of: subscriptionVM.isPremium) { _, _ in recomputeGroups() }
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }

    // MARK: - Private Views

    /// 縦スクロール（カテゴリごと）
    private var verticalScrollContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 14) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 4) {
                            Text(group.label)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)
                            if group.isLocked {
                                Image(systemName: "lock.fill")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 20)

                        horizontalScrollView(items: group.bookmarks, isLocked: group.isLocked)
                    }
                }
            }
            .padding(.vertical, 16)
        }
    }

    /// 横スクロール（スナップなし、密に並べる）
    private func horizontalScrollView(items: [BookmarkItem], isLocked: Bool) -> some View {
        let spacing: CGFloat = 6

        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: spacing) {
                ForEach(items, id: \.id) { item in
                    smallCardView(item: item, isLocked: isLocked)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .scrollClipDisabled()
        .frame(height: 170)
    }

    @ViewBuilder
    private func smallCardView(item: BookmarkItem, isLocked: Bool) -> some View {
        let card = BookCardView(
            title: item.title,
            url: item.url,
            designStyle: item.designStyle,
            ogImageURL: item.ogImageURL,
            size: .small,
            bookmarkID: item.id
        )

        if isLocked {
            card
                .overlay {
                    ZStack {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(Color.black.opacity(0.45))
                        Image(systemName: "lock.fill")
                            .font(.title3)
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
            .contentShape(.interaction, RoundedRectangle(cornerRadius: 3))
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
                    size: .medium,
                    bookmarkID: item.id
                )
            }
        }
    }


    // MARK: - Private Helpers

    private func recomputeGroups() {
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

        var result: [BookmarkGroupSmall] = []
        result.append(BookmarkGroupSmall(key: .all, label: String(localized: "All"), bookmarks: viewModel.bookmarks, isLocked: false))

        if !uncategorized.isEmpty {
            result.append(BookmarkGroupSmall(key: .uncategorized, label: String(localized: "Uncategorized"), bookmarks: uncategorized, isLocked: false))
        }
        for category in viewModel.categories {
            if let items = categoryMap[category.id] {
                result.append(BookmarkGroupSmall(
                    key: .category(category.id),
                    label: category.name,
                    bookmarks: items,
                    isLocked: lockedIDs.contains(category.id)
                ))
            }
        }
        groups = result
    }
}


// MARK: - BookmarkGroupSmall

struct BookmarkGroupSmall: Identifiable {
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
    HomeCarouselViewSmall(currentCategory: .constant(nil))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

import SwiftUI
import SwiftData

struct HomeCarouselViewSmall: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Binding var currentCategory: Category?
    @State private var editingItem: BookmarkItem?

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
            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()
            } else {
                verticalScrollContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }

    // MARK: - Private Views

    /// 縦スクロール（カテゴリごと）
    private var verticalScrollContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 14) {
                ForEach(Array(groupedBookmarks.enumerated()), id: \.offset) { _, group in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(group.label)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 20)

                        horizontalScrollView(items: group.bookmarks)
                    }
                }
            }
            .padding(.vertical, 16)
        }
    }

    /// 横スクロール（スナップなし、密に並べる）
    private func horizontalScrollView(items: [BookmarkItem]) -> some View {
        let spacing: CGFloat = 6

        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: spacing) {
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
                            size: .small
                        )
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
                            size: .medium
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
        .scrollClipDisabled()
        .frame(height: 170)
    }
}

#Preview {
    HomeCarouselViewSmall(currentCategory: .constant(nil))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}
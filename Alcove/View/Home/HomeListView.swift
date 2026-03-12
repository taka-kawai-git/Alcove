import SwiftUI
import SwiftData

struct HomeListView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Binding var currentCategory: Category?
    @State private var editingItem: BookmarkItem?
    @State private var selectedCategory: Category?
    @State private var showUncategorized = false

    private var filteredBookmarks: [BookmarkItem] {
        if showUncategorized {
            return viewModel.bookmarks.filter { $0.category == nil }
        }
        guard let category = selectedCategory else {
            return viewModel.bookmarks
        }
        return viewModel.bookmarks.filter { $0.category?.id == category.id }
    }

    private var navigationTitle: String {
        if showUncategorized {
            return String(localized: "Uncategorized")
        }
        return selectedCategory?.name ?? String(localized: "All")
    }

    var body: some View {
        Group {

            // -------- No Items --------

            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()

            // -------- Item List --------

            } else {
                List {
                    // -------- Category Selector --------
                    Section {
                        Menu {
                            Button {
                                selectedCategory = nil
                                showUncategorized = false
                                currentCategory = nil
                            } label: {
                                if selectedCategory == nil && !showUncategorized {
                                    Label(String(localized: "All"), systemImage: "checkmark")
                                } else {
                                    Text(String(localized: "All"))
                                }
                            }
                            Button {
                                selectedCategory = nil
                                showUncategorized = true
                                currentCategory = nil
                            } label: {
                                if showUncategorized {
                                    Label(String(localized: "Uncategorized"), systemImage: "checkmark")
                                } else {
                                    Text(String(localized: "Uncategorized"))
                                }
                            }
                            ForEach(viewModel.categories) { category in
                                Button {
                                    selectedCategory = category
                                    showUncategorized = false
                                    currentCategory = category
                                } label: {
                                    if selectedCategory?.id == category.id && !showUncategorized {
                                        Label(category.name, systemImage: "checkmark")
                                    } else {
                                        Text(category.name)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(navigationTitle)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.secondary)
                            }
                            .foregroundStyle(.primary)
                        }
                        .tint(.primary)
                        .listRowBackground(Color.appBackground)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                    }

                    // -------- Items --------
                    Section {
                        ForEach(filteredBookmarks, id: \.id) { item in
                            Button {
                                if let url = URL(string: item.url) {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack(spacing: 16) {
                                    BookCardView(
                                        title: item.title,
                                        url: item.url,
                                        designStyle: item.designStyle,
                                        ogImageURL: item.ogImageURL,
                                        size: .small
                                    )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.title)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundStyle(.primary)

                                        Text(URL(string: item.url)?.host ?? item.url)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }

                                    Spacer()
                                }
                                .padding(.vertical, 4)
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
                            }
                            .listRowBackground(Color.appBackground)
                            .alignmentGuide(.listRowSeparatorLeading) { d in
                                d[.leading] + 100 + 16 // サムネイル幅 + spacing
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let item = filteredBookmarks[index]
                                viewModel.deleteBookmark(item)
                            }
                        }
                    }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color.appBackground)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }
}

#Preview {
    HomeListView(currentCategory: .constant(nil))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

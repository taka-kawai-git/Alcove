import SwiftUI
import SwiftData

struct HomeListView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @State private var editingItem: BookmarkItem?

    var body: some View {
        Group {

            // -------- No Items --------

            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()

            // -------- Item List --------

            } else {
                List {
                        ForEach(viewModel.bookmarks, id: \.id) { item in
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
                                viewModel.deleteBookmark(viewModel.bookmarks[index])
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
    HomeListView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

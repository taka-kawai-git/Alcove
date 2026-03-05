import SwiftUI
import SwiftData

struct HomeCarouselView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @State private var editingItem: BookmarkItem?

    var body: some View {
        Group {

            // -------- No Items --------

            if viewModel.bookmarks.isEmpty {
                BookmarkEmptyStateView()

            // -------- Items Carousel --------

            } else {
                carouselView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .sheet(item: $editingItem) { item in
            EditBookmarkView(item: item)
        }
    }


    // ======================================== Private Views ========================================

    private var carouselView: some View {
        GeometryReader { geometry in
            let cardWidth: CGFloat = 240
            let spacing: CGFloat = 20
            let horizontalPadding = (geometry.size.width - cardWidth) / 2

            // get center xy by global
            let screenCenter = geometry.frame(in: .global).midX

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(viewModel.bookmarks, id: \.id) { item in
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
                        // contentShape でヒット領域をスケール後の視覚サイズに合わせる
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
            .frame(maxHeight: .infinity)
        }
    }
}

#Preview {
    HomeCarouselView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

import SwiftUI

struct BookmarkEmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "No links yet",
            systemImage: "books.vertical",
            description: Text("Add a URL using the + button")
        )
    }
}

#Preview {
    BookmarkEmptyStateView()
}

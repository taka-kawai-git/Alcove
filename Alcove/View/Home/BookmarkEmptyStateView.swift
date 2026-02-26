import SwiftUI

struct BookmarkEmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "まだリンクがありません",
            systemImage: "books.vertical",
            description: Text("＋ボタンからURLを追加してください")
        )
    }
}

#Preview {
    BookmarkEmptyStateView()
}

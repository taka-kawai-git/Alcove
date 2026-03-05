import SwiftUI
import SwiftData

struct EditBookmarkView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    let item: BookmarkItem

    var body: some View {
        BookmarkFormView(
            navigationTitle: String(localized: "Edit"),
            onSave: {
                viewModel.updateBookmark(item)
                dismiss()
            },
            onCancel: {
                viewModel.resetInput()
                dismiss()
            }
        )
        .onAppear {
            viewModel.loadForEdit(item)
        }
    }
}

#Preview {
    EditBookmarkView(item: BookmarkItem(url: "https://example.com", title: "サンプル"))
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

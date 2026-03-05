import SwiftUI
import SwiftData

struct AddBookmarkView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        BookmarkFormView(
            navigationTitle: String(localized: "Add URL"),
            onSave: {
                viewModel.addBookmark()
                dismiss()
            },
            onCancel: {
                viewModel.resetInput()
                dismiss()
            }
        )
    }
}

#Preview {
    AddBookmarkView()
        .environment(BookmarkViewModel(modelContext: try! ModelContainer(for: BookmarkItem.self).mainContext))
}

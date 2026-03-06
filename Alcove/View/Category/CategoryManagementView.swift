import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newCategoryName = ""
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField(String(localized: "Enter category name"), text: $newCategoryName)
                            .focused($isTextFieldFocused)
                            .onSubmit {
                                addCategory()
                            }
                        Button {
                            addCategory()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(Color.accentColor)
                                .font(.title2)
                        }
                        .disabled(newCategoryName.isEmpty)
                    }
                }

                Section {
                    if viewModel.categories.isEmpty {
                        Text(String(localized: "No categories yet"))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.categories) { category in
                            Text(category.name)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                viewModel.deleteCategory(viewModel.categories[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Categories"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Done")) {
                        dismiss()
                    }
                }
            }
        }
    }

    private func addCategory() {
        guard !newCategoryName.isEmpty else { return }
        viewModel.addCategory(name: newCategoryName)
        newCategoryName = ""
    }
}

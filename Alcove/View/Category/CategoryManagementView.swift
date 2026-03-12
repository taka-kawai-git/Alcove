import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newCategoryName = ""
    @State private var editingCategory: Category?
    @State private var editingName = ""
    @FocusState private var isTextFieldFocused: Bool

    private let maxCategoryCount = 10

    private var isAtLimit: Bool {
        viewModel.categories.count >= maxCategoryCount
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if isAtLimit {
                        Text(String(localized: "You can add up to \(maxCategoryCount) categories (more coming in a future update)"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        HStack {
                            TextField(String(localized: "Enter category name"), text: $newCategoryName)
                                .focused($isTextFieldFocused)
                                .onSubmit {
                                    addCategory()
                                }
                            Button(String(localized: "Add")) {
                                addCategory()
                            }
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.capsule)
                            .controlSize(.small)
                            .disabled(newCategoryName.isEmpty)
                        }
                    }
                }

                Section {
                    if viewModel.categories.isEmpty {
                        Text(String(localized: "No categories yet"))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.categories) { category in
                            HStack {
                                Text(category.name)
                                Spacer()
                                Button {
                                    editingCategory = category
                                    editingName = category.name
                                } label: {
                                    Image(systemName: "pencil")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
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
            .alert(String(localized: "Edit Category"), isPresented: Binding(
                get: { editingCategory != nil },
                set: { if !$0 { editingCategory = nil } }
            )) {
                TextField(String(localized: "Category name"), text: $editingName)
                Button(String(localized: "Save")) {
                    if let category = editingCategory {
                        saveEdit(category)
                    }
                }
                Button(String(localized: "Cancel"), role: .cancel) {
                    editingCategory = nil
                    editingName = ""
                }
            }
        }
    }

    private func saveEdit(_ category: Category) {
        guard !editingName.isEmpty else { return }
        viewModel.renameCategory(category, to: editingName)
        editingCategory = nil
        editingName = ""
    }

    private func addCategory() {
        guard !newCategoryName.isEmpty else { return }
        viewModel.addCategory(name: newCategoryName)
        newCategoryName = ""
    }
}

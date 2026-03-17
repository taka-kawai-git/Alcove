import SwiftUI

struct BookmarkFormView: View {
    @Environment(BookmarkViewModel.self) private var viewModel

    let navigationTitle: String
    let onSave: () -> Void
    let onCancel: () -> Void

    @FocusState private var focusedField: Field?

    private enum Field {
        case url, title
    }

    private var hasOGImage: Bool {
        guard let url = viewModel.inputOGImageURL, !url.isEmpty else { return false }
        return true
    }

    /// デザインセレクターに表示する選択肢（全デザイン + OGP画像がある場合はそれも含む）
    private var availableDesigns: [Int] {
        var designs = CardDesign.allCases
            .filter { $0 != .ogImage && $0 != .ogImageClear }
            .map(\.rawValue)
        if hasOGImage {
            // OGP画像あり: Clear版→Blur版の順で先頭に追加
            designs.insert(CardDesign.ogImage.rawValue, at: 0)
            designs.insert(CardDesign.ogImageClear.rawValue, at: 0)
        }
        return designs
    }

    private var previewTitle: String {
        viewModel.inputTitle.isEmpty ? String(localized: "Title") : viewModel.inputTitle
    }

    private var previewURL: String {
        viewModel.inputURL.isEmpty ? "example.com" : viewModel.inputURL
    }

    // -------- Body --------

    var body: some View {
        @Bindable var vm = viewModel

        NavigationStack {
            Form {
                Section {
                    BookCardView(
                        title: previewTitle,
                        url: previewURL,
                        designStyle: viewModel.selectedDesignStyle,
                        ogImageURL: viewModel.inputOGImageURL,
                        size: .medium
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                    .padding(.bottom, 20)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section {
                    TextField("Enter URL", text: $vm.inputURL)
                        .focused($focusedField, equals: .url)
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .onSubmit {
                            viewModel.fetchMetadata()
                        }
                        .overlay(alignment: .trailing) {
                            if !viewModel.inputURL.isEmpty {
                                Button {
                                    viewModel.inputURL = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                    if viewModel.isFetchingMetadata {
                        HStack {
                            ProgressView()
                            Text("Fetching info...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else if !viewModel.inputURL.isEmpty {
                        Button("Fetch info from URL") {
                            viewModel.fetchMetadata()
                        }
                    }
                }

                Section {
                    TextField("Enter title", text: $vm.inputTitle)
                        .focused($focusedField, equals: .title)
                        .overlay(alignment: .trailing) {
                            if !viewModel.inputTitle.isEmpty {
                                Button {
                                    viewModel.inputTitle = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                }

                Section {
                    Picker(String(localized: "Category"), selection: $vm.selectedCategory) {
                        Text(String(localized: "None")).tag(nil as Category?)
                        ForEach(viewModel.categories) { category in
                            Text(category.name).tag(category as Category?)
                        }
                    }
                }

                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(availableDesigns, id: \.self) { index in
                                VStack(spacing: 2) {
                                    BookCardView(
                                        title: previewTitle,
                                        url: previewURL,
                                        designStyle: index,
                                        ogImageURL: (index == CardDesign.ogImage.rawValue || index == CardDesign.ogImageClear.rawValue) ? viewModel.inputOGImageURL : nil,
                                        size: .small
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4)
                                            .stroke(viewModel.selectedDesignStyle == index ? Color.accentColor : Color.clear, lineWidth: 3)
                                    )
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    viewModel.selectedDesignStyle = index
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Design")
                }
            }
            .formStyle(.grouped)
            .listSectionSpacing(12)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                    }
                    .disabled(viewModel.inputURL.isEmpty || viewModel.inputTitle.isEmpty)
                }
            }
        }
    }
}

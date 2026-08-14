import SwiftUI

struct BookmarkFormView: View {
    @Environment(BookmarkViewModel.self) private var viewModel
    @StateObject private var subscriptionVM = SubscriptionViewModel.shared
    @State private var showPaywall = false

    let navigationTitle: String
    let onSave: () -> Void
    let onCancel: () -> Void

    private func isLocked(_ style: Int) -> Bool {
        subscriptionVM.entitlements.isLocked(designStyle: style)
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
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(.trailing, viewModel.inputURL.isEmpty ? 0 : 24)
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
                        .padding(.trailing, viewModel.inputTitle.isEmpty ? 0 : 24)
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
                    Menu {
                        Button {
                            viewModel.selectedCategory = nil
                        } label: {
                            if viewModel.selectedCategory == nil {
                                Label(String(localized: "None"), systemImage: "checkmark")
                            } else {
                                Text(String(localized: "None"))
                            }
                        }
                        let lockedCategoryIDs = subscriptionVM.entitlements.lockedCategoryIDs(in: viewModel.categories)
                        ForEach(viewModel.categories) { category in
                            let isLocked = lockedCategoryIDs.contains(category.id)
                            Button {
                                viewModel.selectedCategory = category
                            } label: {
                                if viewModel.selectedCategory?.id == category.id {
                                    Label(category.name, systemImage: "checkmark")
                                } else if isLocked {
                                    Label(category.name, systemImage: "lock.fill")
                                } else {
                                    Text(category.name)
                                }
                            }
                            .disabled(isLocked)
                        }
                    } label: {
                        HStack {
                            Text(String(localized: "Category"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text(viewModel.selectedCategory?.name ?? String(localized: "None"))
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(availableDesigns, id: \.self) { index in
                                let locked = isLocked(index)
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
                                    .overlay(alignment: .topTrailing) {
                                        if locked {
                                            Image(systemName: "lock.fill")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.white)
                                                .padding(5)
                                                .background(Circle().fill(.black.opacity(0.6)))
                                                .padding(4)
                                        }
                                    }
                                    .opacity(locked ? 0.55 : 1)
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if locked {
                                        showPaywall = true
                                    } else {
                                        viewModel.selectedDesignStyle = index
                                    }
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
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: 40)
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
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
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

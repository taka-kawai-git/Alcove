import Foundation
import SwiftData
import LinkPresentation
import UIKit

@MainActor
@Observable
final class BookmarkViewModel {
    var bookmarks: [BookmarkItem] = []
    var categories: [Category] = []
    var inputURL: String = ""
    var inputTitle: String = ""
    var inputOGImageURL: String?
    var selectedDesignStyle: Int = CardDesign.abstractBlur.rawValue
    var selectedCategory: Category?
    var isFetchingMetadata: Bool = false

    private var modelContext: ModelContext

    // -------- init --------

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchBookmarks()
        fetchCategories()
    }

    func fetchBookmarks() {
        let descriptor = FetchDescriptor<BookmarkItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        do {
            bookmarks = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch bookmarks: \(error)")
        }
    }

    func addBookmark() {
        guard !inputURL.isEmpty, !inputTitle.isEmpty else { return }
        let item = BookmarkItem(
            url: inputURL,
            title: inputTitle,
            ogImageURL: inputOGImageURL,
            designStyle: selectedDesignStyle
        )
        item.category = selectedCategory
        modelContext.insert(item)
        try? modelContext.save()
        resetInput()
        fetchBookmarks()
    }

    func deleteBookmark(_ item: BookmarkItem) {
        modelContext.delete(item)
        try? modelContext.save()
        fetchBookmarks()
    }

    func resetInput() {
        inputURL = ""
        inputTitle = ""
        inputOGImageURL = nil
        selectedDesignStyle = CardDesign.abstractBlur.rawValue
        selectedCategory = nil
        isFetchingMetadata = false
    }

    func loadForEdit(_ item: BookmarkItem) {
        inputURL = item.url
        inputTitle = item.title
        inputOGImageURL = item.ogImageURL
        selectedDesignStyle = item.designStyle
        selectedCategory = item.category
    }

    func updateBookmark(_ item: BookmarkItem) {
        item.url = inputURL
        item.title = inputTitle
        item.ogImageURL = inputOGImageURL
        item.designStyle = selectedDesignStyle
        item.category = selectedCategory
        try? modelContext.save()
        resetInput()
        fetchBookmarks()
    }

    // -------- Category --------

    func fetchCategories() {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        do {
            categories = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch categories: \(error)")
        }
    }

    func addCategory(name: String) {
        guard !name.isEmpty else { return }
        let category = Category(name: name)
        modelContext.insert(category)
        try? modelContext.save()
        fetchCategories()
    }

    func renameCategory(_ category: Category, to newName: String) {
        guard !newName.isEmpty else { return }
        category.name = newName
        try? modelContext.save()
        fetchCategories()
    }

    func deleteCategory(_ category: Category) {
        modelContext.delete(category)
        try? modelContext.save()
        fetchCategories()
    }

    // -------- Metadata --------

    func fetchMetadata() {
        guard let url = URL(string: inputURL) else { return }
        isFetchingMetadata = true

        Task {
            let provider = LPMetadataProvider()
            do {
                let metadata = try await provider.startFetchingMetadata(for: url)
                if let title = metadata.title, self.inputTitle.isEmpty {
                    self.inputTitle = title
                }
            } catch {
                print("LPMetadataProvider error: \(error)")
            }

            await fetchOGImageURL(from: url)

            if self.inputOGImageURL != nil {
                self.selectedDesignStyle = CardDesign.ogImage.rawValue
            }

            self.isFetchingMetadata = false
        }
    }

    private func fetchOGImageURL(from url: URL) async {
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 10
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else { return }

            // parse og:image meta tag
            if let imageURL = extractOGImage(from: html, baseURL: url) {
                self.inputOGImageURL = imageURL
            }
        } catch {
            print("OG image fetch error: \(error)")
        }
    }


    // ======================================== Private Functions ========================================


    private func extractOGImage(from html: String, baseURL: URL) -> String? {
        // find <meta property="og:image" content="...">
        let patterns = [
            "property=\"og:image\"\\s+content=\"([^\"]+)\"",
            "property='og:image'\\s+content='([^']+)'",
            "content=\"([^\"]+)\"\\s+property=\"og:image\"",
            "content='([^']+)'\\s+property='og:image'",
        ]

        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            let range = NSRange(html.startIndex..., in: html)
            if let match = regex.firstMatch(in: html, range: range),
               let urlRange = Range(match.range(at: 1), in: html) {
                let rawURL = String(html[urlRange])
                // 相対URLを絶対URLに変換
                if rawURL.hasPrefix("http") {
                    return rawURL
                } else if let resolved = URL(string: rawURL, relativeTo: baseURL)?.absoluteString {
                    return resolved
                }
            }
        }
        return nil
    }
}

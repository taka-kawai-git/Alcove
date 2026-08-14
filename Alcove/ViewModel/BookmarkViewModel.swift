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

        let id = item.id
        let style = selectedDesignStyle
        let og = inputOGImageURL

        resetInput()
        fetchBookmarks()
        bakeBlurIfNeeded(id: id, designStyle: style, ogImageURL: og)
    }

    func deleteBookmark(_ item: BookmarkItem) {
        let id = item.id
        modelContext.delete(item)
        try? modelContext.save()
        BlurImageCache.delete(for: id)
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
        let oldOG = item.ogImageURL
        let oldStyle = item.designStyle

        item.url = inputURL
        item.title = inputTitle
        item.ogImageURL = inputOGImageURL
        item.designStyle = selectedDesignStyle
        item.category = selectedCategory
        try? modelContext.save()

        let id = item.id
        let newStyle = selectedDesignStyle
        let newOG = inputOGImageURL

        resetInput()
        fetchBookmarks()

        // ブラー画像キャッシュの同期
        let ogStyle = CardDesign.ogImage.rawValue
        if newStyle == ogStyle {
            if oldStyle != newStyle || oldOG != newOG {
                BlurImageCache.delete(for: id)
                bakeBlurIfNeeded(id: id, designStyle: newStyle, ogImageURL: newOG)
            }
        } else if oldStyle == ogStyle {
            BlurImageCache.delete(for: id)
        }
    }

    private func bakeBlurIfNeeded(id: UUID, designStyle: Int, ogImageURL: String?) {
        guard designStyle == CardDesign.ogImage.rawValue,
              let og = ogImageURL, !og.isEmpty else { return }
        Task.detached {
            await BlurImageCache.bake(bookmarkID: id, ogImageURLString: og)
        }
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
            if isXTwitterURL(url) {
                await fetchXMetadata(url: url)
            } else {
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
            }

            if self.inputOGImageURL != nil {
                self.selectedDesignStyle = CardDesign.ogImage.rawValue
            }

            self.isFetchingMetadata = false
        }
    }

    /// X/Twitter URLかどうか判定
    private func isXTwitterURL(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return host == "x.com" || host == "twitter.com"
            || host == "www.x.com" || host == "www.twitter.com"
            || host == "mobile.twitter.com" || host == "mobile.x.com"
    }

    /// X/Twitter用: fxtwitter APIでタイトル+サムネイル取得、フォールバックでoEmbed
    private func fetchXMetadata(url: URL) async {
        // fxtwitter APIからまとめて取得
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.scheme = "https"
        components?.host = "api.fxtwitter.com"
        guard let fxURL = components?.url else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: fxURL)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let tweet = json["tweet"] as? [String: Any] {

                // 記事(Article/Note)の場合
                if let article = tweet["article"] as? [String: Any] {
                    if self.inputTitle.isEmpty,
                       let title = article["title"] as? String, !title.isEmpty {
                        self.inputTitle = title
                    }
                    if let coverMedia = article["cover_media"] as? [String: Any],
                       let mediaInfo = coverMedia["media_info"] as? [String: Any],
                       let imageURL = mediaInfo["original_img_url"] as? String {
                        self.inputOGImageURL = imageURL
                    }
                }

                // 通常ツイート: 画像付き
                if self.inputOGImageURL == nil,
                   let media = tweet["media"] as? [String: Any],
                   let photos = media["photos"] as? [[String: Any]],
                   let firstPhoto = photos.first,
                   let imageURL = firstPhoto["url"] as? String {
                    self.inputOGImageURL = imageURL
                }

                // タイトルが未取得なら著者名をフォールバック
                if self.inputTitle.isEmpty,
                   let author = tweet["author"] as? [String: Any],
                   let name = author["name"] as? String {
                    self.inputTitle = name
                }
            }
        } catch {
            print("fxtwitter error: \(error)")
        }

        // fxtwitterでタイトルが取れなかった場合、oEmbedにフォールバック
        if self.inputTitle.isEmpty {
            await fetchXTitleFromOEmbed(url: url)
        }
    }

    private func fetchXTitleFromOEmbed(url: URL) async {
        guard var components = URLComponents(string: "https://publish.twitter.com/oembed") else { return }
        components.queryItems = [URLQueryItem(name: "url", value: url.absoluteString)]
        guard let oembedURL = components.url else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: oembedURL)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let authorName = json["author_name"] as? String {
                self.inputTitle = authorName
            }
        } catch {
            print("X oEmbed error: \(error)")
        }
    }

    private func fetchOGImageURL(from url: URL) async {
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 10
            request.setValue("facebookexternalhit/1.1", forHTTPHeaderField: "User-Agent")

            let (data, _) = try await URLSession.shared.data(for: request)
            guard let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) else { return }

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

import Foundation
import SwiftData

@Model
final class BookmarkItem: Identifiable {
    var id: UUID
    var url: String
    var title: String
    var ogImageURL: String?
    var designStyle: Int
    var createdAt: Date
    var category: Category?

    init(url: String, title: String, ogImageURL: String? = nil, designStyle: Int = 5) {
        self.id = UUID()
        self.url = url
        self.title = title
        self.ogImageURL = ogImageURL
        self.designStyle = designStyle
        self.createdAt = Date()
    }
}

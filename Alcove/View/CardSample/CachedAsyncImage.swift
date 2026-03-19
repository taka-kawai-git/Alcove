import SwiftUI

/// AsyncImage の代替。NSCache によるインメモリキャッシュで同じURLの再取得を防ぐ。
struct CachedAsyncImage<Content: View>: View {
    let url: URL?
    @ViewBuilder let content: (AsyncImagePhase) -> Content

    @State private var phase: AsyncImagePhase = .empty

    var body: some View {
        Group {
            content(phase)
        }
        .task(id: url) {
            await load()
        }
    }

    private func load() async {
        guard let url else {
            phase = .empty
            return
        }

        // キャッシュにあればそのまま返す
        if let cached = ImageCache.shared.get(url) {
            phase = .success(cached)
            return
        }

        // ネットワークから取得
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            #if canImport(UIKit)
            guard let uiImage = UIImage(data: data) else {
                phase = .failure(ImageLoadError.invalidData)
                return
            }
            let image = Image(uiImage: uiImage)
            #else
            guard let nsImage = NSImage(data: data) else {
                phase = .failure(ImageLoadError.invalidData)
                return
            }
            let image = Image(nsImage: nsImage)
            #endif
            ImageCache.shared.set(url, image: image)
            phase = .success(image)
        } catch {
            phase = .failure(error)
        }
    }
}

private enum ImageLoadError: Error {
    case invalidData
}

/// アプリ全体で共有するインメモリ画像キャッシュ
final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    private let cache = NSCache<NSURL, CacheEntry>()

    private init() {
        cache.countLimit = 200
    }

    func get(_ url: URL) -> Image? {
        cache.object(forKey: url as NSURL)?.image
    }

    func set(_ url: URL, image: Image) {
        cache.setObject(CacheEntry(image: image), forKey: url as NSURL)
    }
}

private final class CacheEntry {
    let image: Image
    init(image: Image) { self.image = image }
}
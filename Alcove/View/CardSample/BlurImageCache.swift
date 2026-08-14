import SwiftUI
import UIKit

/// OGP Blur カード用の焼きこみ画像キャッシュ。
/// - Disk: `~/Library/Caches/OGBlur/<bookmarkID>.jpg`
/// - Memory: NSCache（プロセス内の再ロード高速化）
enum BlurImageCache {
    private static let memory = NSCache<NSUUID, UIImage>()

    private static let folder: URL = {
        URL.cachesDirectory.appendingPathComponent("OGBlur", isDirectory: true)
    }()

    static func cacheURL(for bookmarkID: UUID) -> URL {
        folder.appendingPathComponent("\(bookmarkID).jpg")
    }

    /// 同期ロード（メモリ→ディスク）
    static func loadCached(for bookmarkID: UUID) -> UIImage? {
        let key = bookmarkID as NSUUID
        if let img = memory.object(forKey: key) {
            return img
        }
        let url = cacheURL(for: bookmarkID)
        guard FileManager.default.fileExists(atPath: url.path),
              let img = UIImage(contentsOfFile: url.path) else {
            return nil
        }
        memory.setObject(img, forKey: key)
        return img
    }

    static func delete(for bookmarkID: UUID) {
        memory.removeObject(forKey: bookmarkID as NSUUID)
        try? FileManager.default.removeItem(at: cacheURL(for: bookmarkID))
    }

    /// OGP を DL → ブラー View を `ImageRenderer` で焼成 → Caches に JPG 保存
    @discardableResult
    static func bake(bookmarkID: UUID, ogImageURLString: String) async -> UIImage? {
        guard let ogURL = URL(string: ogImageURLString) else { return nil }

        // 1. OGP 元画像のダウンロード
        let sourceImage: UIImage
        do {
            let (data, _) = try await URLSession.shared.data(from: ogURL)
            guard let img = UIImage(data: data) else { return nil }
            sourceImage = img
        } catch {
            print("BlurImageCache bake: download failed \(error)")
            return nil
        }

        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        // 2. ブラー View を ImageRenderer で焼成（要 MainActor）
        let rendered: UIImage? = await MainActor.run {
            let renderSize = CGSize(width: 240, height: 340)
            let content = Image(uiImage: sourceImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: renderSize.width, height: renderSize.height)
                .clipped()
                .blur(radius: BookCardSize.large.blurRadius)
                .scaleEffect(1.2)
                .frame(width: renderSize.width, height: renderSize.height)
                .clipped()

            let renderer = ImageRenderer(content: content)
            renderer.scale = 3.0
            renderer.proposedSize = ProposedViewSize(renderSize)
            return renderer.uiImage
        }

        guard let image = rendered,
              let jpeg = image.jpegData(compressionQuality: 0.85) else {
            return nil
        }

        // 3. ディスク書き込み + メモリ反映
        let url = cacheURL(for: bookmarkID)
        do {
            try jpeg.write(to: url)
        } catch {
            print("BlurImageCache bake: write failed \(error)")
            return nil
        }

        memory.setObject(image, forKey: bookmarkID as NSUUID)
        return image
    }
}

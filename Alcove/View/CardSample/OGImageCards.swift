import SwiftUI

// MARK: - OGP Image Card（OGP画像ベースのデザイン）

struct OGImageCard: View {
    let title: String
    let domain: String
    let ogImageURL: String
    let size: BookCardSize
    let bookmarkID: UUID?

    @State private var cachedImage: UIImage?

    init(title: String, domain: String, ogImageURL: String, size: BookCardSize, bookmarkID: UUID? = nil) {
        self.title = title
        self.domain = domain
        self.ogImageURL = ogImageURL
        self.size = size
        self.bookmarkID = bookmarkID
        let initial = bookmarkID.flatMap { BlurImageCache.loadCached(for: $0) }
        self._cachedImage = State(initialValue: initial)
    }

    var body: some View {
        backgroundImage
            .frame(width: size.width, height: size.height)
            .clipped()
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.2), location: 0),
                        .init(color: .black.opacity(0.15), location: 0.4),
                        .init(color: .black.opacity(0.6), location: 1),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
            }
            .overlay {
                VStack(alignment: .leading, spacing: size.textSpacing) {
                    Spacer()
                    Text(title)
                        .font(.system(size: size.titleFontSize, weight: .semibold))
                        .minimumScaleFactor(size.titleMinScaleFactor)
                        .lineLimit(size.titleLineLimit)
                        .truncationMode(.tail)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 2)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(domain)
                        .font(.system(size: size.domainFontSize))
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer()
                        .frame(height: size.bottomSpacer)
                }
                .padding(size.textPadding)
            }
            .task(id: cacheTaskKey) {
                await ensureBaked()
            }
    }

    @ViewBuilder
    private var backgroundImage: some View {
        if let cachedImage {
            Image(uiImage: cachedImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            dynamicBlurBackground
                .drawingGroup()
        }
    }

    @ViewBuilder
    private var dynamicBlurBackground: some View {
        CachedAsyncImage(url: URL(string: ogImageURL)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .blur(radius: size.blurRadius)
                    .scaleEffect(1.2)
            case .failure:
                fallbackBackground
            case .empty:
                fallbackBackground
                    .overlay(
                        ProgressView()
                            .tint(.white.opacity(0.5))
                    )
            @unknown default:
                fallbackBackground
            }
        }
    }

    private var fallbackBackground: some View {
        LinearGradient(
            colors: [Color(red: 0.15, green: 0.15, blue: 0.2), Color(red: 0.08, green: 0.08, blue: 0.12)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    private var cacheTaskKey: String {
        "\(bookmarkID?.uuidString ?? "nil")_\(ogImageURL)"
    }

    private func ensureBaked() async {
        guard let bookmarkID else { return }

        // 編集後など、別プロセス/裏で焼成が完了している可能性があるので再チェック
        if let fresh = BlurImageCache.loadCached(for: bookmarkID) {
            self.cachedImage = fresh
            return
        }

        self.cachedImage = nil
        if let img = await BlurImageCache.bake(bookmarkID: bookmarkID, ogImageURLString: ogImageURL) {
            self.cachedImage = img
        }
    }
}

// MARK: - OGP Image Clear Card（Blurなし・暗めオーバーレイ＋白文字）

struct OGImageClearCard: View {
    let title: String
    let domain: String
    let ogImageURL: String
    let size: BookCardSize

    var body: some View {
        ZStack {
            backgroundImage
                .frame(width: size.width, height: size.height)
                .clipped()

            // 全体を少し暗くするオーバーレイ
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.3), location: 0),
                    .init(color: .black.opacity(0.25), location: 0.5),
                    .init(color: .black.opacity(0.65), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )

            // 白文字テキスト
            VStack(alignment: .leading, spacing: size.textSpacing) {
                Spacer()
                Text(title)
                    .font(.system(size: size.titleFontSize, weight: .semibold))
                    .minimumScaleFactor(size.titleMinScaleFactor)
                    .lineLimit(size.titleLineLimit)
                    .truncationMode(.tail)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.7), radius: 4, y: 2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(domain)
                    .font(.system(size: size.domainFontSize))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer()
                    .frame(height: size.bottomSpacer)
            }
            .padding(size.textPadding)
        }
    }

    @ViewBuilder
    private var backgroundImage: some View {
        CachedAsyncImage(url: URL(string: ogImageURL)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .failure:
                fallbackBackground
            case .empty:
                fallbackBackground
                    .overlay(
                        ProgressView()
                            .tint(.white.opacity(0.5))
                    )
            @unknown default:
                fallbackBackground
            }
        }
    }

    private var fallbackBackground: some View {
        LinearGradient(
            colors: [Color(red: 0.15, green: 0.15, blue: 0.2), Color(red: 0.08, green: 0.08, blue: 0.12)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }
}
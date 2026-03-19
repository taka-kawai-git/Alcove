import SwiftUI

// MARK: - OGP Image Card（OGP画像ベースのデザイン）

struct OGImageCard: View {
    let title: String
    let domain: String
    let ogImageURL: String
    let size: BookCardSize

    var body: some View {
        // 先に画像をカードサイズでクリップし、その上にテキストをoverlay
        backgroundImage
            .frame(width: size.width, height: size.height)
            .clipped()
            .overlay {
                // 暗めのオーバーレイ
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
    }

    @ViewBuilder
    private var backgroundImage: some View {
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
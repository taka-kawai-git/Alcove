import SwiftUI

// MARK: - Main BookCardView

struct BookCardView: View {
    let title: String
    let url: String
    let designStyle: Int
    var ogImageURL: String? = nil
    var size: BookCardSize = .large

    private var domain: String {
        URL(string: url)?.host ?? url
    }

    /// OGP画像URLが有効かどうか
    private var hasValidOGImage: Bool {
        guard let ogImageURL, !ogImageURL.isEmpty else { return false }
        return true
    }

    var body: some View {
        Group {
            if designStyle == CardDesign.ogImage.rawValue, hasValidOGImage {
                OGImageCard(title: title, domain: domain, ogImageURL: ogImageURL!, size: size)
            } else if designStyle == CardDesign.ogImageClear.rawValue, hasValidOGImage {
                OGImageClearCard(title: title, domain: domain, ogImageURL: ogImageURL!, size: size)
            } else {
                fallbackDesign
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: size.cornerRadius))
        .shadow(color: .black.opacity(0.25), radius: size.shadowRadius, x: 2, y: 4)
    }

    @ViewBuilder
    private var fallbackDesign: some View {
        let design = CardDesign(rawValue: designStyle)
        if let blurStyle = design?.blurGradientStyle {
            blurStyle.cardView(title: title, domain: domain, size: size)
        } else if design == .abstractBlur {
            AbstractBlurCard(title: title, domain: domain, size: size)
        } else {
            // 不明なdesignStyle（廃止済みClassic 0-4含む）はハッシュで振り分け
            let fallbackIndex = abs(title.hashValue) % BlurGradientStyle.allCases.count
            let fallbackStyle = BlurGradientStyle.allCases[fallbackIndex]
            fallbackStyle.cardView(title: title, domain: domain, size: size)
        }
    }
}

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
        AsyncImage(url: URL(string: ogImageURL)) { phase in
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
        AsyncImage(url: URL(string: ogImageURL)) { phase in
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

// MARK: - Design Enum

enum CardDesign: Int, CaseIterable {
    // Classic Book (5種)
    case classicRed = 0
    case classicNavy = 1
    case classicGreen = 2
    case classicBrown = 3
    case classicPurple = 4
    // Abstract Blur
    case abstractBlur = 5
    // OGP Image
    case ogImage = 6
    case ogImageClear = 7
    // Blur Gradient (6種)
    case blurSunsetEmber = 8
    case blurRoseQuartz = 9
    case blurLavenderMist = 10
    case blurOceanVivid = 11
    case blurArcticIce = 12
    case blurElectricStorm = 13

    static func classicTheme(for style: Int) -> ClassicBookTheme {
        ClassicBookTheme.allThemes[style % ClassicBookTheme.allThemes.count]
    }

    /// designStyle Int から対応する BlurGradientStyle を返す（8〜13）
    var blurGradientStyle: BlurGradientStyle? {
        if rawValue >= 8, rawValue <= 13 {
            return BlurGradientStyle(rawValue: rawValue - 8)
        }
        return nil
    }
}

// MARK: - Card Size

enum BookCardSize {
    case large
    case medium
    case small

    var width: CGFloat {
        switch self {
        case .large: return 240
        case .medium: return 170
        case .small: return 100
        }
    }

    var height: CGFloat {
        switch self {
        case .large: return 340
        case .medium: return 241
        case .small: return 142
        }
    }

    var titleFontSize: CGFloat {
        switch self {
        case .large: return 24
        case .medium: return 17
        case .small: return 12
        }
    }

    var domainFontSize: CGFloat {
        switch self {
        case .large: return 10
        case .medium: return 8
        case .small: return 6
        }
    }

    var textSpacing: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 6
        case .small: return 4
        }
    }

    var textPadding: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 14
        case .small: return 8
        }
    }

    var bottomSpacer: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 4
        case .small: return 2
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .large: return 16
        case .medium: return 10
        case .small: return 4
        }
    }

    var shadowRadius: CGFloat {
        switch self {
        case .large: return 8
        case .medium: return 6
        case .small: return 4
        }
    }

    var titleMinScaleFactor: CGFloat {
        switch self {
        case .large: return 0.2
        case .medium: return 0.6
        case .small: return 1.0
        }
    }

    var titleLineLimit: Int? {
        switch self {
        case .large: return nil
        case .medium: return 4
        case .small: return 3
        }
    }

    var blurRadius: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 14
        case .small: return 10
        }
    }
}

// MARK: - 0-4: Classic Book

struct ClassicBookTheme {
    let colors: [Color]
    let spineColor: Color
    let accentColor: Color
    let textColor: Color

    static let allThemes: [ClassicBookTheme] = [
        ClassicBookTheme(
            colors: [Color(red: 0.6, green: 0.1, blue: 0.1), Color(red: 0.45, green: 0.08, blue: 0.08)],
            spineColor: Color(red: 0.35, green: 0.05, blue: 0.05),
            accentColor: Color(red: 0.85, green: 0.7, blue: 0.5),
            textColor: Color(red: 0.95, green: 0.9, blue: 0.85)
        ),
        ClassicBookTheme(
            colors: [Color(red: 0.1, green: 0.15, blue: 0.4), Color(red: 0.08, green: 0.1, blue: 0.3)],
            spineColor: Color(red: 0.05, green: 0.08, blue: 0.2),
            accentColor: Color(red: 0.75, green: 0.75, blue: 0.85),
            textColor: Color(red: 0.9, green: 0.9, blue: 0.95)
        ),
        ClassicBookTheme(
            colors: [Color(red: 0.1, green: 0.35, blue: 0.2), Color(red: 0.08, green: 0.25, blue: 0.15)],
            spineColor: Color(red: 0.05, green: 0.18, blue: 0.1),
            accentColor: Color(red: 0.75, green: 0.85, blue: 0.6),
            textColor: Color(red: 0.9, green: 0.95, blue: 0.88)
        ),
        ClassicBookTheme(
            colors: [Color(red: 0.4, green: 0.25, blue: 0.15), Color(red: 0.3, green: 0.18, blue: 0.1)],
            spineColor: Color(red: 0.2, green: 0.12, blue: 0.06),
            accentColor: Color(red: 0.85, green: 0.75, blue: 0.55),
            textColor: Color(red: 0.95, green: 0.92, blue: 0.85)
        ),
        ClassicBookTheme(
            colors: [Color(red: 0.3, green: 0.15, blue: 0.45), Color(red: 0.2, green: 0.1, blue: 0.35)],
            spineColor: Color(red: 0.15, green: 0.08, blue: 0.25),
            accentColor: Color(red: 0.8, green: 0.7, blue: 0.9),
            textColor: Color(red: 0.93, green: 0.9, blue: 0.97)
        ),
    ]
}

struct ClassicBookCard: View {
    let title: String
    let domain: String
    let theme: ClassicBookTheme
    let size: BookCardSize

    private var spineWidth: CGFloat {
        switch size {
        case .large: return 20
        case .medium: return 14
        case .small: return 8
        }
    }
    private var pad: CGFloat {
        switch size {
        case .large: return 24
        case .medium: return 16
        case .small: return 10
        }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: theme.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            Rectangle()
                .fill(theme.spineColor)
                .frame(width: spineWidth)
                .frame(maxHeight: .infinity, alignment: .leading)

            VStack {
                Rectangle()
                    .fill(theme.accentColor.opacity(0.6))
                    .frame(height: size == .small ? 1 : 2)
                    .padding(.horizontal, spineWidth + pad)
                    .padding(.top, pad)
                Spacer()
                Rectangle()
                    .fill(theme.accentColor.opacity(0.6))
                    .frame(height: size == .small ? 1 : 2)
                    .padding(.horizontal, spineWidth + pad)
                    .padding(.bottom, pad)
            }

            VStack(alignment: .leading, spacing: size.textSpacing) {
                Spacer().frame(height: size == .large ? 40 : size == .medium ? 28 : 16)
                Text(title)
                    .font(.system(size: size.titleFontSize, weight: .bold))
                    .foregroundStyle(theme.textColor)
                    .lineLimit(size.titleLineLimit)
                Spacer()
                Text(domain)
                    .font(.system(size: size.domainFontSize))
                    .foregroundStyle(theme.textColor.opacity(0.7))
                    .lineLimit(1)
                Spacer().frame(height: size == .large ? 32 : size == .medium ? 20 : 12)
            }
            .padding(.leading, spineWidth + pad)
            .padding(.trailing, pad)
        }
    }
}

// MARK: - Previews

#Preview("All Designs") {
    ScrollView(.horizontal) {
        HStack(spacing: 16) {
            ForEach(CardDesign.allCases, id: \.rawValue) { design in
                VStack(spacing: 8) {
                    BookCardView(title: "何度も読みたい記事のタイトル", url: "https://example.com/article", designStyle: design.rawValue, size: .large)
                    Text("\(design.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}
